# Tates v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0486-23
- Decided: 2 July 2025
- CourtListener cluster: 10623467
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

The sampled text holds only Judge Yeary's concurrence, which recites them and the
Court's holding. During the Covid pandemic appellant appeared remotely, not in
person, at his felony punishment hearing. He was not voluntarily absent and did
nothing to waive his art. 33.03 right to be personally present.

## What the court decided

The Court of Appeals was affirmed: the art. 33.03 right is waiver-only, so he had
not forfeited the complaint for appeal.

> "the Court today is correct to conclude that he has not forfeited it for appellate review."

(Yeary, J., concurring, stating the Court's holding.)

## Formalization notes

- Date: the punishment hearing is not dated; 2021 is taken (pandemic).
- Personal presence is a right given by statute: `Right.otherStatutory`.
- Verify against the majority opinion, which is not in the sample.

## Analysis: the claim fails (a finding about the block)

`lostBySilence .otherStatutory = true`, but art. 33.03 ("the defendant must be
personally present at the trial") is a Marin category-two right: it is lost only
by an affirmative waiver or the voluntary absence the article describes, never
by silence alone. As in *Marin* (art. 1.051(e)), the block's `Right` type has no
waiver-only statutory right and treats all of them as forfeitable. The court is
not off; the block is too coarse.

## Block review (later)

The analysis above describes the block before this review. Fixed. `Right.personalPresence` (art. 33.03) is not forfeited by silence; the case uses it. The majority opinion is still not in the sample.
