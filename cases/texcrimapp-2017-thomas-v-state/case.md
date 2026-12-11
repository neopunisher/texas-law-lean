# Thomas v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0295-16 · Decided: 5 April 2017
- CourtListener cluster: 5448171
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Thomas was indicted for engaging in organized criminal activity (third degree), the
underlying offense being theft of $1,500–$20,000 (a state jail felony). His priors
included (1) third-degree felony escape and (2) state-jail-felony burglary of a building
whose punishment had been enhanced to the third-degree range by two prior state jail
felonies. Under a charge bargain he pleaded guilty to state-jail theft and true to the
enhancements, was admonished on a second-degree range, and got 20 years. The court of
appeals held that a state jail felony "may not be enhanced under Section 12.425 ...
through a combination of a prior conviction for a non-state jail felony ... and a prior
conviction for an enhanced state-jail felony"; the sentence was outside the state-jail
range.

## What the court said

The CCA took that holding as unchallenged and decided the remedy (plea set aside). In
fn. 2 it said the parties' belief that the organized-crime charge carried 25–99 or life
"was mistaken because, pursuant to Penal Code Section 12.42(d), appellant's prior
state-jail felony burglary conviction was not available to enhance his third-degree
felony charge".

Claims: theft — state-jail range (court of appeals, unchallenged); second degree (trial
court, should fail). Organized crime — not § 12.42(d) (CCA fn. 2); § 12.42(d) (parties'
belief, should fail).

## Formalization notes

- Offense date not in the opinion: after 1 September 2011 (§ 12.425 applied) and before
  the 2015 theft-value changes; 1 September 2011 chosen.
- The enhanced state-jail burglary is `kind := .stateJail`: the block's `other` lists
  only first–third degree, § 12.35(c), and out-of-code felonies; one enhanced under
  § 12.425(a) is still a state jail felony "punishable under Section 12.35(a)", as both
  courts here read it. Prior dates are not given and play no part.

## Analysis

The claims use the dated rules (`punishmentOn`), which read §§ 12.35, 12.42 and 12.425 as in force on the governing date (version `v2011`), so none is stale. The courts' results hold and the trial court's and parties' mistaken ranges fail, as expected. The governing date, 1 September 2011, is the day § 12.425 took effect. The trial court's and the parties' positions are recorded as `#rejected`.
