---
name: dev-servers
description: Start, check, or stop local dev servers in the measured-app monorepo (measured-fi/measured-app) ONLY. Do not use in other projects.
---

# Measured app local dev servers

This skill applies ONLY to clones of the measured-app monorepo (measured-fi/measured-app). If unsure, check with `git remote get-url origin`; if the remote is a different repo, this skill does not apply.

Several checkouts and worktrees run servers at the same time, each on its own port slot. **A server answering on a port is not necessarily serving this checkout's code.** Never assume `:3000`, never probe a port with `curl` to decide whether to reuse it, and never kill by port number. Go through the script, which checks which checkout owns each listener.

| Slot | consumer | advisor | admin  |
| ---- | -------- | ------- | ------ |
| 0    | `:3000`  | `:3030` | `:3333` |
| 1    | `:3100`  | `:3130` | `:3133` |
| 2    | `:3200`  | `:3230` | `:3233` |

Packages: consumer `@measured/next-app`, advisor `@measured/advisor-app`, admin `@measured/admin-app`.

## Commands

Run from anywhere inside the checkout:

```bash
bash ~/.claude/skills/dev-servers/scripts/dev-servers.sh status  # every slot's owner, plus this checkout's URLs
bash ~/.claude/skills/dev-servers/scripts/dev-servers.sh start   # claim a slot, start all three apps, wait until they answer
bash ~/.claude/skills/dev-servers/scripts/dev-servers.sh stop    # stop only this checkout's servers
bash ~/.claude/skills/dev-servers/scripts/dev-servers.sh env     # export lines for the e2e base URLs
```

- `start` returns once the apps respond and leaves them running detached, so run it as a normal foreground command. It is a no-op when this checkout's servers are already up, including ones the user started by hand with `pnpm dev`.
- Read the URLs from the output of `start` or `status` and use those. The slot differs between checkouts and between runs.
- If all three slots are taken, `start` fails and lists the owning checkouts. Tell the user; do not stop another checkout's servers.
- Logs are in the directory `status` prints (`consumer.log`, `advisor.log`, `admin.log`, `watch.log`, `build.log`).
- Stop the servers you started when the task is done, so the slot frees up.

## Pointing e2e and playwright-cli at the slot

`e2e/.env.local` hardcodes slot 0. Exported variables take precedence over it, so load the slot's URLs first in the same shell command:

```bash
eval "$(bash ~/.claude/skills/dev-servers/scripts/dev-servers.sh env)"
pnpm --filter @measured/e2e-tests exec playwright test --project=admin-setup --reporter=list
```

That sets `CONSUMER_BASE_URL`, `ADVISOR_BASE_URL`, and `ADMIN_BASE_URL`. Use the same variables for `playwright-cli goto`.

## Limits

- Auth0 login works on all three slots. Adding a fourth slot needs its origins registered in the Auth0 dev tenant as well as a new row in the script.
- On branches without `packages/dev-env/package.json` (before #1442), `apps/*/public/env.js` hardcodes slot 0 for `LOGOUT_URL` and the cross-app links, so on slots 1 and 2 logging out or following a link to another portal lands on slot 0's ports, which may be a different checkout. Navigate to the slot's own URL directly instead. Newer branches generate `/env.js` with the slot's ports.
- The Vite apps (landing `:3020`, signature `:3010`, theme-builder `:3040`) are not started and have no slots. Start one with `pnpm --filter <package> dev` when needed.
