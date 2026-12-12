# Delarosa v. State

- Court: Court of Criminal Appeals of Texas, Nos. PD-0197-22, PD-0198-22, PD-0199-22; Keel, J., for the Court; Keller, P.J. (joined by Hervey, J.), Yeary and Slaughter, JJ., dissenting
- Decided: 4 October 2023
- CourtListener cluster: 9431481
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts

From the opinion. Appellant worked for the complainant's school district. The
complainant (pseudonym LAM) testified to sexual intercourse when she was
between fourteen and seventeen; he denied it. The body of each of three counts
alleged contact with her sexual organ without her consent (§ 22.011(a)(1)); the
heading and the jury charge's application paragraphs spoke of sexual assault of
a child (§ 22.011(a)(2)). No one asked her whether she had consented, and the
jury was never asked to find lack of consent. It convicted.

## What the court held

The court of appeals held the evidence sufficient: minority was a "defect"
under § 22.011(b)(4), so proof of her age and his knowledge of it proved lack
of consent. The Court of Criminal Appeals reversed and ordered acquittals. The
State was bound to prove what it alleged, and age did not prove it:

> "The evidence is legally insufficient to support Appellant’s convictions for sexual assault because LAM’s lack of consent was not proven"

Results checked, for ages 14, 15 and 16:

1. No sexual assault under § 22.011(a)(1) on this evidence.
2. The same conduct would be within § 22.011(a)(2), which was not alleged.

## Formalization notes

- Dates: the opinion does not give the offense dates. 1 January 2017 stands in;
  with no force, coercion or incapacity in evidence, the result does not turn on
  the day within the period the appeal could concern.
- `victimOrganContact := true` takes the jury's finding that contact occurred.
- `mentallyIncapable := false`, `actorKnewMentallyIncapable := false`: no
  evidence of any mental disease or defect, or that she could not appraise or
  resist the act, was offered apart from her age. This encodes part of the
  court's (b)(4) holding (youth is not itself a "mental disease or defect") in
  the input. What the claims test is the rest: that nothing in the list of
  § 22.011(b), as the block reads it, turns age alone into lack of consent, and
  that (a)(2) needs none.
- `consented := false` (not shown either way). With no unconsciousness or
  unawareness in evidence it changes nothing.
- `monthsActorOlder := 240` is a stand-in: his age is not given, but he had a
  daughter about LAM's age, so he was more than three years older. It matters
  only to the § 22.011(e)(2) defense to (a)(2).
- The court left open whether the list in § 22.011(b) is exclusive; the block
  assumes it is (`CaseLaw.consentListExclusive`).
- Not modelled: that a conviction is limited to the method the indictment
  alleges, variance, the jury charge and legal sufficiency review.

Not legal advice.
