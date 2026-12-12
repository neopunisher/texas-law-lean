# In the Matter of T.V.T.

- Court: Supreme Court of Texas (per curiam)
- Docket: 22-0388
- Decided: 8 September 2023
- CourtListener cluster: 9425357
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

T.V.T., then 13, was alleged to have penetrated the mouth of a 12-year-old with
his sexual organ, § 22.021(a)(1)(B)(ii), (2)(B). He pleaded true. The court of
appeals held he could not have committed the offense: a child under 14 cannot
consent, and the complainant's consent could bear on T.V.T.'s intent.

## What the court held

Reversed and remanded. Consent is not a defense, does not bear on the mens rea,
and there is no close-in-age exception when both children are under 14.

> "the victim’s consent is not a defense under this provision"

(The last words cross a line break in the opinion.)

Results checked:

1. Aggravated sexual assault, first degree.
2. The complainant's consent makes no difference.
3. No close-in-age defense under § 22.011(e)(2) for a victim under 14.
4. Rejected (court of appeals): no offense as a matter of law.

## Formalization notes

- The offense date is not stated. T.V.T. turned 18 in February 2022 and was 13
  at the offense, so it fell between February 2017 and February 2018; 1 June
  2017 is used.
- `victimMale := true` (the opinion says "him"), `monthsActorOlder := 12`
  (ages 13 and 12), `consented := true` to test that consent is irrelevant; the
  record had no evidence either way.
- The block does not model the accused's own age, juvenile adjudication
  (Family Code), or capacity to form intent (*R.R.S.*). Mootness is not
  modelled.
- The block's module note says it builds in this holding, so this is a
  regression test.
