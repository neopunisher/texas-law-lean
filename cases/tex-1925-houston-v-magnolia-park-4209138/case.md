# City of Houston v. City of Magnolia Park

- Court: Commission of Appeals of Texas, Section B (answers adopted by the Supreme Court)
- Decided: 21 October 1925 (115 Tex. 101)
- CourtListener cluster: 4209138
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. XI § 5, `mayAdoptCharter`)

## Facts (certified)

Magnolia Park was a city incorporated under the general law. It had fewer than
5,000 inhabitants at the last United States census but by 1925 had more than
10,000, which was conceded. It had not adopted a home rule charter. On
13 April 1925 Houston's voters approved a charter amendment annexing it, under a
1921 statute that let a city of Houston's size annex cities of not more than
5,000 "according to last United States census".

## What the court decided

The statute is void as to Magnolia Park: a city that in fact has more than 5,000
inhabitants has the art. XI § 5 right to adopt or amend its own charter, and the
Legislature cannot measure its population by an old census.

> "at that time, it had a right to say for itself whether it would keep its charter as it had been"

Results checked:

1. On 13 April 1925 Magnolia Park could adopt its own home rule charter by
   majority vote.

## Formalization notes

- Governing date: the annexation election, 13 April 1925, under § 5 as amended on
  5 November 1912.
- `inhabitants := 10_001` stands for the conceded "more than ten thousand", the
  number in fact, not the census figure. That the number in fact is what counts
  is the holding; the block states it only in the docstring of `mayAdoptCharter`
  (from a later case), so this claim tests the 5,000 threshold and the date, not
  the choice of count.
- Magnolia Park held no charter election. A vote of 1 to 0 stands for "a majority
  vote", to ask whether the city had the power.
- The voiding of the annexation statute is not computed by any block. Not legal
  advice.
