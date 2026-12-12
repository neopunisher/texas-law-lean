# Bowman v. Puckett

- Court: Supreme Court of Texas (opinion of the Commission of Appeals, adopted)
- Decided: 27 June 1945; rehearing overruled 21 July 1945
- CourtListener cluster: 4167314
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. V § 6)

## Facts (from the opinion)

Bowman died while riding without pay in Puckett's car, which Puckett drove at 75
to 90 miles an hour into Weslaco with brakes he knew would grab. Under the guest
statute the widow and daughter had to show heedless and reckless disregard
(gross negligence). The trial court found it and gave judgment for them. Puckett
assigned cross points in the Court of Civil Appeals: no evidence, and against the
great weight and preponderance of the evidence. That court sustained the
no-evidence point and rendered judgment that the plaintiffs take nothing.

## What the court held

There was some evidence of gross negligence, so the take-nothing judgment was
wrong. The court did not reinstate the trial court's judgment: "the finding by
the Court of Civil Appeals of no evidence must be held, in the absence of
contrary language, to include a finding of insufficient evidence". It remanded
for a new trial.

Results checked:

1. The Supreme Court may review whether there is any evidence (it did, and
   disagreed with the Court of Civil Appeals).
2. It may not review whether the evidence is factually insufficient (it left
   that finding standing and remanded).

## Formalization notes

- Governing date: the decision, 27 June 1945. Art. V § 6 then already said the
  courts of civil appeals' decisions are conclusive on questions of fact.
- The opinion does not cite § 6; it applies the rule through the disposition and
  the cases it cites (*Tweed v. Western Union* and others). This is a narrow
  test of `higherCourtMayReview`.
- The classification of each point (no evidence: legal sufficiency; great
  weight: factual sufficiency) is how the opinion itself names them.
- Not modelled: the guest statute, whether these facts are some evidence of
  gross negligence (`TxLaw.Precedent.NoEvidenceReview` takes that judgment as an
  input, so it would test nothing), cross points without an appeal, and the
  choice between remanding and rendering.
- Not legal advice.
