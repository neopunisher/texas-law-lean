# Ex parte Woods

- Court: Court of Criminal Appeals of Texas
- Docket: WR-93,208-01
- Decided: 28 September 2022
- CourtListener cluster: 8245968
- Blocks: `TxLaw.Rules.PE.UnlawfulCarryingWeapons`,
  `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Woods was charged in two indictments with unlawful possession of a firearm by a
felon under § 46.04(a)(1). Each alleged a different firearm, the same date and
the same underlying felony; the firearms were found in one incident. Each
indictment had two enhancement paragraphs, the second alleging sequence, for a
range of 25 to 99 years or life. The State abandoned one paragraph in each,
bringing the range to 2 to 20 years. He pleaded guilty and got 18 years on each.

## What the court decided

The unit of prosecution is one: a felon who possesses two firearms at the same
time commits one offense. The court granted relief and vacated the second
conviction.

> "For the offense of unlawful possession of a firearm by a felon, if a person
> possesses two firearms, has he committed one offense or two? We answer that
> question “one” and grant relief."

Results checked:

1. One third degree offense for the two firearms.
2. Rejected: two offenses.
3. With both enhancements, 25 to 99 or life (recited by the court).
4. With one, 2 to 20 (recited).

## Formalization notes

- Governing date: the possession, not stated; 1 January 2014 stands in.
- Release date: not stated. (a)(1) was charged, so a date within five years
  stands in.
- The kinds of firearm are not stated. The block has a `handgun` flag and an
  `otherFirearm` flag, so one is set in each. Two firearms of the same kind
  cannot be written at all. The first claim therefore tests only that the block
  does not count one offense per flag. It does not reach the double jeopardy
  unit-of-prosecution analysis, which no block models.
- The enhancement priors' dates are not stated; only their sequence matters.
- Claims 3 and 4 are the court's description of the ranges, not its holding.
