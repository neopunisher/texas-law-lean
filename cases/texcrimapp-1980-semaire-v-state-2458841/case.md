# Semaire v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 2
- Docket: 62635
- Decided: 22 October 1980 (612 S.W.2d 528)
- CourtListener cluster: 2458841
- Block: `TxLaw.Rules.PE.SelfDefense`

## Facts (from the opinion, on the appellant's account)

Semaire's estranged wife had said she wanted nothing more to do with him, that
he should bring her jacket, and that her man friend would otherwise deal with
him. He went to her sister's apartment, where she was staying. She refused to
open the door and said she would start shooting through it. He broke the door
open, stumbled in, saw her raise her hands, thought she was going to shoot him,
drew his revolver and fired without aiming. He denied any intent to harm her. He
was convicted of murder; the trial court refused a self-defense charge.

## What the court held

The question is whether he reasonably believed her attempted force unlawful, not
whether it was. His account raised self-defense; provocation was for the jury.
Reversed and remanded.

> "the evidence created only a question for the jury on provocation"

Results checked:

1. His account raises self-defense.
2. Rejected: the trial court's view that it did not.
3. Provocation, if the jury found it, would defeat the justification.

## Formalization notes

- Governing date: the opinion gives no offense date; 1 January 1978 stands in.
  Conduct of that time was under the 1974 §§ 9.31 and 9.32. The block now
  reads that text (`selfDefenseRaisedOn`, `justifiedOn`) and on 1 January 1978
  gives the same answers: his account raises self-defense, and with provocation
  found there is no justification. The claims were not moved to it: claims 1 to
  3 use the current text and the last the 1995 text, which keeps the retreat
  condition the court quoted. The checker marks these stale for that reason.
- `place := .anothersPremisesUninvited`; `activity := .criminal` (he broke in).
- `believedForceNecessary`, `believedDeadlyNecessary` true: his belief that she
  was about to shoot him, unlawfully.
- `provoked := false` on his account (no intent to harm).
- `wouldNotHaveRetreated := true` in the 1995 reading: retreat is for the jury,
  as reasonableness is.
- The court's point that actual lawfulness of the other's force does not matter
  has no field: the block asks only what the actor believed, which agrees.
