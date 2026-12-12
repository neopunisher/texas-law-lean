# Ex parte Gutierrez

- Court: Court of Criminal Appeals of Texas, No. AP-76,406, delivered 4 May 2011, 337 S.W.3d 883
- CourtListener cluster and opinion id: 2273093
- Block: `TxLaw.Rules.CR.DnaTesting`

## Facts

From the opinion. Gutierrez was convicted of capital murder and sentenced to
death for the robbery and killing of an 85-year-old woman, on a charge that let
the jury convict him as a principal or a party. He admitted in a statement that
he planned the theft and went into the house. The physical evidence was made
available to the defense before trial and no testing was sought; counsel argued
at trial that the police had failed to test it. He later moved to test the
victim's blood, a nephew's shirt, fingernail scrapings, blood from a bathroom
and a sofa, and a single loose hair.

## What the court held (results checked)

1. Testing was available before trial and was forgone as strategy, so the
   "no fault" route of former art. 64.01(b)(1)(B) was not met.
2. The loose hair was never recovered as evidence and is not available.
3. Identity was not an issue.
4. He did not show by a preponderance that he would not have been convicted:
   "Chapter 64 deals only with testing evidence that could establish" that.
5. "The statute does not authorize testing when exculpatory testing results
   might affect only the punishment or sentence that he received." Denial of
   testing affirmed (and of appointed counsel).

## Formalization notes

- Governing date: the motion's filing. The opinion gives no day; it was after
  this court's 2010 decision on counsel. 1 June 2010 is used; any day before
  1 September 2011 picks `v2003`.
- `percentNotConvicted := 0` stands for the court's finding that the showing was
  not made; no figure is in the opinion.
- Two items are formalized, the fingernail scrapings and the hair; the others
  fail for the same reasons.
- `againstIdentity := [.other]`: the statements of all three participants and
  the circumstantial evidence.
- Later federal litigation (*Gutierrez v. Saenz*) challenges the limit in result
  5; the Supreme Court held in 2025 that he has standing. No final decision on
  the merits was found on 2026-12-11, so nothing here treats the limit as struck.

Not legal advice.
