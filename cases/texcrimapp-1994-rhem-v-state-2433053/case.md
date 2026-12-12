# Rhem v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 6 April 1994
- CourtListener cluster: 2433053
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 44.02 with art. 26.13(a)(3))

## Facts (from the opinion)

Appellant was indicted for possession of cocaine with intent to deliver
(28 December 1990). He pleaded nolo contendere under a plea bargain and was
found guilty on 24 July 1991: 25 years and a $50,000 fine. His notice of appeal
complained that the evidence was insufficient; it did not state that the trial
court had granted permission to appeal or that the matter had been raised by
written motion and ruled on before trial.

## What the court decided

Affirmed. Tex. R. App. P. 40(b)(1) does not conflict with the repealed proviso
of art. 44.02, and its prerequisites apply to a sufficiency complaint in a
plea-bargained appeal.

> "the prerequisites of Rule 40(b)(1) apply to appeals of sufficiency of the
> evidence."

Results checked:

1. Permission was needed.
2. Without it the appeal of sufficiency cannot be prosecuted.
3. Appellant's contrary position is rejected.

## Formalization notes

- The court applied appellate Rule 40(b)(1). The block states the same
  condition from art. 44.02 (the proviso the Rule replaced) and
  art. 26.13(a)(3); it does not model the appellate rules as such, or a
  jurisdictional complaint.
- `withinRecommendation := true`: the opinion says the plea was "pursuant to a
  plea bargain agreement" and does not suggest the sentence exceeded it.
- `permissionGiven` and `pretrialWrittenMotion` are false because the notice
  showed neither.

Not legal advice.
