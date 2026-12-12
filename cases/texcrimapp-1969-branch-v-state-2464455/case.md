# Branch v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 18 June 1969 (445 S.W.2d 756)
- CourtListener cluster: 2464455
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Branch took a car from a Houston used car lot on 4 April 1966 and was convicted
of felony theft, enhanced to life. At the punishment stage the charge did not
require the jury to find that the second prior conviction became final before
this offense. He made no objection and requested no charge, and claimed
fundamental error. He had admitted the priors on the stand and there was a
stipulation about their order.

## What the court decided

Affirmed: no fundamental error.

> "We find no fundamental error. Grounds of error #1 and #2 are overruled."

## Formalization notes

- `complaint := none`, `punishmentPhase := true`. The error is in the punishment
  charge, so it is neither a conviction on an unalleged theory nor a charge that
  never applies the law to the facts.
- The court also relied on another paragraph requiring the jury to find the
  priors "as alleged". That is not encoded (`juryFoundItAnyway := false`), so the
  claim does not depend on it.
- Trial date: the third trial on the indictment, date not stated; 1968 stands
  in.
- The checker marks claims *stale* here because of later amendments to arts.
  37.07 and 37.09. None of those
  amendments touches the preservation rule these claims rest on; art. 36.19's
  harm standard is as it was.

Not legal advice.
