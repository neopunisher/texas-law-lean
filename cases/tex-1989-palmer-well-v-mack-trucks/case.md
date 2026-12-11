# Palmer Well Services, Inc. v. Mack Trucks, Inc.

- Court: Supreme Court of Texas (per curiam)
- Docket: C-8356
- Date: 12 July 1989
- CourtListener cluster: 1775696
- Citation: 776 S.W.2d 575 (Tex. 1989)

## Facts (from the opinion)

Paul Quinonez, an employee of Palmer Well Services, was injured when a hot oil
treatment unit exploded. The jury returned a 10–2 take-nothing verdict.
After the verdict Palmer discovered that one of the ten majority jurors, Ira
Anderson, was under a pending felony indictment. Mack Trucks conceded the
indictment and did not argue that Palmer lacked diligence. The court of appeals held that
Anderson "should have been excluded from the panel" but affirmed because
Palmer showed no material injury.

## Holding

Section 62.102 "disqualifies a person to serve as a petit juror if he is
'under indictment or other legal accusation of misdemeanor or felony theft,
or any other felony.'" Because the verdict was rendered by fewer than ten
qualified jurors, Palmer was materially injured as a matter of law. The court
reversed and remanded for a new trial. Both courts agreed that Anderson was
disqualified. The Supreme Court reversed only on injury, which the block does
not model.

## Formalization notes

- Block: `GV.JuryServiceQualificationsAndPay` (§ 62.102 qualifications).
- Governing date: the trial (not given in the opinion; before July 1989).
- `underAccusation := true`: the conceded pending felony indictment.
- The county, its population, and Anderson's age are not given. They do not
  affect the result (§ 62.102(b) is not reached), so neutral values are used.
  All other qualifications take the block's defaults (qualified).
- Not modelled: Rule 292 (ten jurors must concur), Rule 327, and harm.

## Analysis

Both claims hold under today's text but are stale. § 62.102 was amended
after the trial, among others by S.B. 451 (2005), and the checker's history
starts in 2000. The 1988 text the court quotes ("under indictment or other
legal accusation of misdemeanor or felony theft, or any other felony") and
today's (a)(9) ("under indictment or other legal accusation for misdemeanor
theft or a felony") disqualify the same person here. A dated rule should
agree.
