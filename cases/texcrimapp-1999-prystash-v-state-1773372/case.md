# Prystash v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 72572 (3 S.W.3d 522)
- Decided: 15 September 1999
- CourtListener cluster: 1773372
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Prystash agreed to murder for pay and engaged another to do the shooting, on 9
November 1994. He was convicted of capital murder in July 1996 and sentenced to
death. The guilt charge let the jury convict him as a party, so art. 37.071,
§ 2(b)(2) called for the "anti-parties" issue. Before trial his counsel said
the defense did not want that question, and the court left it out. He asked for
a reasonable-doubt instruction on unadjudicated offenses, which was refused; the
charge did require the State to prove each special issue beyond a reasonable
doubt.

## What the court decided

He cannot complain of the omission he requested (invited error); *Powell v.
State* (1994) was overruled so far as it held otherwise. No separate burden
instruction on extraneous offenses is owed in a capital case. Affirmed.

> "we will not permit this appellant to complain of the trial court's deleting a
> jury charge as he requested."

Results checked:

1. The omitted special issue does not reverse: he asked for the omission.
2. Rejected: that he may complain although he asked (the dissent, *Powell*).
3. No reasonable-doubt instruction on extraneous offenses. **Fails under the block.**

## Formalization notes

- Governing date: the offense, 9 November 1994.
- `defendantAskedForIt := true` is counsel's statement that the defense did not
  want the issue, quoted in the opinion.
- The block's header cites this very case for invited error, so claims 1 and 2
  check that the block states the rule, not an independent application.
- `reversal` is framed on art. 36.19; here the error is in a capital punishment
  charge under art. 37.071, to which the court applied the same invited-error
  doctrine.
- Not modelled: the special issues' effect on the sentence when one is omitted,
  the refused holdout instruction, the limiting instructions, voir dire and the
  expert evidence.
- Not legal advice.

## Analysis of the failing claim

Claim 3: art. 37.07, § 2(b) is "Except as provided by Article 37.071 or 37.072",
and the court held *Mitchell*'s instruction "inapplicable to the capital
sentencing structure". `needsReasonableDoubtCharge` has no input for a capital
trial and says one is owed. **Block gap: no capital exclusion** (the same as in
*Jackson v. State*, cluster 2425752).

The report marks all three claims *stale* because art. 37.07 was amended after
9 November 1994. The amendments do not explain claim 3: the function takes no
date and no capital input, so it answers the same for any day.

## Update: block revised

`needsReasonableDoubtCharge` now takes `deathSought`; the claim passes it. The analysis above of a failing claim no longer applies.
