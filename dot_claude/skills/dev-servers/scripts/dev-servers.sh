#!/usr/bin/env bash
# Per-checkout dev servers for the measured-app monorepo.
# Usage: dev-servers.sh status|start|stop|env   (run from inside the checkout)
set -euo pipefail

# Each slot is consumer/advisor/admin. Every origin here is registered as an
# Auth0 callback on the dev tenant, so adding a slot needs an Auth0 change too.
SLOTS=("3000 3030 3333" "3100 3130 3133" "3200 3230 3233")
APP_NAMES=(consumer advisor admin)
APP_PACKAGES=(@measured/next-app @measured/advisor-app @measured/admin-app)
STATE_DIR="${MEASURED_DEV_STATE_DIR:-$HOME/.cache/measured-dev-servers}"
START_TIMEOUT_SECONDS="${MEASURED_DEV_START_TIMEOUT:-300}"

die() {
  echo "dev-servers: $*" >&2
  exit 1
}

root=$(git rev-parse --show-toplevel 2>/dev/null) || die "not inside a git checkout"
root=$(cd "$root" && pwd -P)
git -C "$root" remote get-url origin 2>/dev/null | grep -q 'measured-fi/measured-app' ||
  die "$root is not a measured-app checkout"

lock_dir() { echo "$STATE_DIR/slot-$1"; }

