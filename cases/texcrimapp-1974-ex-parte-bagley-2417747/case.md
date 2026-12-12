# Ex parte Bagley

- Court: Court of Criminal Appeals of Texas
- Decided: 15 May 1974 (509 S.W.2d 332)
- CourtListener cluster: 2417747
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`,
  `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Bagley was convicted of murder with malice on 14 June 1967 (35 years), appealed,
and was affirmed. This is his second art. 11.07 application. He claims for the
first time that his confession was taken without a warning of the right to have
counsel present (*Miranda*). At trial the only objection to the confession was a
general one; neither the appeal nor the first application raised the point.

He was in custody (arrested 16 January 1967). On 17 January he signed a first
written statement whose printed warnings included the right to have his attorney
present during the interrogation and an appointed lawyer. Before the second
statement, taken late that day and used at trial, the assistant district
attorney told him again that he need not make a statement, that it would be used
against him, that he had a right to an attorney and the presence of one, and to
an appointed one.

## What the court held

Writ denied. Failing to object at trial and to pursue the point on appeal waived
it, Miranda having been law for a year at trial. The court also looked at the
claim and held the warnings met *Miranda*.

> "constitutes a waiver of the position he now asserts"

Results checked:

1. The claim, one the trial record could have carried on appeal, is not
   cognizable (denied, not dismissed: there was no subsequent-writ bar).
2. A complaint about the admission of evidence is lost by failing to object.
3. No *Miranda* bar on the warnings given.

## Formalization notes

- Filing day of this application not given; 1 January 1974 stands in, and
  1 January 1970 for the first application. Both are before 1 September 1995,
  when § 4 began, so the dates and the first application's result (assumed
  decided on the merits) change nothing.
- `couldHaveAppealed := true`: he appealed, and the confession and the testimony
  about warnings were in the trial record. `newEvidence := false`: the habeas
  hearing put the same trial record before the court. The block has no field for
  the missing trial objection; claim 2 takes that from art. 1.14 (*Marin*'s
  classification, `lostBySilence`).
- The statement: the second written statement. The warnings are those the
  opinion recounts (`lawyerPresent` from both the printed and the oral warning,
  which the court found against the trial court's finding). The oral warning
  and the printed one are combined. `answeredAfterWarnings`: he went on and
  signed. Only the *Miranda* rule is applied; former art. 38.22's other
  requirements were not before the court.
- The second claim is marked stale in the report only because the pleas block
  reads today's text and art. 26.13, one of its main sections, has been amended
  often. The waiver rule it applies is case law (*Marin*, 1993) under art. 1.14.
