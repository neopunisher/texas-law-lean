# Texas Highway Department v. Weber

- Court: Supreme Court of Texas
- Decided: 23 March 1949 (rehearing overruled 20 April 1949)
- CourtListener cluster: 5082281
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, `compensableHarm`)

## Facts (from the opinion)

On 23 August 1945 Highway Department employees maintaining the Houston-Alvin
highway burned the grass on its shoulders. The fire spread to leased land next
to it and destroyed much of Weber's hay crop, almost ready for harvest
(damages found: $6,500). The trial court found the damage resulted from some
negligent act or omission of the employees, not authorized by the State, which
did not aid its work. Weber sued with legislative permission. The trial court
gave judgment for the Department; the Court of Civil Appeals reversed and
rendered for Weber.

## What the court decided

Reversed; the trial court's judgment affirmed. The claim sounds in tort, and
§ 17 does not reach it:

> "The spreading of the fire onto the premises of Weber was purely and solely the result of negligence; in no conceivable way can it be said that the hay crop was taken or damaged for public use."

Results checked: the harm is not compensable under § 17; the Court of Civil
Appeals' contrary result is rejected.

## Formalization notes

- Governing date: the fire, 23 August 1945.
- `knewActWasCausingHarm`, `knewDamageSubstantiallyCertain`: false (the finding
  of negligence; the damage was not a necessary result of burning the grass).
- `forPublicUse`: set to **true**, although the court says the crop was not
  damaged for public use. The burning was highway maintenance; setting the field
  false would put the holding into the facts. The result then turns on the
  knowledge element.
- Not legal advice.
