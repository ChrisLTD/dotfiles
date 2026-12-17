---
name: pr-screenshots
description: Generate screenshots of a feature working, for PR descriptions or review, by driving the existing Playwright e2e harness against the locally running app. Use when asked to screenshot a feature, capture the UI, or attach screenshots to a PR. Measured monorepo (measured-fi/measured-app) only.
---

# Generating screenshots with Playwright

Drive the existing e2e harness against the **locally running** app (not a deployed
env) so screenshots reflect the working-tree code. Reuses the harness's Auth0 login.

## Prerequisites

- The target app must be running locally **from this checkout**. Use the `dev-servers`
  skill to check and start it; ports vary per checkout, so don't assume `:3333` or probe
  with `curl`. Before running Playwright, load the checkout's URLs in the same command:
  `eval "$(bash ~/.claude/skills/dev-servers/scripts/dev-servers.sh env)"`.
- `.env.local` must hold the app's login creds (`ADMIN_USERNAME` / `ADMIN_PASSWORD`
  / `ADMIN_TOTP_SECRET`, etc.). The `{app}-setup` project re-logs in automatically
  when the saved `.auth/{app}.local.json` session is stale (>4 min old).

## Steps

1. **Write a temporary spec** under `e2e/tests/{app}/` (e.g. `tests/admin/`) so it
   runs under that Playwright project and inherits its auth. Save images to
   `.scratch/screenshots/`. Template:

   ```ts
   import { expect, test } from '~/helpers/authed-test';

   const SHOT_DIR = '/absolute/path/to/repo/.scratch/screenshots';

   test.describe('capture', () => {
     test.use({ viewport: { width: 1440, height: 900 } });

     test('feature', async ({ page }) => {
       await page.goto('/applications');
       await expect(page.getByTestId('applications-table')).toBeVisible();

       const rows = page.getByTestId('application-row-link');
       await expect(rows.first()).toBeVisible();
       await page.screenshot({ path: `${SHOT_DIR}/01-list.png` });

       // Navigate via href — client-side row clicks are flaky under Playwright.
       const href = await rows.nth(0).getAttribute('href');
       await page.goto(href!);
       const card = page.getByTestId('app-facts-card').first();
       await expect(card).toBeVisible();
       await page.screenshot({ path: `${SHOT_DIR}/02-detail.png` });
     });
   });
   ```

2. **Run local, single worker** (from the `e2e` dir):

   ```bash
   cd e2e && TEST_ENV=local PLAYWRIGHT_FULLY_PARALLEL=false WORKERS=1 \
     npx playwright test tests/admin/<spec>.spec.ts --project=admin --reporter=list
   ```

   Swap `--project` and the base URL per app: `admin` / `advisor` / `consumer`.
   `TEST_ENV=local` reads `.env.local`, which points the base URL at localhost.

3. **Read the PNGs** to confirm the feature rendered as intended.

4. **Clean up** — the capture spec is never committed:

   ```bash
   rm -f e2e/tests/admin/<spec>.spec.ts && rm -rf e2e/test-results e2e/playwright-report
   ```

5. **Deliver** the images (SendUserFile) so they're on hand for the PR.

## One-off captures with playwright-cli

For a single screenshot that nobody needs to reproduce, `playwright-cli` skips the
temporary spec and the cleanup entirely.

Run it through the repo's own Playwright, which needs no install and matches the
version the specs use. The examples write `playwright-cli` for brevity; the real
invocation is `pnpm --filter @measured/e2e-tests exec playwright cli`.

```bash
playwright-cli -s=shot open
playwright-cli -s=shot state-load "$PWD/e2e/.auth/admin.local.json"
playwright-cli -s=shot goto "$ADMIN_BASE_URL/applications"
playwright-cli -s=shot screenshot --filename=.scratch/screenshots/01-list.png
playwright-cli -s=shot close
```

Auth still comes from the harness, so refresh it first with `--project={app}-setup`
when the saved state is older than 4 minutes; a stale file fails silently and lands
you on the Auth0 login page. Its default action timeout is 5s, which these apps can
exceed on a cold route, so `goto` and retry rather than assuming the element is missing.

Use the spec-driven path above for anything you will want to re-capture after a
change, and for a set of shots that has to stay consistent across runs.

## Gotchas

- Prefer a fixed viewport over `fullPage` for long tables — a full-page shot of a
  100-row list is thousands of px tall and unreadable.
- Navigate to a row's `href` instead of clicking it; client-side row-link clicks
  frequently fail to navigate under Playwright.
- If a `pnpm`/`npx` run reports `playwright: command not found`, the shell cwd is
  the repo root — `cd e2e` first (the persisted Bash cwd may have reset).

## Attaching to a GitHub PR

GitHub only hosts images uploaded through its own editor — there is no token/API
path for `user-attachments`. So either drag the delivered PNGs into the PR
description's "Screenshots / Videos" section by hand, or, if the Claude Chrome
extension is connected, upload them through a draft comment box to get hosted URLs
(`mcp__claude-in-chrome__*` tools), then write the URLs into the description with `gh`.

The editor's file input is not in the DOM. GitHub's React editor creates it only when
"Paste, drop, or click to add files" is clicked, and `file_upload` on the button itself
fails with "Element is not a file input".

1. **Open the PR page** (`https://github.com/<owner>/<repo>/pull/<N>`) in a new tab.

2. **Capture the file input** with `javascript_tool` instead of letting the picker
   open, then trigger the comment box's add-files button from script:

   ```js
   const orig = HTMLInputElement.prototype.click;
   HTMLInputElement.prototype.click = function () {
     if (this.type === 'file') {
       if (!this.isConnected) document.body.appendChild(this);
       return;
     }
     return orig.apply(this, arguments);
   };
   const buttons = [...document.querySelectorAll('button')].filter((b) =>
     /Paste, drop, or click to add files/.test(b.textContent ?? '')
   );
   buttons.at(-1)?.click();
   ```

   The last matching button belongs to the new-comment box at the bottom of the page.

3. **Upload**: use `find` to get a ref for the captured input (it shows up as
   "file-input"), then `file_upload` the PNGs onto that ref. Several files in one call
   is fine.

4. **Collect the URLs**: with `javascript_tool`, poll the last textarea on the page
   until it contains one `github.com/user-attachments/assets/` URL per file and no
   "Uploading" placeholder. Read the `<img>` tags from its value.

5. **Edit the description from the shell**, not the browser: read the current body
   with `gh pr view <N> --json body -q .body`, add or swap the `<img>` tags in the
   "Screenshots / Videos" section, and write it back with
   `gh pr edit <N> --body-file <file>`. Preserve every existing image and any other
   manually added content. When replacing a retaken shot, swap only that asset URL.

6. **Clean up**: clear the draft comment (set the textarea value to `''` through the
   native `HTMLTextAreaElement` value setter and dispatch an `input` event so React
   sees it), then close the tab. Never press Comment; the draft box is only a way to
   get hosted URLs.

Notes:

- Never click the add-files button with a real mouse click — that opens the native
  file picker and blocks the extension.
- If the extension isn't connected, don't retry: leave the PNGs in
  `.scratch/screenshots/` and list their absolute paths for the user to drag in.
- The same file-input capture works in the description editor, but the comment box
  avoids opening an edit on the description.
