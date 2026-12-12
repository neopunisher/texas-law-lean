# San Patricio County Appraisal District v. Devon Gas Services, L.P. and Gunvor USA LLC

- Court: Supreme Court of Texas
- Docket: Nos. 26-0153 and 26-0157 (Justice Huddle)
- Decided: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/260153_260157.txt`
- Modules: `TxLaw.Precedent.StreamOfExport`,
  `TxLaw.Precedent.InterestedWitnessAffidavit`, `TxLaw.Rules.TX.FederalExemption`

## Facts (from the opinion)

Devon (as Glencore's agent) and Gunvor moved oil by common carrier pipeline to
storage tanks in San Patricio County, to be loaded on ships for foreign buyers.
For tax year 2023 the District assessed Devon on 219,546 barrels in tanks on
1 January 2023, and Gunvor, which had elected 1 September appraisal, on 428,576
barrels in tanks on 1 September 2022. Devon's December 2022 sales confirmations
called for 1,355,000 barrels to be loaded in January, and about 1,371,000 were
shipped to Canada and Denmark. Gunvor contracted on 14 July 2022 to sell
1,180,000 barrels for early September loading; about 1,169,000 left for India on
8 September. Both could have diverted the oil to domestic buyers. Some of each
taxpayer's oil was in the terminals all year.

## What the court decided

Affirmed. The assessed oil was in the stream of export and exempt under the
Import-Export Clause. Goods in transit are governed by the stream of export
doctrine, not *Michelin*.

> "We hold that Devon and Gunvor established that the assessed volumes of oil had begun actual movement to precommitted foreign destinations and therefore were in the stream of export when the District assessed the disputed tax."

Results checked:

1. Neither taxpayer's assessed oil is taxable.
2. Year-round presence does not make it taxable.
3. A power to divert changes nothing after carrier delivery and export.
4. Gunvor's appraisal date is 1 September 2022.
5. ETC Marketing's stored gas, held to time the market, is not in transit.
6. No state line need be crossed.

## Formalization notes

- The District acknowledged that stopping at the terminals is a practical
  necessity of loading, but argued that the stop served the owners' inventory
  management. That it was for transport is the Court's conclusion;
  `stop := .awaitingTransport` records it and is not computed.
- The rule never reads `rightToDivert`: after carrier delivery and export a
  power to divert has no significance, and on other proof it is weighed inside
  the finding `otherProofOfStart`. Claim 3 is therefore true by construction.
- `precommitted` compares the volume committed abroad with the volume taxed.
  Devon's committed volume is the December 2022 confirmations; Gunvor's is the
  July 2022 contract.
- Whether the affidavits were clear and credible is judgment; the affidavit rule
  is stated in `InterestedWitnessAffidavit` but not run here.
- *Carson*, *Richfield* and the clause itself are not on disk; their nodes quote
  this opinion.
- A state line need not be crossed: the test has no such element. *Michelin* governs imports and goods at rest and is not
  formalized.
- The Corpus Christi procedural history and summary-judgment burden are not
  modelled.

## Analysis

The opinion recounts the District's proof that over a three-year period Gunvor
never had fewer than 1,860,000 barrels at the South Texas Gateway Terminal. The
District assessed 428,576 barrels there on 1 September 2022, and the opinion
calls the 1,180,000 barrels contracted far more than "the volume in the storage
tanks" that day, which fits the assessed figure and not the minimum. The opinion
does not say whether the minimum covers that day or what else it counts. The
428,576 barrels taxed are well within the 1,180,000 committed.

The opinion pins *Carson*'s "fill[] orders already received" to 279 U.S. at 293,
which cannot be right for a case beginning at page 95.
