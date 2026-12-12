# Morales v. State

Court of Criminal Appeals of Texas, 357 S.W.3d 1, No. PD-1155-10, 9 November
2011 (Keller, P.J.; Johnson, J., concurring). Text read: CourtListener opinion
2944215.

It is contested because it decides what juries are told about retreating after
the 2007 amendments, and when the statutory presumption reaches someone who
shot to defend a participant in a gang fight.

## Facts

On 2 December 2007 a fight broke out between two gangs. Enil Lopez fought Juan
Morales; at some point Juan's brother, the appellant, shot and killed Lopez.
Witnesses conflicted: some said Lopez was unarmed, some that he had a metal
pipe and was beating Juan, one that Juan helped pull bats from a car and joined
in beating Lopez, others that Juan lay helpless while Lopez attacked him. The
jury was instructed on defense of a third person, with language asking whether
a person in the defender's (or Juan's) situation would have had a duty to
retreat, and without any instruction on the presumption of reasonableness (none
was requested). The appellant was convicted of murder and sentenced to 25
years. The court of appeals held the retreat language proper and the
presumption unavailable because the fight was a riot in which Juan took part.

## What the court held (results checked)

1. The general duty-to-retreat language was error: "We conclude that the trial
   court erred in submitting the italicized portions of the jury charge".
2. Where §§ 9.32(c)–(d) do not apply, failure to retreat may still be
   considered on reasonableness; where they apply, it may not. The jury is not
   to be instructed on a general duty to retreat.
   The retreat requirement was deleted from the statute in 2007.
3. Self-defense and defense of others can justify participating in a riot, and
   if the appellant reasonably believed Juan was only legitimately defending
   himself he "would be entitled to the presumption, even if appellant's belief
   was actually incorrect". The court of appeals' analysis was incomplete.
4. Reversed and remanded.

## Formalization notes

- Governing date 2 December 2007: the 2007 text, three months old.
- `place := publicPlace`: the opinion does not say where the fight was. This is
  an assumption.
- `provoked := false`, `activity := none` for the appellant: the opinion
  records no finding either way. The appellant's own part in the gang fight
  could bear on both and is not decided.
- `believed.knewCrime := murder`: the defense account that Lopez was beating
  Juan with a pipe. The requested instruction spoke only of "an offense
  described by Subsection (a)(2)(B)"; choosing murder is this formalization's.
  Whether the account was believed, or reasonably believed, was never found.
- `juanRioting` uses `activity := criminal` for the court of appeals' view that
  Juan was a rioter.
- The first claim compares the text of 2007 with the text of 1995 (the
  "would not have retreated" requirement). The trial court's actual charge was a
  rewording of it, "would not have had a duty to retreat", which the block has no
  definition for because no statute text ever asked it; the court's holding that
  the charge was error is not itself modelled.
- Not modelled: comment on the weight of the evidence; the riot statute
  (§ 42.02); the punishment-phase remand on sudden passion.

## Analysis

All four claims are proved. One difference between the statute's words and the
court's statement of the law is worth recording. § 9.33(1) asks whether "the
actor" would be justified under § 9.31 or § 9.32 "to protect himself" against
the threat to the third person. The opinion says the question is whether "the
third person would be justified in defending himself", and then asks what the
appellant reasonably believed about whether Juan's part in the riot was
justified. The block's `s9_33` follows the court; `s9_33Words` keeps the
reading that asks only about the actor, and the first hypothetical in
`Case.lean` shows the two giving different answers. The court did not discuss
the words "the actor", and did not decide whether the actor's own provocation or
crime also counts, so the question stays listed (`whoseJustification`) until a
ruling can be recorded against the opinion's text.

This is a reading of a statute against a reported case, not legal advice.
