# Ex parte McWilliams

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 15 October 1980; on rehearing 12 May 1982 (634 S.W.2d 815)
- CourtListener cluster: 1622246
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

On 24 July 1975 McWilliams pleaded guilty to aggravated robbery, aggravated
rape and aggravated kidnapping (offenses of 21 March 1975) and got thirty years
in each. By art. 11.07 he raised, among other things: the rape indictment
alleged no culpable mental state; the evidence was insufficient to support the
robbery conviction; a showup after arrest; an involuntary plea; ineffective
assistance; no competency hearing; and carving / double jeopardy.

## What the court decided (the parts tested)

The rape indictment failed to allege an offense and the conviction was void.
The sufficiency contentions could not be made by habeas corpus:

> "This Court has repeatedly held that a habeas corpus proceeding may not be used to collaterally attack the sufficiency of the evidence to support a conviction."

## Formalization notes

- `ground := .sufficiency` is the contention as the applicant made it.
- The rape indictment: `missingElement` (culpable mental state), presented
  before the plea; the offense day, 21 March 1975, stands in. No objection.
- Filing day not stated; 1 January 1980 stands in.
- Not tested, because no block computes them: carving (abandoned on rehearing
  in this case), waiver of the showup complaint by the guilty plea, the burden
  on ineffective assistance, and the former art. 46.02 competency doubt.

## Analysis

Both claims hold.
