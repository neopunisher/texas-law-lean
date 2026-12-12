# Earls v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 9 April 1986 (707 S.W.2d 82)
- CourtListener cluster: 2458326
- Blocks: `TxLaw.Rules.Theft`, `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

On 14 February 1981 Earls told a store cashier he was robbing her and pulled up
his shirt so that she thought he had a gun. She took the money from the
register and then from her purse and gave it to him; he also took two packs of
cigarettes. No weapon was found. He was indicted for robbery (§ 29.02(a)(2)),
alleging that it was "in the course of committing theft". The jury was also
charged on theft from a person, convicted him of that, and assessed ten years
and a $5,000 fine. The amount taken is not stated.

## What the court held

Affirmed. Theft from a person is a lesser included offense of robbery under
art. 37.09(1); "from the person" needs no touching; theft from a person is a
felony whatever the value; and the State may charge under any penalty provision
the conduct meets.

> "Therefore, theft is a lesser included offense of robbery under Art.
> 37.-09(1)."

Results checked:

1. Theft from a person is a felony regardless of value.
2. Under the 1981 text it was a third degree felony.
3. The theft from a person given to the jury was a lesser included offense of
   the robbery charged.

## Formalization notes

- Governing date: the offense, 14 February 1981. The theft block has no dated
  rule before 2011.
- `fromPersonCorpseOrGrave := true`: she handed him the money. That no touching
  is needed is the court's reading of the words, which the block does not
  compute; it takes the fact as a Boolean, so claim 1 tests only that the grade
  does not turn on value.
- Value: not stated. $50 is used, and the claim is checked at $1 too.
- Art. 37.09: robbery as charged is given the facts "theft" (appropriation with
  intent to deprive, as the court reads the allegation "in the course of
  committing theft"), intent to obtain or maintain control, and the threat.
  Theft from a person is theft plus the taking from the person, which the court
  itself calls an element the theft charge "must also include". Both mental
  states are coded `knowing`, so the comparison turns on the facts alone.
- That plain theft is included is not claimed: it is built into the coding of
  the robbery's facts (and § 29.01 lets an attempt satisfy "in the course of
  committing theft").

## Analysis

Claim 3 is recorded as disputed. Art. 37.09(1) asks whether the lesser offense
"is established by proof of the same or less than all the facts required to
establish the commission of the offense charged". A taking from the person is
not a fact required to establish robbery, which needs no completed taking at
all. The court got there by looking at what "the proof showed". The block takes
the first step of the test from the pleadings and statutes only (*Hall v.
State*, 225 S.W.3d 524 (2007)), which came after this case. The disagreement
assumes the indictment alleged nothing from which a taking from the person
could be deduced; the opinion quotes only "in the course of committing theft".

The third degree grade in claim 2 is stale, not a finding: in 1981 theft from a
person was a third degree felony (former § 31.03(d)(4)(B)); today it is a state
jail felony (§ 31.03(e)(4)(B)).

This case is already the block's authority for letting the State choose the
penalty provision (`CaseLaw.whichGradeGoverns_ruling`).
