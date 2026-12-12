# In re R.J.G.

- Court: Supreme Court of Texas (Huddle, J.), No. 22-0451
- Decided: 15 December 2023
- CourtListener cluster: 9452857
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, former Family Code § 161.001(b)(1)(O))

## Facts (from the opinion)

The mother failed to collect her two older children from daycare one night and
lied to police about why. The Department took all three children the next day
under an emergency order. The court-ordered plan required, among other things,
parenting classes and substance-abuse classes at a named provider, with
certificates of completion, and individual counseling. She could not reach the
provider during the pandemic, took the classes with the Department's approval
from a counselor and then elsewhere, stayed drug-free, kept a job and a stable
home and visited. The caseworker had no certificate and testified that the
mother had complied, but not in the way she was ordered to. After a bench trial
the court found that she failed to complete the plan, held that substantial
compliance does not count, found best interest and terminated on (O) alone. The
court of appeals affirmed. The mother did not dispute nine months in the
Department's conservatorship after a Chapter 262 removal for abuse or neglect.

## What the court decided

Legally insufficient evidence under (O); the termination of the mother's rights
is vacated. A requirement must be specifically established in the written plan,
and noncompliance that is trivial or immaterial does not justify termination.

> "the particular act of
> noncompliance in question—the failure of Mother to provide the
> Department a certificate demonstrating what the caseworker concedes
> she knew—is too trivial and immaterial"

Results checked:

1. Ground (O) is not established.
2. The mother's rights may not be terminated.

## Formalization notes

- Governing date: no petition or order dates are given. The removal was around
  the start of the pandemic and the court of appeals decided in April 2022, so
  1 January 2020 (filing) and 1 October 2021 (order) stand in. Both are before
  (O) was repealed (1 September 2025).
- `missedCourtOrderedTasks` = true. The trial court found she failed to complete
  the plan, and the Court assumed the certificate requirement, which is written,
  could be found unmet. The counseling complaint adds nothing: the plan set no
  benchmark.
- `monthsInConservatorship` = 14: trial came after the report made one year
  after removal and a discharge two months later. Only "at least nine" matters,
  and it was undisputed.
- `removedForAbuseOrNeglectUnder262`: undisputed (footnote 10).
- `unableToComply` and `goodFaithAndNotAtFault` are left false; the Court did
  not decide the § 161.001(d) defense.
- `bestInterestFound`: the trial court's finding, not reviewed by the Court.
- Not legal advice.

## Analysis

Both claims fail, and the fault is the block's. `established` for (O) asks only
whether some court-ordered task was not done (plus nine months, the removal and
the (d) defense). It has no input for how much the missed task matters, so any
technical failure proves the ground and `mayTerminate` follows.

The statute says the parent "failed to comply with the provisions of a court
order that specifically established the actions necessary for the parent to
obtain the return of the child", and that the court "may order termination".
*R.J.G.* reads those words to leave out trivial or immaterial noncompliance. The
block already carries case-law glosses (for (E), and *E.C.R.* for (O)); this one
is missing. It would need a field such as "the noncompliance was material in
light of the whole plan". The formalization cannot avoid the gap without setting
`missedCourtOrderedTasks` to false, which would put the holding into the facts.

(O) was repealed by H.B. 116 effective 1 September 2025, so the gap matters for
orders rendered before then.

## Update (2026-12-11)

`ParentFacts.noncomplianceTrivial` was added, and is set here from the Court's
characterization of the missing certificate. Whether a failure is trivial is a
judgment the block does not compute, so these claims test only what follows from
that characterization.
