# Melton v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 2052-02
- Decided: 15 October 2003
- CourtListener cluster: 2936084
- Block: `TxLaw.Rules.HS.ControlledSubstancePossession`

## Facts (from the opinion)

On 14 August 2000 a deputy arrested Melton and found in his shorts one plastic
bag holding thirty-five to forty rocks that appeared to be crack cocaine. A
Department of Public Safety chemist testified that the net weight was 5.77
grams. He tested an unspecified number of the rocks, each of which contained
cocaine, but not every rock. The jury convicted of possession of four or more
but less than 200 grams.

## What the court decided

The Third Court of Appeals held the evidence insufficient for four grams or
more, because not every rock was shown to hold cocaine, and rendered a
conviction for possession of less than one gram (§ 481.115(b)). The CCA
reversed and affirmed the trial court: the rocks in one bag could be found to
be one mixture, weighed in aggregate, and the bag

> "contained at a minimum, four grams of cocaine."

Results checked:

1. 5.77 grams of a Penalty Group 1 substance falls under § 481.115(d), a felony
   of the second degree.
2. Rejected: the offense is the state jail felony of § 481.115(b).

## Formalization notes

- Governing date: the offense, 14 August 2000. The block has no dated version of
  the weight ladder, so the claims read today's § 481.115.
- `group := .pg1`: cocaine is in Penalty Group 1 (§ 481.102; taken as a fact).
- `weight := 5770` milligrams: the chemist's net weight of the whole contents of
  the bag. Whether the untested rocks could be counted was the disputed point.
  It is a question of the sufficiency of the evidence, which no block computes;
  the claims test only the weight ladder applied to the aggregate weight of the
  bag, as § 481.115 and § 481.002(5) weigh a mixture. The court of appeals'
  result rested on a smaller proven weight, so the second claim does not test
  its evidentiary reasoning.
- The 6.4 grams the deputy measured in the field is not used (the opinion says
  it may have included the bag). It falls in the same band.
- The claims hold under today's text and are marked stale: § 481.115 was amended
  in 2009, 2021 and 2023. The block has no dated version of the ladder, so the
  2000 words were not checked against it.
