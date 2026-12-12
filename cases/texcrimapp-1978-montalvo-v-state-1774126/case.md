# Montalvo v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 1 November 1978
- CourtListener cluster: 1774126
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

Montalvo pleaded guilty to aggravated robbery before a jury. The complaining
witness testified that on 27 December 1975 Montalvo and a companion entered a
convenience store, Montalvo pointed a pistol at him, and he handed over money;
Montalvo was arrested outside with a pistol on him. Montalvo testified that he
robbed the witness while armed, but that the pistol stayed in his pocket, he
never had it out and never used it in any way; he thought he only pointed his
finger at him. He also pointed his finger at the head of Robert Jenkins when
ordering him into the cooler.

## What the court held

Montalvo's own account raised a fact issue on aggravated robbery (whether he
used or exhibited the pistol), so the trial court should have withdrawn the
guilty plea on its own motion. Reversed and remanded.

> "This testimony, in spite of appellant’s entry of a plea of guilty, was sufficient to raise a factual issue as to appellant’s guilt of the offense of aggravated robbery."

Results checked:

1. On Montalvo's account: robbery, but not aggravated robbery.
2. On the witness's account: aggravated robbery.

## Formalization notes

- Governing date: the offense, 27 December 1975.
- Threat: the pointed finger with the demand (his account) or the pointed pistol
  (the witness's). `threatMental := .intentional`: he admitted robbing.
- His account: `possessed := true`, `firearm := true`, and `shown`, `wielded`,
  `spokenOf`, `possessionHelped` all `false`, from "never had that pistol out,
  and you never used it in any way?" "Yes sir."
- A tension to note. The block follows *McCain v. State*, 22 S.W.3d 497 (2000),
  under which simple possession that facilitates the felony is "use". A jury
  could find that carrying the pistol emboldened him (`possessionHelped :=
  true`), and the block then gives first degree. The court in 1978 did not
  consider that; claim 1 depends on taking his denial of any use as covering it.
  The holding (an issue was raised) is consistent with either finding being open
  to a jury.
- Not legal advice.
