# Arroyo v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0797-17 (559 S.W.3d 484)
- Decided: 12 September 2018
- CourtListener cluster: 6242989
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

On three occasions when K.E. was nine, a family friend touched her "chest" and
then her genitals under her underwear. A jury convicted him of six counts of
indecency with a child by contact, three for the breast and three for the
genitals.

## What the court decided

The Fourth Court of Appeals held "chest" did not show a touching of the breast
and acquitted on those three counts. The CCA reversed and affirmed the trial
court. A nine-year-old's undeveloped breast area is a breast under the present
statute:

> "Under the current statutory scheme, a \"breast\" does not have to belong to a
> female or be developed."

Results checked:

1. Touching the breast of a nine-year-old is indecency by contact, second
   degree.
2. The same for her genitals.
3. Breast and genital touching are separate offenses (six counts affirmed).
4. The breast need not belong to a female.
5. Under the 1974 definition ("a female 10 years or older") a nine-year-old's
   breast did not count.

## Formalization notes

- The offense date is not given; 1 January 2006 is assumed (she testified at 18
  and the court of appeals decided in 2017). Any date from 1 September 2001
  gives the same answers to claims 1, 2 and 4.
- **What is not tested:** whether the word "chest" in her testimony proved a
  touching of the breast. That is sufficiency of evidence; `touchedBreast` takes
  it as the court found it. Claim 1 tests only that the law reaches the breast
  of a nine-year-old.
- `monthsActorOlder := 240` is assumed (an adult family friend).
- Claim 4 changes the child's sex in the same facts; it follows the court's
  general statement, not a case fact. Claim 5 follows the court's account of
  the 1974 text.

## Analysis

All claims that use dated rules agree with the court. A gap to report, not a
claim: the court quotes the 1979 amendment (H.B. 43, effective 27 August 1979)
as removing both the age and the sex limits from the definition. `sexualContactOn`
answers `none` for the breast of a child under 10, or of a boy, between
27 August 1979 and 1 September 1981, because the 1979 act is not held. The
quoted text would settle that window as `some true`.
