# Bledsoe v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 3
- Docket: 55048
- Decided: 14 February 1979 (578 S.W.2d 123)
- CourtListener cluster: 1783839
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§ 15.01)

## Facts (from the opinion)

On 10 July 1976 an officer answering a report of a car being burglarized saw
Bledsoe near the passenger door of a parked Ford. Bledsoe ducked between the
cars. A screwdriver and a clothes hanger lay about three feet away. He was not
seen touching the car, and there were no scratches or pry marks. The jury
convicted him of attempted burglary of a vehicle (one year in county jail).

## What the court decided

No act went beyond mere preparation; the conviction was set aside and reformed
to an acquittal.

> "he was not seen touching the complainant's car and, as previously stated, there were no scratch or pry marks on the car which indicated an attempted entry."

## Formalization notes

- Governing date: the offense, 10 July 1976.
- `step := .byCarWithToolsNothingTouched` describes what was seen. The block's
  pattern was written from this opinion, so the test is a regression check of
  the block against its source, not an independent one.
- Specific intent is assumed (`consciousObjective`), the State's best case; the
  opinion turns on the act alone.
- `intended := .third` (burglary of a vehicle under the 1974 § 30.04). The
  opinion does not state the grade; the claims do not depend on it.
- The dissent relied on testimony that Bledsoe had one foot on the car. The
  majority did not treat that as touching it.
