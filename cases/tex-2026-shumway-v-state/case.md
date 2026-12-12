# Shumway v. State

Supreme Court of Texas, No. 25-1128, per curiam, December 4, 2026.
Opinion: `data/raw/scotx/2026-12-04/txt/251128pc.txt`.

## Facts

The State condemned twenty-four acres held by Michael Shumway as trustee, in
Angelina County; the taking was February 28, 2018. Only compensation is
disputed. His experts first used a FEMA map that wrongly put the land in a flood
plain. After FEMA corrected it they offered amended reports, about six weeks
before trial; the State said discovery had closed. The trial court excluded the
new evidence, called the question close and all but dispositive, and certified a
permissive appeal. The court of appeals declined it on October 22, 2025,
saying the standard for admitting expert evidence is well established.

## What was decided

Both requirements of § 51.014(d) are met. Rather than decide the merits, the
Court directed the court of appeals to accept the appeal under § 51.014(h). It
expressed no view on admissibility.

## Formalization notes

* `Rules/CP/AppellateJurisdiction` computes § 51.014(d), (h);
  `TxLaw/Precedent/PermissiveAppeal.lean` adds the courses open (*Sabre Travel*,
  taken from this opinion) and ordinary practice (*K.N.*);
  `TxLaw/CourtRules/PermissiveAppealOrder.lean` has TRCP 168, on which no claim
  is made (the opinion only cites it).
* Judgments taken as inputs: the question is one of law, controls the case, is
  one on which courts differ, and an answer may materially advance the end of the
  litigation. The claim that the statute is met therefore rests on those
  findings; what is computed is what follows from them.
* `courtsDisagree` is filled from Shumway's showing that courts **of other
  states** have reached different results, which the Court accepted without
  deciding whether the conflict is real.
* Which course the Court takes after finding the statute met is judgment entered
  as an input (`reasonToDecideMerits = false`): the Court saw "no sound reason"
  to depart from its ordinary practice. So rejecting Shumway's request to decide
  the merits restates that input.
* Dates not in the opinion (the trial court's order, the application, the suit)
  are placeholders; only "after 2011" and "application after September 1, 2023"
  matter.

## Doubts about the opinion

* It does not separately analyze the "controlling question of law" element of
  § 51.014(d)(1); its "both prongs" are substantial ground and material
  advancement. Under the second it does call the question "the core—almost the
  only—question" of what evidence of value the jury will hear.
* The case offered on the other side of the conflict (*Dicke*) is described as
  holding a post-taking purchase offer inadmissible; as so described it is not a
  ruling on after-discovered physical condition (*Dicke* is not on disk). The
  Court itself says Shumway argues the conflict "whether accurately or not".
