# Texas Department of Aging & Disability Services v. Cannon

- Court: Supreme Court of Texas
- Decided: 9 January 2015 (453 S.W.3d 411)
- CourtListener cluster: 5445153
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.106)

## Facts (from the opinion)

Patrick Dyess, a resident of a state supported living center, died on
12 September 2003 after three employees physically restrained him. His mother
sued the Department and the employees on state common-law tort theories. The
Department moved to dismiss the employees under § 101.106(e). Before the ruling
she amended to add claims under 42 U.S.C. § 1983 against them, and later agreed
to dismiss the tort claims.

## What the court decided

Subsection (e) requires dismissal of the employees only as to claims brought
under the Tort Claims Act; the § 1983 claims are not, so denying the motion was
correct.

> "Subsection 101.106(e) of the Tort Claims Act does not contemplate dismissal
> of claims asserted independently of that Act."

Results checked:

1. The employees are dismissed from the tort claims (not disputed on appeal).
2. They are not dismissed from the § 1983 claims (the Department's reading
   rejected).

## Formalization notes

- Governing date: the filing of suit, after the death on 12 September 2003; the
  day is not stated and 1 March 2004 is a stand-in.
- One `ElectionFacts` per claim, as the court analyzes it claim by claim:
  `theory := .commonLawTort` and `.federalClaim`; `sued := .bothAtOnce`;
  `unitMovedToDismiss := true`.
- The effect of the amended petition filed while the motion was pending
  (procedure) is not modelled: the federal claim is taken as before the court,
  which is what the court held on that point.
- The Department's immunity plea and the employees' own motion are not
  addressed.
