# Ex parte Walton

- Court: Court of Criminal Appeals of Texas
- Decided: 4 November 1981
- CourtListener cluster: 2385550
- Blocks: `TxLaw.Rules.PE.RobberyAndBurglary`, `TxLaw.Rules.CR.JuryChargeAndPunishment`,
  `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

The petitioner's first conviction, for robbery with two prior felonies and a life
sentence, was reversed for a defective charge. He was indicted again for the same
conduct of 18 July 1975 with the same priors; the new indictment said "serious"
bodily injury. The State abandoned the enhancement paragraphs, he pleaded guilty
and was convicted of robbery, and was given 15 years. In habeas he claimed he was
convicted on the elements of aggravated robbery and had been re-indicted for a
harsher offense out of vindictiveness.

## What the court held

Relief denied. Even if the second indictment charged aggravated robbery, robbery
is included in it:

> "A conviction for robbery under an indictment charging aggravated robbery is entirely proper"

and with the two priors alleged both indictments carried automatic life under
§ 12.42(d). He had not sustained his burden on vindictiveness.

Results checked:

1. Robbery is second degree; with serious bodily injury it is aggravated, first degree.
2. Robbery is a lesser included offense of aggravated robbery.
3. With the priors, both indictments carried the same penalty.
4. That penalty was life.

## Formalization notes

- The nature of the injury is not stated; "serious" is taken as a substantial risk
  of death, and the mental state as knowing.
- The two Offense values differ only in the injury required, which is how §§ 29.02
  and 29.03(a)(1) differ.
- The priors' dates are not stated; sequence is taken from the first trial's life
  sentence under § 12.42(d).
- Vindictive prosecution is not modelled.

## Analysis

Claims 1 to 3 agree with the court. Claim 4 fails and is stale: today's § 12.42(d)
gives life or 25 to 99 years; in 1975 it fixed life. The block has no version
before 1 September 1994.
