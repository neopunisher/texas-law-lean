# Ex parte Long

- Court: Court of Criminal Appeals of Texas
- Docket: WR-76,324-02
- Decided: 28 June 2023
- CourtListener cluster: 9411197 (the text held is Yeary, J., dissenting)
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Long was tried in 2006 and sentenced to death. He did not raise intellectual
disability at trial; his initial art. 11.071 application raised an *Atkins*
claim. In a second application he raised it again, relying on *Moore v. Texas*
(2017). On 27 June 2018 the Court of Criminal Appeals let him proceed on that
new law.

## What the court held

The court granted relief on the *Atkins* claim in the subsequent application, as
the dissent records:

> "the Court grants yet another applicant relief on a claim that he may not be executed consistent with Atkins v. Virginia"

and it had earlier

> "permitted Applicant to proceed based upon the new law represented by the first opinion of the United States Supreme Court in the Moore case."

Result checked: the re-raised claim may be decided on its merits.

## Formalization notes

- Governing date: the second filing. Not stated; it preceded the order of 27
  June 2018, and 1 June 2018 stands in. The initial application's day is not
  stated; 1 January 2008 stands in.
- `presentedBefore := true`: the dissent speaks of the claim "as it was raised in
  Applicant's initial writ application".
- `legalBasis`: *Moore*, decided 28 March 2017.
- The majority's order is not in the text held; its result and its 2018 reason
  are taken from the dissent.
- Not legal advice.

## Failing claim: the block bars any claim presented before

The block gives `barred`. `newBasis` begins with `!c.presentedBefore`, so a claim
once presented can never come back on new law. Art. 11.071 § 5(a)(1) asks that
"the current claims and issues have not been and could not have been presented
previously ... because the factual or legal basis for the claim was
unavailable". The court reads an *Atkins* claim resting on *Moore* as one that
could not have been presented before, although *Atkins* itself had been. Either
`presentedBefore` should be asked of the claim as founded on the new basis, or
the block should say that a claim re-raised on new law is not "presented
before". The literal words lean the block's way for the "claim" and the court's
way for the "issues"; I count it as a suspected block error, not a settled one.

## Resolution (block review)

Recorded as `#disputed`: the block keeps the literal words and records the other reading as the open question `representedOnNewBasis`.
