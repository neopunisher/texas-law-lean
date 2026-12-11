# Godoy v. Wells Fargo Bank, N.A.

- Court: Supreme Court of Texas
- Docket: 18-0071
- Decided: 10 May 2019 (575 S.W.3d 531)
- CourtListener cluster: 4618869
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.004(a)(3))

## Facts (from the opinion)

Godoy guaranteed a loan to GDG Mortgage. The guaranty waived defenses under
anti-deficiency laws. GDG defaulted; Wells Fargo foreclosed and bought the
property at a foreclosure sale in November 2011. The price did not cover the
debt, and Wells Fargo sued Godoy for the deficiency in June 2015. Property Code
§ 51.003(a) gives two years from the sale for a deficiency suit.

## What was decided

The waiver of § 51.003's two-year period is enforceable because "the four-year
statute of limitations applying to suits to collect debts found in section
16.004(a)(3) ... becomes applicable" as a backstop. "Because Wells Fargo sued
Godoy within that four-year period, limitations did not bar the suit." Court of
appeals affirmed.

## Governing date

The day the deficiency claim accrued, the foreclosure sale (November 2011),
from which the period runs.

## Formalization notes

- Action: `debt`, as the court applied § 16.004(a)(3). The block does not model
  Property Code § 51.003 or contractual waiver of limitations; the case takes
  the court's conclusion that § 51.003 was waived and checks only the backstop.
- Sale day 1 November 2011 (earliest) and filing 30 June 2015 (latest) are the
  bounds least favourable to timeliness; the result holds for any days in those
  months.

## Analysis

Both claims are proved; no amendment to §§ 16.001–16.004 after November 2011 is
listed as unaccounted for.
