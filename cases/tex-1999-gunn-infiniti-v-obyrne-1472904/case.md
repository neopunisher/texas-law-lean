# Gunn Infiniti, Inc. v. O'Byrne

- Court: Supreme Court of Texas
- Docket: 98-0333
- Decided: 24 June 1999; rehearing overruled 26 August 1999 (996 S.W.2d 854)
- CourtListener cluster: 1472904
- Block: `TxLaw.Rules.BC.DtpaDamagesAndNotice`

## Facts (from the opinion)

O'Byrne bought a 1993 Infiniti G-20 from Gunn Infiniti after being told,
falsely, that it had never been damaged. A jury found a knowing DTPA violation
and fraud, and awarded $10,500 benefit-of-the-bargain damages, $11,000 mental
anguish damages and $50,000 exemplary or additional DTPA damages. The trial
court rendered judgment under the DTPA for $73,500 in actual and additional
damages (adding $2,000 as the DTPA then required). The court of appeals
affirmed.

## What the court decided

No evidence supported mental anguish damages; the DTPA in force before the 1995
amendments limited recovery to three times actual damages, so the $50,000 in
additional damages exceeded the limit and the DTPA award was reformed to
$31,500. Gunn was not entitled to a mitigation question.

> "we reform the award of DTPA damages to $31,500, which is three times
> O'Byrne's benefit-of-the-bargain damages of $10,500."

Results checked:

1. The largest DTPA award on the surviving findings is $31,500.
2. The jury's $50,000 in additional damages exceeds the statutory limit.
3. Rejected (trial court, court of appeals): DTPA damages of $73,500.

## Formalization notes

- Governing date: the sale. The opinion gives only the model year; 1 June 1993
  is assumed. The court applies the Act as it was before the 1995 amendments
  (Act of May 29, 1989, ch. 380). The block reads today's § 17.50, so the
  claims are against current text.
- `economic := 10_500_00`, the benefit-of-the-bargain finding.
  `mentalAnguish := 0`: the finding was set aside for want of evidence, a
  sufficiency ruling no block computes, so it is removed from the findings the
  cap is computed on. The test is of the cap, not of the sufficiency ruling.
- `state := .knowing`, the jury's finding.
- The former mandatory $2,000 (twice the first $1,000) is not in today's text.
  The court does not add it on top of the three-times total.
- Not modelled: mitigation, fraud, attorney's fees, election of remedies.

Not legal advice.
