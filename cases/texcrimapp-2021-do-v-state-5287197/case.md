# Do v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0556-20
- Decided: 29 September 2021
- CourtListener cluster: 5287197
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Do's vehicle hit another car. He was charged by information with DWI, with the
allegation that a breath specimen showed an alcohol concentration of at least
0.15. The two breath samples showed 0.194 and 0.205. The State read the 0.15
allegation only at the punishment stage (before the judge), who found it and
assessed one year, probated, and a $250 fine. No prior conviction is mentioned
(a first-time DWI).

## What the court decided

The Fourteenth Court of Appeals held the error harmful, reformed the judgment
to a Class B misdemeanor and remanded for new punishment. The Court of Criminal
Appeals reversed: assuming 0.15 is an element of Class A DWI, leaving it from
the jury was harmless, because the allegation was uncontroverted.

> "The parties agree that the 0.15 allegation is an element of the offense of Class A misdemeanor DWI."

> "any error in failing to submit the 0.15 allegation to the jury was harmless beyond a reasonable doubt."

(The second quotation spans a line break in the source.)

Results checked:

1. On these facts the offense is a Class A misdemeanor (§ 49.04(d)).
2. The maximum confinement for it is one year (the sentence assessed).
3. Rejected: the offense on these facts is Class B.

## Formalization notes

- `analysisResult := 194`, the lower of the two results, in thousandths.
- The offense date is not in the opinion; 1 January 2017 stands in (§ 49.04(d)
  has applied since 1 September 2011).
- Harm analysis (whether omitting an element from the jury is harmless) is not
  modelled. The claims test only the grade the breath result gives; the court of
  appeals' Class B rested on the procedural error, not on reading § 49.04
  differently.
- The concurrence (cluster 5287196) and dissent (cluster 5287199) are not the
  court's holding and are not formalized separately.
