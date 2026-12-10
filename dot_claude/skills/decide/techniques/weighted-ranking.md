# Weighted ranking

Source: Jones, *The Thinker's Toolkit*, ch. 10 "Weighted Ranking".

## When to use

Choosing among five or more options, or among fewer when several criteria pull
in different directions. It prevents three instinctive errors: judging
different options by different criteria, treating all criteria as equally
important, and never comparing each option against every other.

## Steps

1. List every criterion that could matter. Merge near-duplicates.
2. Pair-rank the criteria. Compare each one against every other, give a vote to
   the winner of each pair, and write one line on why it won. With N criteria
   there are N × (N − 1) / 2 comparisons. If the votes do not add up to that,
   a pair was missed.
3. Keep the top three to five criteria. Give them weights that sum to 1.0. Ask
   the user to confirm or adjust the weights before scoring. The weights are
   theirs, not yours.
4. If there are too many options, sort them into high, medium and low first and
   carry only the high group forward. When unsure, sort up.
5. Under each criterion, pair-rank the options the same way and record the
   votes. Where the gaps between options are uneven, split 100 points among
   them instead of using raw votes.
6. Multiply each score by its criterion's weight and sum per option.
7. Rank by total. If the top few are close, rerun steps 5 and 6 on just those.
8. Sanity check. If the result surprises you or the user, look for a missing
   criterion or a wrong weight. Do not adjust scores to get the expected winner.

## Output

```
Criteria (pair-ranked): <ordered list with votes>
Weights: <criterion: weight>, confirmed by user: yes/no

| Option | <criterion A> (w) | <criterion B> (w) | <criterion C> (w) | Total | Rank |
|---|---|---|---|---|---|

Recommendation: <option>. Margin over second: <number>.
The ranking flips if: <the weight or score change that would reorder the top two>
```
