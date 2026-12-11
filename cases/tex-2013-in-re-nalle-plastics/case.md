# In re Nalle Plastics Family Ltd. Partnership

- Court: Supreme Court of Texas (tex)
- Docket: 11-0903; 406 S.W.3d 168
- Decided: 17 May 2013
- CourtListener cluster: 5285405
- Block: `CP.SupersedeasSecurityCap` (§ 52.006(a))

## Facts (from the opinion)

A law firm sued its former client Nalle for unpaid fees. The jury found breach,
$132,661 in damages, and $150,000 as a reasonable fee for the firm's attorneys in
collecting. The judgment awarded "actual damages ... $132,661.00", "attorney's
fees ... $150,000", pre- and post-judgment interest and costs. Nalle deposited
the damages, interest and costs to supersede, but not the fees. The trial court
ordered it to add the fee award; the court of appeals agreed, holding attorney's
fees are both compensatory damages and costs for § 52.006.

## Holding

Security under § 52.006(a) does not include attorney's fees incurred in
prosecuting or defending the claim: they are neither "compensatory damages" nor
"costs awarded in the judgment" (the opinion notes fees can be compensatory when
they are themselves the damages, as in the firm's claim for its unpaid bill,
which is the $132,661). Relief conditionally granted.

## Governing date

§ 52.006 (Acts 2003, ch. 204, § 7.02) applies to judgments after 1 September
2003 and has not been amended since. The judgment's date is not stated; 1 June
2011 is assumed.

## Claims

1. Supreme Court: the (a) amount excludes the $150,000 fees — proved.
2. Trial court and court of appeals (reversed): the amount includes the fees — fails, as it should.

## Formalization notes

- Interest for the estimated duration of the appeal and costs were part of the
  deposit, but their amounts are not stated; entered as zero, so the claims are
  about the fee component only.
- The $150,000 fee award is entered as `other` ("anything else the judgment
  awards ... never enters the amount"). This choice *is* the holding: the block's
  field docstrings leave the classification of fees to the caller. Entered as
  `compensatory`, the block would give the court of appeals' $282,661.
- Not modelled: (b) caps (net worth not in issue).

## Analysis

The reversed result fails as expected. The test is weak on its own terms: the
block does not decide whether fees are compensatory damages; the caller does, by
choosing the field. The fields' docstrings agree with the court ("Anything else
the judgment awards (exemplary damages, for example)").
