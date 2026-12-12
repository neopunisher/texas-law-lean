# Clark v. State

- Court: Court of Criminal Appeals of Texas
- Reporter: 558 S.W.2d 887
- Decided: 14 December 1977
- CourtListener cluster: 1563491
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

The offense was on 20 December 1975. The complainant was five or six years old.
She testified that Clark, who was living with her mother, touched her "front
butt" with his fingers and mouth, among other acts. The indictment stated that
he "did then and there unlawfully with intent to arouse the sexual desire of the
Defendant have sexual contact by touching the genitals of L_ M_ M_, a child
under the age of seventeen years and not his spouse." It alleged no other
culpable mental state. Convicted of indecency with a child, eight years.

## What the court held

1. The evidence was sufficient: "genitals" includes more than the vagina, and a
   child's own words for the place will do.
2. The indictment was not fundamentally defective for failing to allege that
   the conduct was intentional or knowing (§ 6.02):

> "The indictment does allege the culpable mental state with which he had sexual contact."

Results checked: the second holding.

## Formalization notes

- Governing date: the offense, 20 December 1975.
- The claim states the indictment's allegations: intent to arouse, and
  `intentionallyOrKnowingly := false` because no such state was alleged. It
  asks whether the block requires one for § 21.11.
- `victimAge`: claimed for both 5 and 6.
- `monthsActorOlder := 240`: an adult; no age defense was raised.
- **The first holding is not tested.** `touchedAnusOrGenitals` is documented as
  counting a girl's external genital area, citing this very case, so setting it
  from the "front butt" testimony puts the court's answer in the fact field.
