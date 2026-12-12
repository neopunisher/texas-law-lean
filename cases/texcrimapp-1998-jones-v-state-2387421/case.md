# Jones v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 28 October 1998
- CourtListener cluster: 2387421
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On 4 February 1995 a store investigator saw appellant put items (deodorant, a
rub and lip balm) in his pocket and leave without paying. She and two others
stopped him outside and brought him back in. Inside, he punched her in the face,
breaking her glasses, and bit one of the others. The items were recovered from
his pockets. Appellant testified that he did not intend to steal, had not left
the store, did not assault anyone and "did self-defense". He was convicted of
robbery.

## What the court decided

Affirmed the court of appeals, which had reversed: instructions on the lesser
offenses of misdemeanor assault and misdemeanor theft should have been given. A
jury could believe the denial of theft and still find the blow, or believe the
theft and disbelieve the assault:

> "appellant's testimony that he did not steal or intend to steal negated the theft element of the robbery charge."

Results checked:

1. On the State's account the facts are robbery (the charge submitted).
2. With the blows but no intent to steal, there is no robbery.
3. With the theft but no assault, there is no robbery.

## Formalization notes

- Governing date: the offense, 4 February 1995. § 29.02 has not changed.
- `timing := .immediateFlight`: the blows came after he had been stopped and
  walked back inside, with the items still on him. The opinion does not analyse
  "in the course of committing theft" on the State's account.
- `harm.physicalPain`: inferred from a punch that broke glasses and a bite.
- Account 2: `intendedToDeprive := false`, `intendedToGetOrKeep := false`
  (he says he was not stealing).
- Account 3: no injury caused with a culpable mental state and no threat. The
  court lets the jury believe he committed no assault; how self-defense would do
  that is a defence, which the block does not model.
- Claim 1 is the premise of the charge, not a holding: the court did not review
  the sufficiency of the robbery evidence.
- Not modelled: the rule on when a lesser included offense instruction is due.
  The claims test only why those facts would be less than robbery.
