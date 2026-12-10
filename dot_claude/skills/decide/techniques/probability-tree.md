# Probability tree

Sources: Jones, *The Thinker's Toolkit*, ch. 13 "The Probability Tree" and
ch. 14 "The Utility Tree". Duke, *Thinking in Bets*, ch. 6 ("Reconnaissance:
mapping the future", "Scenario planning in practice").

## When to use

Go or no-go, or a choice between a few courses of action, where the result
depends on a chain of uncertain events. It replaces "this will probably work"
with a number, and shows which uncertainty the answer hangs on.

## Steps

1. State the decision and the options, including not acting.
2. For each option, list the uncertain events that decide how it turns out, in
   the order they happen.
3. Draw the tree. At every node the branches must not overlap and must cover
   everything that could happen. Add an "other" branch if needed.
4. Put a probability on every branch. Branches at a node sum to 1.0.
   - Use a base rate when one exists: how often has this happened in similar
     cases?
   - Otherwise estimate, and give a range when unsure. A wide range is still
     better than an unstated guess.
   - With no basis at all for preferring one branch, split evenly.
   - Say where each number came from.
5. Multiply along each path to get the probability of each end state. All end
   states for an option must sum to 1.0.
6. Add the end states that count as success. That is the option's chance of
   working. Long chains of likely steps multiply to less than they feel like.
7. If payoffs differ in size, score each end state (money, or 0 to 100 from the
   decision-maker's point of view), multiply by its probability, and sum per
   option. Compare options on that expected value, not on the largest prize.
8. Sensitivity: change each estimated probability across its plausible range.
   Name the branch whose change flips the decision. That is where more
   information or effort is worth the most.
9. Sanity check, then keep the tree. It is the record of what could have
   happened, for judging the decision later.

## Output

```
Option A: <name>
- <event 1 outcome> (0.7, source)
  - <event 2 outcome> (0.6, source) -> success, p = 0.42, value 80
  - <event 2 other>   (0.4)         -> partial, p = 0.28, value 30
- <event 1 other> (0.3)             -> failure, p = 0.30, value 0
Chance of success: 42%. Expected value: 42.

Option B: ...

Recommendation: <option>
Hinges on: <branch>. Flips if its probability is below/above <threshold>.
```
