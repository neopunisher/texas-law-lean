# Minor v. McDonald

- Court: Supreme Court of Texas
- Decided: November 1911
- CourtListener cluster: 4208742
- Block: `TxLaw.Rules.CN.LegislativeVoteThresholds` (art. IV § 14)

## Facts (from the opinion)

Senate Bill 11 of the 32nd Legislature, continuing the codification
commission, was presented to the Governor on 11 March 1911. The Legislature
adjourned sine die the same day. On 1 April 1911 the Governor filed the bill
with his objections in the office of the Secretary of State. The commissioners
sought mandamus against the Secretary of State on the ground that the bill had
become law despite the veto. The only question was whether Sundays are
excluded from the twenty days allowed after adjournment.

## What the court held

"Sundays excepted" qualifies only the ten days, not the twenty. The veto came
too late and S.B. 11 is law.

> "the veto was filed with the Secretary of State one day too late"

## Results checked

1. The filing on 1 April was outside the twenty days after adjournment.
2. The bill became law.
3. Rejected: the veto was in time and the bill did not become law.

## Formalization notes

- Governing date: the filing of the veto, 1 April 1911.
- `returnPrevented` is true: the Legislature adjourned sine die on the day of
  presentment, so the bill could not be returned. The adjournment is inside the
  ten days, which the block requires.
- The proclamation the section also calls for is not mentioned and not modelled.
- With Sundays excepted, only 18 days would have run from 11 March to 1 April
  1911 (Sundays 12, 19 and 26 March), so the two readings give different
  results on these facts.
