# Robinson v. State

- Court: Court of Criminal Appeals of Texas (en banc, per curiam)
- Docket: 66967
- Decided: 16 September 1987 (739 S.W.2d 795)
- CourtListener cluster: 2467130
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 26.13(c))

## Facts (from the opinion)

Robinson's sentence for aggravated kidnapping (40 years) was enhanced with a
prior burglary: offense 11 December 1973, plea of guilty, judgment 20 August
1974, six years. He moved to quash the allegation on the ground that the prior
was void, in part because he was told the range was 2 to 10 years when it was 2
to 12. The misstatement was undisputed. He did not allege or prove a plea
bargain he would have refused had he been told correctly.

## What the court held

Affirmed. The admonishment substantially complied with art. 26.13, and he had
not shown he was misled or harmed, so the prior was not void.

> "the actual sentence assessed in this cause was six years, well within both the actual and stated maximum for the offense."

Results checked:

1. Six years lies within both the true and the stated range.
2. The admonishment substantially complies.
3. Robinson's claim that it did not is rejected.

## Formalization notes

- Governing date: the plea, taken with the judgment of 20 August 1974.
- `sentence := 6`, true range 2–12, stated range 2–10. `didNotKnow` and
  `pleadedBecauseOfError` are false: nothing was shown.
- The claims use `withinBoth` and `substantial`, the test the court applied.
  They do **not** use `review`. This was a collateral attack on a prior
  conviction, which the block says it does not model, and `review` states the
  direct-appeal rule: for a plea before 19 June 1975 it reverses on any
  failure to admonish, so on these facts it would answer `reversible`. The
  court applied the substantial compliance standard of § 26.13(c), added in
  1975, to a 1974 plea without remarking on the date. Whether the block's
  pre-1975 doctrine is right for a range that was misstated, not omitted, is
  worth checking against earlier opinions.
- Not modelled: the sufficiency of the pen packet and the variant cause number
  on the waiver papers; the voluntary release instruction (§ 20.04(b)); the
  speedy trial statute; extraneous records at punishment.

Not legal advice.
