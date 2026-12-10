# Confidence, what would change it, tripwires

Sources: Duke, *Thinking in Bets*, ch. 2 ("Wanna bet?", "Redefining
confidence") and ch. 6 ("Ulysses contracts: time traveling to precommit").
Jones, *The Thinker's Toolkit*, ch. 2 ("Analytic Confidence"), ch. 11
(Alexander's question) and ch. 13 (probability words).

## When to use

Last, on every recommendation. An answer without a stated confidence reads as
certain, and the more an answer rests on judgment instead of fact, the less
certain it should be.

## Steps

1. Vet the beliefs the recommendation rests on. For the two or three that
   matter most, ask as if money were on it:
   - How do I know this, and how good and how current is the source?
   - What similar things have I been confident about and wrong?
   - What are the plausible alternatives?
   - What might the user or someone else know that I do not?
   Label each belief as verified, reported or assumed.
2. State confidence as a percentage, or a range when unsure. Never 0% or 100%.
   Replace words like "likely" and "probably" with numbers, because they mean
   different things to different readers. Say what the number is confidence
   in: that this is the best option, or that it will succeed. They differ.
3. State what the rest of the percentage is: the specific ways this could be
   the wrong call.
4. State what would change the answer: the new fact or result that would make
   you recommend something else. If nothing could, the confidence is not
   honest.
5. Name the cheapest check that would move the number most, and whether it is
   worth doing before deciding.
6. Set tripwires with the user now, while nobody is invested in the outcome:
   - The observable condition, with a number and a date.
   - The action already agreed to when it trips (stop, revert, re-decide).
   Include the detect items from the premortem. The point is that the later
   decision to reverse is made in advance, not under sunk cost.

## Output

```
Recommendation: ...
Confidence: <percent or range> that <what exactly>
Rests on: <belief> (verified / reported / assumed), ...
Could be wrong because: ...
Would change my answer: ...
Cheapest useful check: ...
Tripwires:
- If <condition> by <date>, then <action>
```
