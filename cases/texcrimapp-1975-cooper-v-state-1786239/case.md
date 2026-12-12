# Cooper v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 23 September 1975 (527 S.W.2d 563)
- CourtListener cluster: 1786239
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Cooper was convicted on the third count of an indictment of fraudulently
selling a security (Securities Act, art. 581-29C; up to ten years in the
penitentiary). The sale was on 10 July 1968. The indictment was presented on
21 November 1973. It alleged tolling: an indictment for the same offense
returned in Scurry County on or about 9 July 1970 and still pending. The only
proof of that earlier indictment before the jury was hearsay.

## What the court decided

The violation took the three-year felony limitation, more than five years had
run, and the tolling allegation was not proved. Reversed and remanded:

> "We conclude that the evidence was insufficient to sustain the allegations in
> the indictment tolling limitation."

Results checked:

1. The offense falls in the three-year felony period.
2. With no pendency proved, the indictment of 21 November 1973 was out of time.
3. The conviction below (prosecution in time) is rejected.

## Formalization notes

- Governing date: the offense, 10 July 1968. The block reads today's art.
  12.01; the residual three years for "all other felonies" is the period the
  court applied (former art. 12.04).
- `kind := .other` (a Securities Act felony is named in no subdivision);
  `grade := .third` stands for any felony grade, which does not change the
  residual period.
- `pendingDays := 0`: the record held no competent evidence of the 1970
  indictment. That is a finding about proof, which no block models; the claim
  tests only what the period does once no pendency is established. Had the
  indictment been proved pending from 9 July 1970, the block would make the
  prosecution timely (the court did not hold that in terms, so it is not
  claimed).
- Not legal advice.
