# Ex parte Garcia

- Court: Court of Criminal Appeals of Texas (per curiam, not designated for publication)
- Docket: WR-96,457-01
- Decided: 23 April 2025
- CourtListener cluster: 10385946
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Garcia pleaded guilty on 27 February 2024 to a state jail felony (punishable as
third degree) and was placed on deferred adjudication. On 1 October 2024 he was
adjudicated, revoked and given 180 days; with credit the sentence discharged
about 13 November 2024. He did not appeal. On 6 January 2025 he filed an art.
11.07 application (ineffective assistance, double jeopardy, due process, lack
of jurisdiction), alleging he was illegally confined. On 7 January 2025 the
trial court vacated the adjudication, and on 30 January it extended deferred
supervision. The State said there was no final felony conviction.

## What the court held

> "We had 11.07 habeas jurisdiction at the time Applicant filed his application on January 6, 2025"

Only the Court of Criminal Appeals could grant relief from the final felony
judgment, so the trial court's order vacating it was void. Relief was granted
and the sentence discharged.

Results checked:

1. At filing, art. 11.07 was the vehicle and there was a final conviction.
2. The convicting court could not grant relief from that judgment; the Court of
   Criminal Appeals could.
3. The application reaches the merits.

## Formalization notes

- Governing date: the filing, 6 January 2025.
- The judgment is taken as it stood at filing: a felony sentence imposed
  1 October 2024, no appeal, time to appeal long run. The 7 January vacatur came
  afterwards. Whether that vacatur was effective rests on plenary-power rules
  (art. 42A, TRAP) that no block models; claim 2 tests only art. 11.07 § 5's
  exclusivity.
- `inCustody := true`: the opinion says the sentence discharged before filing,
  and also that the applicant alleged he was illegally confined. That allegation
  is what is entered. The court does not discuss § 3(c). Had he been neither
  confined nor under a collateral consequence, the block would give
  `noConfinement`; anyone checking this case should look at the record on that.
- `ground := .jurisdiction`: the ground on which the order was set aside.
- Not legal advice.
