# S.V. v. R.V.

- Court: Supreme Court of Texas
- Docket: 94-0856; 933 S.W.2d 1
- Decided: 14 March 1996 (rehearing overruled 15 November 1996)
- CourtListener cluster: 1517134 (the same decision is also cluster 5264341)
- Block: `TxLaw.Rules.CP.CivilLimitations`

## Facts (from the opinion)

R. was born on 15 October 1970. She alleged that her father was negligent in
sexually abusing her until she was seventeen ("during the years 1973 through
1988, inclusively"); she complained of nothing after her eighteenth birthday,
15 October 1988. She intervened in her parents' divorce with the claim on
19 February 1991. She said she had repressed all memory of the abuse until
about a month after she turned twenty.

## What the court held

Reversed the court of appeals and affirmed the district court's directed
verdict on limitations: two years, not running during minority, expired on
15 October 1990, and the discovery rule did not save the claim.

> "R.'s claims were thus barred by limitations after October 15, 1990"

Results checked:

1. The last day to sue was 15 October 1990.
2. Suit filed on 19 February 1991 was out of time.

## Formalization notes

- Governing date: the day suit was filed, 19 February 1991.
- `action := .personalInjury` (pleaded as negligence). `disabilities` is
  minority ending on the eighteenth birthday, 15 October 1988.
- `start` is the accrual day under the legal injury rule. The dates of the acts
  are not given; 14 October 1988, the last day of minority, is used. Any earlier
  day gives the same last day (§ 16.001(b)).
- `conductInA` and `conductInB` are left `false`. R.'s allegation is sexual
  abuse of a child, which today's § 16.0045 names (30 years), but that section
  did not exist when the case was filed; the court noted the 1995 five-year
  statute "was not enacted until long after the present case was filed and
  tried and therefore does not govern." The block has no dated version of
  § 16.0045, so the choice is made in the facts. It is a choice about which law
  applies, not a finding of fact, and this case does not test it. With the
  conduct flags set to today's text the block would give 30 years.
- The discovery rule (the heart of the opinion) is not modelled by the block;
  accrual is an input. What is tested is the period and the minority tolling.
