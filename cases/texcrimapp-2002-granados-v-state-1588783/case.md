# Granados v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 73,525
- Decided: 8 May 2002 (85 S.W.3d 217)
- CourtListener cluster: 1588783
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder, 13 September 1998. The State's challenges for cause were
granted against:

- Blanchette, who opposed the death penalty, said she would always find
  mitigating circumstances so as to give life and could not be fair to the
  State, and admitted a bias against Mexican American (which she took to include
  Hispanic) men that would affect her; appellant is Hispanic. She once said she
  would follow the law.
- Crawford, who went back and forth between following the court's instructions
  and refusing to vote or distorting the evidence to give life.
- Budewig, who ended "I cannot vote for the death penalty" after saying he could
  answer the questions according to the evidence.

## What the court decided

Affirmed. Blanchette was properly excused on either theory; Crawford and
Budewig were vacillating jurors, so the court deferred to the trial judge.

> "Where the veniremember either vacillates or equivocates on his ability to follow the law, we defer to the trial court’s judgment on the challenge for cause."

Results checked:

1. Blanchette was challengeable by the State for her opposition to death.
2. And, separately, for her bias against men of the defendant's group.
3. Granting the challenge to Crawford was not an abuse of discretion.
4. Granting the challenge to Budewig was not an abuse of discretion.

## Formalization notes

- Governing date: the offense, 13 September 1998; voir dire followed.
- Blanchette: two values, `stances := [.neverDeath]` and
  `biasTowardDefendant := true`, so each theory is tested alone.
- Crawford, Budewig: `stances := [.neverDeath]`, `vacillates := true`. The
  answers rest on the block's deference rule, which cites this case, so
  agreement is not an independent test.
- Footnote 37 of the opinion says the State may assert grounds not listed in
  art. 35.16 where the facts show the venireperson incapable or unfit, citing
  *Mason v. State*, 905 S.W.2d 570, 577 (Tex. Crim. App. 1995). The block holds
  the list complete after *Butler* (6 May 1992), so `otherUnfitnessIsCause`
  answers false for this date. The court did not apply the footnote to anyone,
  so it is not claimed; it is reported as a suspected block error.
- The hearsay, crime-scene and juror-misconduct points are not about a section
  this block computes.
