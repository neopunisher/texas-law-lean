# Jenkins v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 64000 to 64004
- Decided: 16 February 1983; on the State's rehearing 4 November 1987
  (740 S.W.2d 435)
- CourtListener cluster: 1655534
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Murder by stabbing, 23 September 1978; convicted 21 February 1979. The charge
submitted murder, voluntary manslaughter and aggravated assault, and the murder
paragraph did not require the State to disprove sudden passion. There was no
objection, and the point was not briefed. The defense told the jury throughout
that the case was murder or self-defense, not a lesser offense. The 1983
opinion reversed the murder conviction for unassigned fundamental error.

## What the court decided

On rehearing, after *Almanza*: the error is not fundamental and, if it had been
raised, was not egregiously harmful. Murder conviction affirmed.

> "Given the state of the record and the strategy used by the defense, we cannot say that the unobjected-to jury charge error caused egregious harm to appellant."

## Formalization notes

- `contested := false`: the defense disclaimed sudden passion, and the court
  found it not raised by the testimony. The dissent disagrees.
- `givenWrongly := true`, `raisedByEvidence := false`: the trial court did
  charge on voluntary manslaughter and stated the murder paragraph wrongly.
- Not claimed: the 1983 reversal, which was overruled. Run with the 1983 date the
  rules give `some false` (no omitted-element category in `fundamental`; see
  `texcrimapp-1979-porter-v-state-1501761`).
- The probation revocations are not modelled.

Not legal advice.
