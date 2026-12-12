# Alexander v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 1
- Docket: 59541
- Decided: 12 November 1980 (607 S.W.2d 551)
- CourtListener cluster: 1787442
- Blocks: `TxLaw.Rules.PE.RobberyAndBurglary`, `TxLaw.Rules.PE.CulpabilityAndParties`

## Facts (from the opinion)

On the evening of 4 July 1977 a San Antonio house was broken into (screen cut,
back door forced) and a television taken, without the owner's permission.
Alexander drove Ray and Grady to the scene, waited, and drove them away with the
television. There was no evidence he entered the house. He testified he did not
know what they were doing; the trial judge rejected that. He was convicted of
burglary of a habitation.

## What the court held

Since he did not enter, he could be guilty only as a party under § 7.02(a)(2);
mere presence is not enough; the evidence was sufficient that he was a party.
Affirmed.

> "for him to be guilty of burglary he must be shown to have acted as a party to
> the offense"

Results checked:

1. The entry and theft were burglary of a habitation, first degree.
2. Alexander's own conduct, with no entry, was not burglary.
3. Driving the others, with the intent the trial judge found, made him a party.
4. Mere presence would not.

## Formalization notes

- Governing date: the offense, 4 July 1977.
- `bodyInside := true` for Ray and Grady (the house was broken into and the
  television carried out); `committed` is theft.
- Alexander's conduct: `acts := [.aided]` (drove them to and from the house).
  `wantedOffense := true` is the trial judge's finding, taken as given; the
  sufficiency of that inference is not tested.
- The required culpability field does not matter to § 7.02(a)(2).
- The 15-year sentence with enhancement is not modelled.
- The two party claims are reported stale only because § 15.01, another section
  of the same block, was amended in 1994. They use § 7.02(a), not § 15.01.
