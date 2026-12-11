# Ashley v. Hawkins

- Court: Supreme Court of Texas
- Docket: 07-0572
- Decided: 26 June 2009 (293 S.W.3d 175)
- CourtListener cluster: 895140
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.003(a))

## Facts (from the opinion)

Ashley and Hawkins collided in Montgomery County on 31 May 2003. Ashley moved
to California in 2004. Hawkins sued for personal injuries on 1 April 2005;
Ashley was served in California on 10 May 2006.

## What was decided

Section 16.063 (absence from the state) does not toll limitations against a
defendant amenable to service under the long-arm statute; *Vaughn v. Deitz*
overruled. "Hawkins was required to file suit and serve Ashley by May 31,
2005." She did not show diligence in serving after that date, so the trial
court's summary judgment for Ashley was reinstated. Reversed: the court of
appeals had held § 16.063 tolled limitations while Ashley was out of Texas.

## Governing date

The day the claim accrued (the collision), 31 May 2003: the rule counts from it.

## Formalization notes

- Action: `personalInjury`; no disability.
- Not modelled: § 16.063 tolling (the block cites § 16.063 but has no field for
  the defendant's absence), and diligence in service, which decided the case
  once the period was fixed. So the reversed court-of-appeals result (tolling)
  cannot be claimed; only the period and its last day are checked.

## Analysis

All claims hold but are stale because § 16.003 was amended after 2003 (2005
S.B. 15, adding the § 16.0031 asbestos/silica cross-reference), which does not
affect a personal-injury collision claim.
