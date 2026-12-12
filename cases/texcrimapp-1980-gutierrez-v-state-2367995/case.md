# Gutierrez v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 58125 · Decided: 17 December 1980 (rehearings denied 1982)
- CourtListener cluster: 2367995
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

On 19 January 1977 heroin was dropped from a car the appellant was driving. He
was convicted of possession of heroin, a second-degree felony under art. 4476-15,
with one prior felony conviction alleged for enhancement. The jury was told to
punish it as a first-degree felony and assessed 50 years.

## What the court held

Affirmed. § 12.41, which classes convictions under other codes as third degree,
applies to the enhancing convictions, not to the offense on trial:

> "The second degree felony was properly enhanced to a first-degree felony"

The en banc court later denied rehearing on the sufficiency of the evidence.

Results checked:

1. Punishment is for a first-degree felony.
2. Rejected: punishment for a second-degree felony.
3. 50 years is within the range.

## Formalization notes

- The block takes the category of the offense on trial as given. `second` is the
  grade the Controlled Substances Act names; the block does not model § 12.41, so
  the classification argument itself is not tested, only § 12.42(b) applied to the
  grade the court used.
- Sufficiency and the evidentiary complaint are not modelled.

## Analysis

The block agrees. The claims are marked stale because § 12.42 has been amended
since 1977; for a second-degree felony with one prior felony the result is the
same.
