# State v. Rosenbaum

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 865-92
- Decided: 5 May 1993 (852 S.W.2d 525)
- CourtListener cluster: 1515334
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01)

## Facts (from the opinion)

Rosenbaum was indicted for perjury and aggravated perjury. The district
attorney and his staff were disqualified, and the judge appointed a special
prosecutor by written order to investigate and prosecute the case. The court
quashed part of the indictment. The special prosecutor signed and filed a
timely notice of appeal; the district attorney did not sign or authorize it.

## What the court decided

The court of appeals held it had no jurisdiction for want of the district
attorney's authorization. The Court of Criminal Appeals reversed: an appointed
replacement is, for that case, the district attorney.

> "We hold that upon the timely filing of the notice of appeal, the Court of
> Appeals had jurisdiction."

Results checked:

1. The special prosecutor's notice was made by the prosecuting attorney, and
   the State could appeal the order quashing part of the indictment.
2. Rejected (court of appeals): without the district attorney's authorization
   the appeal could not be maintained.

## Formalization notes

- Governing date: the order to quash. Neither it nor the notice is dated in the
  opinion; 1 March and 8 March 1991 stand in, the notice being "timely".
- `signer := .specialProsecutor`: appointed by court order to replace a
  disqualified district attorney. The block's docstring rests that value on
  this case, so the claim tests the encoding the block was written around.
- Claim 2 is the reverse of claim 1, put as the court of appeals held it.
