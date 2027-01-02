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
- `legalBasis` and `renewedBasis`: *Moore*, decided 28 March 2017.
- The majority's order is not in the text held; its result and its 2018 reason
  are taken from the dissent.
- Not legal advice.

## Resolution

Proved. The block first barred any claim presented before, and this case was
recorded as disputed. It now follows *Ex parte Kussmaul* and *Ex parte Hood*: a
claim presented before passes art. 11.071 § 5(a)(1) on a basis that has since
become available (`revivedBasis`, and `CaseLaw.representedOnNewBasis_ruling`).
