# Ex parte Vieira

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0690-22
- Decided: 27 September 2023
- CourtListener cluster: 9429499
- Blocks: `TxLaw.Rules.CR.CriminalLimitations`, `TxLaw.Rules.GV.ComputationOfTime`

## Facts (from the opinion)

Vieira was indicted on 9 July 2021 for aggravated assault by threat while
acting as a public servant (first degree), alleged to have been committed on or
about 7 July 2019. Nothing tolled or extended limitations. The primary crime is
misdemeanor assault by threat (Class C), and the parties agreed the period was
two years. The trial court denied habeas relief and the court of appeals
affirmed.

## What the court decided

The indictment was one day late. Under art. 12.04 alone the last day to present
it was 8 July 2021; under § 311.014(c) alone the months end 7 July 2021; the two
cannot be combined to reach 9 July. Judgments reversed.

> "the last day on which an indictment may be filed for an offense committed on July 7th is July 8th two years later"

Results checked:

1. The period for this aggravated assault is that of misdemeanor assault: two years.
2. The indictment of 9 July 2021 was not timely.
3. The last day to present the indictment was 8 July 2021.
4. An indictment presented on 8 July 2021 would have been in time.
5. Under § 311.014(c), two years counted from 7 July 2019 end on 7 July 2021.

## Formalization notes

- Governing date: the offense, 7 July 2019.
- `periodOf` is run both on the charge as named (`aggAssault`) and on the
  primary crime (misdemeanor `assault`, Class C). The timing claims take the
  period from the primary crime, as the court did through art. 12.03(d). Today's
  art. 12.01(4)(I) names aggravated assault (five years), added after this
  offense, so the claim on the charge as named is not a test of the law of 2019.
- No absence or pendency days (the opinion says none).
- The "on or about" date is taken as the date of the offense, as the court did.

## Analysis

**The block is off by one day here (claims 3 and 4).** `Period.days` counts a
year as 365 days, so two years from 7 July 2019 are 730 days and `lastDay` gives
7 July 2021. The period included 29 February 2020. The court counted calendar
years: it quoted § 311.005(12), "'Year' means 12 consecutive months", said two
years here were 731 days, and held 8 July 2021 to be the last day. Art. 12.02
says "within two years from the date of the commission of the offense", which
does not say 730 days. The block records its choice as the open question
`CaseLaw.yearIs365Days` and leaves it unsettled; Vieira answers it for a
two-year period. The formalization is not at fault: the dates and period are
the opinion's. The claims are left failing. For any period that spans a 29
February, `timely` and `lastDay` can reject an instrument that is in time.

The outcome on these facts (9 July too late) is the same either way.

Claim 1 on the charge as named is stale: art. 12.01 was amended after 2019.

The report also marks claims 3 and 4 "stale, fails", because art. 12.01 has been
amended since 2019. That mark is mechanical: those claims take a two-year period
from misdemeanor assault, and the off-by-one comes from `Period.days`, not from
any amendment. Treat them as real failures.

Not legal advice.
