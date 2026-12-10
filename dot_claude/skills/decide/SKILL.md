---
name: decide
description: Structure an open decision with a named technique instead of answering from instinct. Use when the user asks which option to pick, what is causing something, whether to go ahead with something uncertain, or says "help me decide", "should I", "which should we", or "decide".
---

Structure the decision before answering it. Each step below points to one file
in `techniques/`. Read the file when you reach the step, then follow it.

This is for an open choice. If the user already has a plan and wants it
stress-tested, use `grill-me` instead.

## 1. Restate the question

Always. Follow `techniques/restate.md` and get the user's agreement on the
question before analyzing anything.

## 2. Pick one structuring technique by question shape

| The question is | Use |
|---|---|
| Choose among 2 to 4 options, mostly qualitative | `techniques/pros-cons-fixes.md` |
| Choose among many options, or criteria that pull in different directions | `techniques/weighted-ranking.md` |
| Diagnose a cause, or decide which explanation is true | `techniques/hypothesis-testing.md` |
| Go or no-go when the outcome depends on uncertain events | `techniques/probability-tree.md` |

If the restatement changes the shape, change the technique. A "should I do X"
question often turns into a choice among options once it is restated.

If a fact would settle a step and you can look it up (code, docs, data), look it
up instead of estimating or asking.

## 3. Attack the recommendation

Once step 2 produces a leading answer, run both:

- `techniques/devils-advocate.md`
- `techniques/premortem.md`

Scale the depth to the stakes and to how hard the decision is to reverse. Do not
skip them because the answer feels obvious. If either one changes the answer, go
back to step 2.

## 4. Close

Always. Follow `techniques/confidence.md`. Every recommendation ends with a
confidence number, what would change it, and the tripwires for reversing.

## Rules

- Show the structure (the table, matrix or tree), not only the conclusion. The
  user should be able to disagree with one cell.
- Record the options considered and the probabilities assigned at decision time.
  A decision is judged later by that record, not by how it turned out. A good
  decision can get a bad result and the reverse (Duke, *Thinking in Bets*, ch. 1
  and ch. 6).
- Every technique ends with a sanity check. If the structured result and
  intuition disagree, find out why before reporting either (Jones, *The
  Thinker's Toolkit*, ch. 2).

## Sources

- Morgan D. Jones, *The Thinker's Toolkit* (1998)
- Annie Duke, *Thinking in Bets* (2018)
