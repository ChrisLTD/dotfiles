# Premortem and backcast

Source: Duke, *Thinking in Bets*, ch. 6 ("Backcasting: working backward from a
positive future", "Premortems: working backward from a negative future").

## When to use

After a leading answer exists, before recommending it. Looking forward from
today, plans assume conditions hold and things go right. Looking back from an
imagined end state surfaces more reasons, and imagining failure gives
permission to name problems that optimism hides.

## Steps

1. Set the horizon: the date by which the decision will have clearly worked or
   not.
2. Backcast. Assume it is that date and the decision succeeded. List what had
   to happen: the events, the decisions, the things that went your way. Mark
   any that are unlikely or outside your control. If success needs several of
   those, the goal may be too ambitious.
3. Premortem. Assume it is that date and the decision failed. List the reasons,
   at least five, drawing on comparable efforts that failed. Include causes
   that are nobody's fault: bad luck, outside changes, missing information.
4. For each failure cause, estimate likelihood and damage. Keep the top three.
5. For each of the top three, write one of:
   - Prevent: a change to the plan that makes it less likely.
   - Detect: an early sign to watch for, which becomes a tripwire in
     `confidence.md`.
   - Accept: a stated risk with a planned response.
6. Compare the two pictures. Success and failure probabilities share 100%. If
   the failure list is long and plausible, lower the estimate of success, and
   reconsider the recommendation if it no longer clears the bar.

## Output

```
Horizon: <date>
Success required: <list, with unlikely or uncontrolled items marked>
Failure causes:
| Cause | Likelihood | Damage | Response (prevent / detect / accept) |
|---|---|---|---|
Changes to the recommendation: ...
Revised chance of success: <percent>
```
