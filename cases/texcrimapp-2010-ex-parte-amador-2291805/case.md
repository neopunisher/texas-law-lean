# Ex parte Amador

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1072-09 (326 S.W.3d 202)
- Decided: 13 October 2010
- CourtListener cluster: 2291805
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (`lesserIncluded`, art. 37.09)

## Facts (from the opinion)

On 22 September 2006 two women with children saw Amador near a park
playground, his penis out of his trousers, rubbing it. He pleaded guilty to
indecent exposure (§ 21.08). He was later indicted on two counts of indecency
with a child by exposure (§ 21.11(a)(2)(A)) for the same act and sought
pretrial habeas relief on double jeopardy.

## What the court decided

The Eighth Court of Appeals denied relief. The CCA reversed: it reaffirmed
*Briceno* (1979), so the first conviction bars the second prosecution.

> "We reaffirm our holding in Briceno that indecent exposure is a
> lesser-included offense of indecency with a child by exposure."

Results checked:

1. Indecent exposure is a lesser-included offense of indecency with a child by
   exposure.
2. Apart from the "offended or alarmed" element, it is included (the State did
   not dispute this; the difference in mental state goes the right way).

## Formalization notes

- The offenses are encoded from the words of the two sections, as
  `Offense`'s docstring asks (same words for the same fact, different words for
  different ones). "A child is present" is read to include "another is
  present".
- § 21.08 asks that the actor be "reckless about whether another is present who
  will be offended or alarmed"; § 21.11(a)(2)(A) asks "knowing the child is
  present". Knowing is the higher mental state (Penal Code § 6.02).
- Double jeopardy itself (the bar on the second prosecution) is not modelled;
  only the lesser-included question on which it turned.
- The test depends on how the elements are written down, which is the point in
  dispute, so it is a test of the text rather than of facts.

## Analysis

**Recorded as disputed.** Art. 37.09(1) includes an offense "established by
proof of the same or less than all the facts required" for the charged one.
§ 21.08 requires that the person who may be present be one "who will be
offended or alarmed by his act". Section 21.11 requires no such thing, so on
the words the lesser offense needs one fact the greater does not, and
`lesserIncluded` gives `false`. The State argued exactly this and Presiding
Judge Keller's dissent took a similar view. The majority answered that offense
or alarm is already part of "indecency" and that the law presumes a child is
offended or alarmed. That is a reading that supplies an element by implication;
it is binding law (and *Briceno* had held it for thirty years), but the
element comparison in the block cannot derive it from the sections' words. The
block is not thought to be wrong. A user wanting the court's answer must write
the two presence facts as one.
