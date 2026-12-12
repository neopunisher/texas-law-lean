# Holcomb v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 29 November 1978 (573 S.W.2d 814)
- CourtListener cluster: 1773754
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§ 6.02)

## Facts (from the opinion)

Holcomb was convicted of burglary of a habitation on an indictment alleging that
on 28 April 1976 he "did then and there unlawfully enter a habitation" without
the owner's effective consent "and therein attempted to commit rape"
(§ 30.02(a)(3)). No culpable mental state was alleged. The words of
§ 30.02(a)(3) name none.

## What the court held

§ 30.02 does not plainly dispense with a mental element, so § 6.02 requires one
for (a)(3); an indictment that omits it is fundamentally defective. Reversed and
prosecution under the indictment dismissed.

> "Since this statute does not plainly dispense with any mental element, one is
> required by Sec. 6.02, supra."

Results checked:

1. Under § 6.02(b), a culpable mental state is required for § 30.02(a)(3).

## Formalization notes

- Governing date: the offense, 28 April 1976.
- The facts are the statute's definition: `prescribes := none` ((a)(3) names no
  mental state), `saysNoneRequired := false`, `offense := .other`.
- § 6.02(c) makes recklessness the least that will do, so the block gives
  `some .reckless`. The court did not say which state suffices; Day v. State
  (532 S.W.2d 302, n.1) doubted that recklessness fits this kind of burglary.
  The claim asks only that some state is required.
- Sufficiency of the indictment is not modelled.
- **Gap in the burglary block:** `RobberyAndBurglary.s3002a3` asks no culpable
  mental state for the entry, so it cannot express what this case requires. I did
  not check whether later cases changed the rule.
