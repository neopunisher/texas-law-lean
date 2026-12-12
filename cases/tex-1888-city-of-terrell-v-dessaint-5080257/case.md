# City of Terrell v. Dessaint

- Court: Supreme Court of Texas
- Decided: 16 November 1888
- CourtListener cluster: 5080257
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. XI § 5, `obligationValid`)

## Facts (from the opinion)

On 13 May 1885 the city of Terrell, taking back its waterworks, bought materials
for extending them for $2,000. It gave warrants for about $500 and two notes.
The note sued on promised $1,000 two years after date with 7 per cent interest,
"payable out of the tax of of one per cent, collected annually for general
purposes." The city had exhausted its power to create debts chargeable on
special taxes, and its current expenses exceeded its general revenue. The trial
court found the note was given for current expenses and held it validly made.

## What the court decided

Art. XI §§ 5 and 7 apply to every city, whatever its size. A debt for current
expenses escapes the requirement of interest and sinking-fund provision only if
it runs with the current revenues; one maturing later does not. The judgment was
reversed and rendered for the city.

> "We are clearly of opinion that the city of Terrell exceeded its powers in
> creating the debt in controversy"

Results checked:

1. The note is not a valid obligation of the city.
2. The trial court's contrary result is rejected.

## Formalization notes

- Governing date: execution of the note, 13 May 1885. `obligationValid` is dated
  only for subsection (b) (2011), which does not apply.
- `payableFromCurrentRevenue := false`: the note fell due two years after date,
  so it was not to be paid out of the revenues of the year in which it was made,
  and the city's current expenses already exceeded its general revenue. The note
  does name the annual general tax as its source; that is not the same thing.
- `interestProvided := false`, `yearlySinkingFund := 0`: the opinion mentions no
  provision beyond the general one per cent tax, and the holder defended the
  note on the ground that none was required.
- The block takes no city population, which agrees with the holding that the
  requirement reaches all cities. Art. XI § 7, which the court also relied on,
  is not cited by the block.
- The `excepted` rows in report.md (homestead debts) appear only because
  `#rules` is given a day; they have nothing to do with this case.
