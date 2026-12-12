# Ex parte Edwards

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1092-20
- Decided: 4 May 2022
- CourtListener cluster: 6466619
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Indicted in 2017 for aggravated sexual assault alleged committed in 2003. The
indictment pleaded no exception to limitations. The appellant sought pretrial
habeas relief under the ten-year limitation; the State answered that there is
no limitation because DNA test results matched neither the victim nor any
identified person (art. 12.01(1)(C)(i)(b)).

## What the court held

The court of appeals' grant of relief was reversed: the claim is not cognizable
in pretrial habeas, because the general ten-year limitation has a factual
exception the indictment could be amended to allege.

> "The State may amend the indictment to allege an exception to the general
> 10-year statute of limitation."

Results checked:

1. The general limitation is ten years (art. 12.01(2)(E), through art. 12.03(d)).
2. On its face the 2017 indictment is outside it.
3. With the DNA exception there is no limitation, so the defect is reparable.

## Formalization notes

- Governing date: the offense, 2003. The day is not stated; 31 December 2003
  (the latest possible) is used, with presentment on 1 January 2017 (the
  earliest possible), which is the pairing most favourable to timeliness.
- `childVictim := false`: the court treats the offense as against an adult
  (general ten years).
- `dna := true` in the second fact value is the exception the State alleged, not
  a finding: nobody had yet proved the test results.
- Not modelled: cognizability in pretrial habeas, and pleading.
- The claims are stale only because art. 12.01 has been amended since 2003.
  Not legal advice.
