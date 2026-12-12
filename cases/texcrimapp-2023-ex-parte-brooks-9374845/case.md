# Ex parte Brooks

- Court: Court of Criminal Appeals of Texas
- Docket: WR-93,887-01 · Decided: 8 February 2023 (not designated for publication)
- CourtListener cluster: 9374845. The order of 27 July 2022 remanding the same
  application for findings (cluster 7852620) is triaged as the same dispute.
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Brooks pleaded guilty to engaging in organized criminal activity with aggravated
robbery, a first degree felony, as the most serious underlying offense, for 25
years. Under § 71.02(b) the range is 15 to 99 years or life. The indictment
alleged a single prior felony conviction for enhancement. He was admonished on
the habitual range of § 12.42(d), and the judgment recites two enhancement
paragraphs found true.

## What the court held

> "there is no specific statute authorizing further punishment enhancement for
> a first degree felony with a 15-year minimum sentence."

The parties all wrongly believed the range was 25 to 99 years or life, so the
plea was involuntary. Relief granted; judgment set aside.

Results checked:

1. The range with the one alleged prior is 15 to 99 years or life.
2. The one prior adds nothing to the minimum.
3. Rejected: 25 to 99 years or life under § 12.42(d).

## Formalization notes

- Offense date not in the opinion; the trial cause number is from 2020, so
  1 June 2019 is assumed. Any date from 2013 to 2025 reads the same way here.
- No block models § 71.02. The offense is given as `grade := .first` with
  `ownFloorYears := 15`, the minimum § 71.02(b)(3) fixes, as the opinion states
  it. So the 15-year floor in claim 1 rests partly on an input; what the rules
  add is that one prior gives no more than § 12.42(c)(1)'s 15 and never the 25
  of § 12.42(d).
- One prior (`priors := [prior]`), as alleged. The opinion does not say what it
  was; it is taken to be a felony other than a state jail felony. The judgment's
  recital of two enhancements is the error, and is not used.
- The involuntary-plea holding (habeas) is not modelled.

## Analysis

All claims hold under the dated rules, none stale. The court's range and the
block agree: one prior on a first degree felony reaches only § 12.42(c)(1),
whose 15-year minimum is the one § 71.02(b)(3) already sets.
