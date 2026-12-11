# Weiner v. Wasson

- Court: Supreme Court of Texas
- Docket: 94-0541
- Decided: 21 July 1995 (900 S.W.2d 316)
- CourtListener cluster: 1751631
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code §§ 16.001, 16.003(a))

## Facts (from the opinion)

Dr. Weiner operated on Emmanuel Wasson, then fifteen, in May 1988; the last
visit was in June 1988, and by August 1988 X-rays showed a surgical pin
protruding into the hip joint. Wasson turned eighteen on 16 December 1990. He
sued on 25 August 1992.

## What was decided

Article 4590i § 10.01 (the two-year medical-liability period) is
unconstitutional as applied to minors, so the general provisions govern:
"Section 16.003 establishes a two-year limitations period, but section 16.001
tolls this period until the minor reaches age eighteen. Taken together, these
sections require a minor to file a claim before reaching age twenty". "We
therefore hold that Wasson had two years after attaining age eighteen to bring
suit". Court of appeals affirmed; suit allowed to proceed.

## Governing date

The day the claim accrued (the rule counts from accrual and tests the
disability on that day): May 1988 (day not stated; 1 May used).

## Formalization notes

- Action: `personalInjury` (the court applied § 16.003 to the malpractice
  claim). The constitutional holding on § 10.01 is outside the block.
- Accrual day: "May 1988" (surgery); any day in May–August 1988 gives the same
  result, because the disability (minority) runs until 16 December 1990.
- Disability: `.minor ⟨1990, 12, 16⟩` (the 18th birthday as stated).
- The third claim takes the court's phrase "before reaching age twenty" as a
  last day of 15 December 1992.

## Analysis

All claims are stale only because § 16.003 was amended in 2005 (S.B. 15,
adding the § 16.0031 cross-reference); that does not touch personal-injury
periods. The 1995 text should give the same answers.

The "before reaching age twenty" claim fails (stale): the block gives
16 December 1992, the 20th birthday itself. That is the block's documented
choice in `runsFrom`: "This takes the whole period to run from the day the
disability ends ... Counting from the last day of disability instead would end
the period one day sooner." The court's own holding, "two years after attaining
age eighteen", matches the block; the "before reaching age twenty" phrasing is
looser and was not needed for the result (the suit was filed almost four months
early). A one-day difference, not a disagreement on the outcome.
