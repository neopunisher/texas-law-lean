# Ex parte Davis

- Court: Court of Criminal Appeals of Texas
- Docket: WR-82,581-02 & -03 · Decided: 1 February 2023
- CourtListener cluster: 9373116 (the dissenting opinion of Slaughter, J.; the Court's
  disposition is described in it)
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

On 7 May 2012 Applicant pleaded guilty to two third-degree felonies (evading arrest with
a vehicle, § 38.04(b)(2)(A); unlawful possession of a firearm by a felon, § 46.04(e)) and
true to habitual allegations: (1) a 2004 conviction for tampering with a governmental
record, a state jail felony "enhanced to a third-degree felony" by two prior state jail
felonies under former § 12.42(a)(1); (2) a 2000 conviction for possession of 4–200 grams,
a second-degree felony. He received 30 years in each cause.

## What the court said

The Court, adopting the habeas court's recommendation (the State agreeing, under
Samaripas), granted relief: "an enhanced state-jail felony cannot be used to support
habitual-offender status under Section 12.42(d)". The dissent would hold the enhanced
tampering conviction was no longer "punishable under Section 12.35(a)" and deny relief.

Claims: habitual range improper (Court); habitual range (trial court and dissent —
should fail).

## Formalization notes

- Offense date not in the opinion; the relief rests on the 2011 amendment barring § 12.35(a)
  state jail felonies from (d), so 1 September 2011 (its effective date) is chosen.
- Tampering prior: `kind := .stateJail`, matching the Court; the block's docstring for
  `other` names only first–third degree, § 12.35(c), and out-of-code felonies, so a
  § 12.425(a)/former § 12.42(a)(1) enhancement leaves it a state jail felony. The dissent's
  reading would make it `other`.
- Prior offense and finality days are not in the dissent; assumed in sequence (they do
  not matter once the tampering prior is excluded).
- The block gives § 12.42(a), second-degree range; the Court did not state the range.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). The Court's result holds and the trial court's/dissent's fails, because the block, like the Court, reads a state jail felony enhanced under former § 12.42(a)(1) (now § 12.425(a)) as still "punishable under Section 12.35(a)" (see the docstring of `PriorKind.other`). The dissent's reading would flip the tampering prior to `other`; the block has no open question (`CaseLaw`) on this, leaving it to the fact `kind`. The bar in (d) dates from Acts 2011, H.B. 3384.
