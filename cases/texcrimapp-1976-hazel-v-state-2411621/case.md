# Hazel v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 31 March 1976
- CourtListener cluster: 2411621
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09),
  `TxLaw.Rules.PE.CulpabilityAndParties` (§ 6.02)

## Facts (from the opinion)

Appellant was indicted under former § 46.05 for intentionally and knowingly
possessing a pistol away from the premises where he lived after a robbery
conviction. Tried to the court, he was found guilty of the misdemeanor of
unlawfully carrying a pistol under § 46.02 (eight months). Officers had seen
him in a parked car, apparently intoxicated; when he got out, the dome light
showed the pistol on the floorboard under his feet. He was alone in the car.

## What the court held

Affirmed. Unlawfully carrying is a lesser included offense of felon in
possession on these facts, because the pistol on the floorboard proves both
carrying "on or about the person" and possession:

> "Since the two are provable by the same facts"

Both offenses require a culpable mental state (§ 6.02), though the court read
§ 46.05 (and, oddly, § 46.02) as prescribing none. The evidence was sufficient
and the pistol was lawfully seen in plain view.

Results checked:

1. Former § 46.05, silent on mental state, requires intent, knowledge or
   recklessness.
2. § 46.02 requires the same.
3. § 46.02 is a lesser included offense of the § 46.05 offense charged.

## Formalization notes

- The offense date is not in the opinion; 1 January 1975 is assumed.
- `possessionDefinition` prescribes nothing and says nothing about dispensing:
  former § 46.05(a) as quoted in *Ex parte Eldridge* (cluster 1774017).
- The opinion quotes § 46.02(a) with "intentionally, knowingly, or recklessly"
  and yet says it prescribes no mental state. The words are entered as quoted
  (`prescribes := some .reckless`); the result is the same either way.
- `charged` holds what the indictment alleges; `carrying` holds § 46.02's
  elements. The handgun/firearm identity is written with one string in both.
  "Carries on or about his person" is not put among the alleged facts: the
  indictment does not allege it, and the court supplied it from the evidence.
- Sufficiency of the evidence and the search are not claimed: they turn on
  findings (carrying, reasonableness of the investigation) that would have to be
  entered as facts.
- `PE.UnlawfulCarryingWeapons` models the 2021 text and was not used.
- Not legal advice.

## Analysis

The two § 6.02 claims hold. The lesser-included result is recorded as
`#disputed`: the block compares the facts required for the offense as alleged
(the pleadings approach of *Hall v. State*, 2007), under which possession away
from home does not include carrying on or about the person. The 1976 court used
the case-by-case test of *Day v. State*, looking at what the trial evidence
proved. The words of art. 37.09(1) ("facts required to establish the commission
of the offense charged") support the block. The result is marked stale because
other articles in the block's heading were amended; art. 37.09 was not.
