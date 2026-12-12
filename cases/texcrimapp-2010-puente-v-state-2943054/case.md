# Puente v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0364-10
- Decided: 22 September 2010
- CourtListener cluster: 2943054
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Puente was indicted for aggravated sexual assault of a child for penetrating
the anus of J.C., "a child younger than six years of age", with a finger. That
charge carried a 25-year minimum. He agreed to plead guilty to the unenhanced
first-degree felony (child younger than 14) for 21 years. To do that the State
moved to strike words, but only the written judicial confession was altered
(the words "a child younger than six years of age" were struck there). The
court of appeals held the indictment had been amended, so that only
second-degree sexual assault (maximum 20 years) was charged and 21 years was
illegal.

## What the court held

Altering a judicial confession does not amend the indictment. The unamended
indictment supported a conviction for the unenhanced first-degree felony, so
the sentence was authorized. Court of appeals reversed.

> "If the indictment was never amended in this case, then there is nothing
> illegal about the appellant’s twenty-one-year sentence."

In footnotes the court also said what the altered wording would have charged:
with neither a child nor lack of consent alleged, no offense; with a child not
shown to be under 14, only second-degree sexual assault.

Results checked:

1. The offense as indicted (under six) has a 25-year minimum, so 21 years was
   not available for it.
2. The unenhanced offense (under 14) is first degree with a 5-year minimum, so
   21 years is within range.
3. A child not under 14: sexual assault, second degree, not aggravated.
4. The words as altered (no child, no lack of consent): no offense.

## Formalization notes

- The point actually decided on the State's petition (what amends an
  indictment, Code Crim. Proc. arts. 28.10, 28.11) is not modelled by any
  block. The claims test the statutory premises the court used.
- The offense date is not stated. The indictment relied on the under-six
  minimum (added 1 September 2007) and the plea was in October 2008, so
  1 January 2008 is used; any day between gives the same results.
- Ages are representatives of the allegations: 5 for "younger than six", 13
  for "younger than fourteen" (any 6 to 13 gives the same), 16 for a child not
  shown to be under 14, and the default adult (30) where no child is alleged.
- Puente's age is not stated; `monthsActorOlder := 240` (an adult prosecuted in
  district court). It matters only for the 16-year-old: with the field left at
  0 the close-in-age defense of § 22.011(e)(2) would apply, a defense the
  court's footnote does not consider (the first run of claim 3 failed for that
  reason).
- "Within range" is checked as minimum 5 and at most 21; the maximum for a
  first-degree felony (life) comes from § 12.32.
