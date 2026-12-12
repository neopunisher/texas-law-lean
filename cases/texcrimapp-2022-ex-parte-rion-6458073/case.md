# Ex parte Rion

- Court: Court of Criminal Appeals of Texas, No. PD-1096-19
- Decided: 6 April 2022 (substituted for the withdrawn opinion of 27 October 2021,
  cluster 5293765)
- CourtListener cluster: 6458073
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§ 6.03)

## Facts (from the opinion)

On 1 August 2015 Rion drove about 71 miles per hour where the limit was 40,
crossed the median and hit another car. Its driver was injured; its passenger
died four days later. A jury acquitted him of manslaughter and of criminally
negligent homicide for the death. The State then prosecuted him for aggravated
assault, recklessly (or intentionally or knowingly) causing bodily injury with a
deadly weapon, for the driver's injuries. He pleaded collateral estoppel.

## What the court held

The Fifth Court of Appeals held that the first jury had decided he was not
reckless in causing the collision, which barred reckless aggravated assault. The
CCA reversed: recklessness has no form that attaches to the nature of conduct;
both offenses are result-of-conduct offenses; the acquittal decided only that he
was not aware of and disregarding a risk of death.

> "a person cannot be reckless as to the conduct itself (“nature of conduct”)"

Results checked:

1. Recklessness is never met as to the nature of conduct (§ 6.03(c)), though
   intent and knowledge can be (§ 6.03(a)–(b)).
2. Recklessness is met as to a result.
3. The first verdict (no awareness of a risk of death) is not recklessness as to
   the death.

## Formalization notes

- Governing date: the offense, 1 August 2015.
- `reckless` sets every ingredient of § 6.03(c) to true, so that claim 1 shows
  no findings could make the nature of conduct reckless.
- The acquittal is entered as `awareOfRisk := false` for the death result, as
  the court reads the verdict (causation not being a rational path).
- Not modelled, and the larger part of the holding: collateral estoppel (no
  block); that a jury's finding about a risk of death does not settle awareness
  of a risk of bodily injury (the block holds one `Mind` per element and has no
  relation between two different results, so a claim about it would be true by
  construction and is not made); that manslaughter and assault by causing bodily
  injury are result-of-conduct offenses (the case must say which elements an
  offense has).
- Not legal advice.