is_ours() { [[ "$1" == "$root" || "$1" == "$root"/* ]]; }

listener_pids() { lsof -ti "tcp:$1" -sTCP:LISTEN 2>/dev/null || true; }

pid_cwd() { lsof -a -p "$1" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }

group_alive() { kill -0 -- "-$1" 2>/dev/null; }

lock_owner() { cat "$(lock_dir "$1")/owner" 2>/dev/null || true; }

lock_has_live_groups() {
  local pgid
  while read -r pgid; do
    [[ -n "$pgid" ]] && group_alive "$pgid" && return 0
  done < <(cat "$(lock_dir "$1")/pgids" 2>/dev/null || true)
  return 1
}

# Prints "mine", "free", or "busy <owning checkout>".
slot_state() {
  local slot=$1 port pid cwd ours=0
  for port in ${SLOTS[$slot]}; do
    for pid in $(listener_pids "$port"); do
      cwd=$(pid_cwd "$pid")
      if is_ours "$cwd"; then
        ours=1
      else
        echo "busy ${cwd:-pid $pid}"
        return
      fi
    done
  done

  local owner
  owner=$(lock_owner "$slot")
  if [[ "$owner" == "$root" || $ours == 1 ]]; then
    echo mine
  elif [[ -d "$(lock_dir "$slot")" ]] && { [[ -z "$owner" ]] || lock_has_live_groups "$slot"; }; then
    # A lock with no listeners yet is another checkout still building.
    echo "busy ${owner:-unknown}"
  else
    echo free
  fi
}

my_slot() {
  local slot
  for slot in "${!SLOTS[@]}"; do
    [[ "$(slot_state "$slot")" == mine ]] && echo "$slot" && return 0
  done
  return 1
}

with_mutex() {
  local mutex="$STATE_DIR/.mutex" tries=0
  mkdir -p "$STATE_DIR"
  until mkdir "$mutex" 2>/dev/null; do
    tries=$((tries + 1))
    # A holder that died mid-claim would otherwise block every checkout forever.
    [[ $tries -ge 50 ]] && rmdir "$mutex" 2>/dev/null
    sleep 0.2
  done
  local status=0
  "$@" || status=$?
  rmdir "$mutex" 2>/dev/null || true
  return $status
}

claim_slot() {
  local slot
  if slot=$(my_slot); then
    mkdir -p "$(lock_dir "$slot")"
    echo "$root" >"$(lock_dir "$slot")/owner"
    echo "$slot"
    return 0
  fi
  for slot in "${!SLOTS[@]}"; do
    [[ "$(slot_state "$slot")" == free ]] || continue
    rm -rf "$(lock_dir "$slot")"
    mkdir -p "$(lock_dir "$slot")"
    echo "$root" >"$(lock_dir "$slot")/owner"
    echo "$slot"
    return 0
  done
  return 1
}

# Branches with dev-env need `pnpm run dev`, which serves /env.js. Test for
# package.json because switching branches can leave an ignored node_modules behind.
uses_dev_env() { [[ -f "$root/packages/dev-env/package.json" ]]; }

port_up() { curl -s -o /dev/null --max-time 5 "http://localhost:$1"; }

port_is_ours() {
  local pid
  for pid in $(listener_pids "$1"); do
    is_ours "$(pid_cwd "$pid")" && return 0
  done
  return 1
}

print_env() {
  local slot=$1
  local ports=(${SLOTS[$slot]})
  echo "export CONSUMER_BASE_URL=http://localhost:${ports[0]}"
  echo "export ADVISOR_BASE_URL=http://localhost:${ports[1]}"
  echo "export ADMIN_BASE_URL=http://localhost:${ports[2]}"
}

cmd_status() {
  local slot state
  for slot in "${!SLOTS[@]}"; do
    state=$(slot_state "$slot")
    printf 'slot %s  %s  %s\n' "$slot" "${SLOTS[$slot]// //}" "$state"
  done
  if slot=$(my_slot); then
    local ports=(${SLOTS[$slot]}) i
    echo
    echo "this checkout: slot $slot ($root)"
    for i in 0 1 2; do
      if port_is_ours "${ports[$i]}"; then state=up; else state=down; fi
      printf '  %-8s http://localhost:%s  %s\n' "${APP_NAMES[$i]}" "${ports[$i]}" "$state"
    done
    echo "  logs     $(lock_dir "$slot")"
    echo
    print_env "$slot"
  else
    echo
    echo "this checkout: no servers running ($root)"
  fi
}

cmd_env() {
  local slot
  slot=$(my_slot) || die "no servers running for $root; run start first"
  print_env "$slot"
}

kill_groups() {
  local signal=$1 pgid own_pgid
  shift
  own_pgid=$(ps -o pgid= -p $$ | tr -d ' ')
  for pgid in "$@"; do
    [[ -n "$pgid" && "$pgid" != "$own_pgid" ]] || continue
    kill "-$signal" -- "-$pgid" 2>/dev/null || true
  done
}

stop_slot() {
  local slot=$1 port pid pgid groups=() leftovers
  while read -r pgid; do
    [[ -n "$pgid" ]] && groups+=("$pgid")
  done < <(cat "$(lock_dir "$slot")/pgids" 2>/dev/null || true)

  # Servers a human started with `pnpm dev` have no recorded groups, so find
  # them through the listeners this checkout owns.
  for port in ${SLOTS[$slot]}; do
    for pid in $(listener_pids "$port"); do
      is_ours "$(pid_cwd "$pid")" || continue
      pgid=$(ps -o pgid= -p "$pid" | tr -d ' ')
      [[ -n "$pgid" ]] && groups+=("$pgid")
    done
  done

  [[ ${#groups[@]} -gt 0 ]] && kill_groups TERM "${groups[@]}"

  local waited=0
  while [[ $waited -lt 25 ]]; do
    leftovers=0
    for port in ${SLOTS[$slot]}; do port_is_ours "$port" && leftovers=1; done
    for pgid in ${groups[@]+"${groups[@]}"}; do group_alive "$pgid" && leftovers=1; done
    [[ $leftovers == 0 ]] && break
    sleep 0.2
    waited=$((waited + 1))
  done

  [[ ${#groups[@]} -gt 0 ]] && kill_groups KILL "${groups[@]}"
  for port in ${SLOTS[$slot]}; do
    for pid in $(listener_pids "$port"); do
      is_ours "$(pid_cwd "$pid")" || continue
      kill -KILL "$pid" 2>/dev/null || true
    done
  done
  rm -rf "$(lock_dir "$slot")"
}

cmd_stop() {
  local slot
  slot=$(my_slot) || {
    echo "no servers running for $root"
    return 0
  }
  stop_slot "$slot"
  echo "stopped slot $slot ($root)"
}

cmd_start() {
  local slot i all_up=1
  slot=$(with_mutex claim_slot) || {
    cmd_status >&2
    die "all ${#SLOTS[@]} slots are in use by other checkouts"
  }
  local ports=(${SLOTS[$slot]}) lock
  lock=$(lock_dir "$slot")

  for i in 0 1 2; do port_is_ours "${ports[$i]}" || all_up=0; done
  if [[ $all_up == 1 ]]; then
    cmd_status
    return 0
  fi

  # Anything half-running is restarted so the watchers and all three apps match.
  stop_slot "$slot"
  mkdir -p "$lock"
  echo "$root" >"$lock/owner"
  cd "$root"

  echo "slot $slot: building workspace packages (log: $lock/build.log)"
  local build_filters=()
  for i in 0 1 2; do build_filters+=("--filter=${APP_PACKAGES[$i]}^..."); done
  pnpm exec turbo run build "${build_filters[@]}" >"$lock/build.log" 2>&1 || {
    tail -40 "$lock/build.log" >&2
    rm -rf "$lock"
    die "package build failed"
  }

  local app_env=(env) app_cmd
  if uses_dev_env; then
    # Shell values outrank the env files, so clear any that would bypass the slot.
    app_env+=(-u PORT -u CONSUMER_URL -u ADVISOR_URL -u ADMIN_URL
      "CONSUMER_PORT=${ports[0]}" "ADVISOR_PORT=${ports[1]}" "ADMIN_PORT=${ports[2]}")
  fi

  # Job control gives each background job its own process group, which is what
  # lets stop take down turbo and next along with all their children.
  set -m
  nohup pnpm exec turbo run dev --concurrency=64 '--filter=!./apps/*' \
    >"$lock/watch.log" 2>&1 </dev/null &
  echo $! >>"$lock/pgids"
  for i in 0 1 2; do
    if uses_dev_env; then app_cmd=(run dev); else app_cmd=(exec next dev -p "${ports[$i]}"); fi
    nohup "${app_env[@]}" pnpm --filter "${APP_PACKAGES[$i]}" "${app_cmd[@]}" \
      >"$lock/${APP_NAMES[$i]}.log" 2>&1 </dev/null &
    echo $! >>"$lock/pgids"
  done
  set +m

  local deadline=$((SECONDS + START_TIMEOUT_SECONDS)) pending
  while :; do
    pending=""
    for i in 0 1 2; do
      { port_is_ours "${ports[$i]}" && port_up "${ports[$i]}"; } || pending+=" ${APP_NAMES[$i]}"
    done
    [[ -z "$pending" ]] && break
    if [[ $SECONDS -ge $deadline ]]; then
      for i in 0 1 2; do tail -15 "$lock/${APP_NAMES[$i]}.log" >&2; done
      die "timed out waiting for:$pending (servers left running; logs in $lock)"
    fi
    sleep 2
  done
  cmd_status
}

case "${1:-}" in
  status) cmd_status ;;
  start) cmd_start ;;
  stop) cmd_stop ;;
  env) cmd_env ;;
  *) die "usage: dev-servers.sh status|start|stop|env" ;;
esac
