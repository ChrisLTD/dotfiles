# Hypothesis testing

Source: Jones, *The Thinker's Toolkit*, ch. 11 "Hypothesis Testing".

## When to use

Diagnosing a cause, or deciding which of several explanations or predictions is
true. It stops the habit of taking the first explanation that fits and then
collecting support for it.

The governing idea: evidence that fits a hypothesis proves little, because it
usually fits the others too. Rank hypotheses by how little evidence contradicts
them, not by how much supports them.

## Steps

1. List every plausible hypothesis, including ones you think are unlikely. Drop
   the implausible and merge the similar. They must be mutually exclusive.
2. Build a matrix with hypotheses as columns and evidence as rows.
3. List the significant evidence. Include:
   - Absent evidence: what you would expect to see if a hypothesis were true
     and do not see.
   - The answer to "what evidence, not yet in hand, would refute one of
     these?" If it can be obtained, get it and add it.
   For each item note the source and how the source would know.
4. Work across, one row at a time. Mark each cell consistent (C), inconsistent
   (I) or ambiguous (?), with a short reason for every I. Consistent means only
   that the hypothesis could still be true.
5. Refine. Add or reword hypotheses the matrix suggests, add evidence for them
   and test it against every column. Remove rows that are consistent with every
   hypothesis and list them separately. They cannot discriminate.
6. Work down each column. Recheck the validity of each inconsistent item and
   the assumptions behind it. Eliminate hypotheses with solid inconsistent
   evidence.
7. Rank the survivors by the weakness of the evidence against them. This is a
   judgment about strength, not a count of I marks.
8. Sanity check. Before presenting the leading hypothesis, find positive
   evidence for it. Elimination picks the survivor. It does not prove it.

## Output

```
| Evidence | H1 <name> | H2 <name> | H3 <name> |
|---|---|---|---|
| ... | C | I: <reason> | ? |

Non-discriminating evidence (removed): ...
Eliminated: <hypothesis>, by <evidence>
Most likely: <hypothesis>. Evidence against it: <none or what>
Next check: <the one piece of missing evidence that would best separate the survivors>
```
