# Ramirez v. State

- Court: Court of Criminal Appeals of Texas (Commissioner's opinion, approved)
- Decided: 17 September 1975
- CourtListener cluster: 1786585
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Ramirez possessed a firearm away from home on 14 June 1974 (former § 46.05,
third degree). One 1967 conviction for murder without malice was alleged both as
the element making him a felon and to enhance punishment under former
§ 12.42(a). He got five years as a second degree felon.

## What the court held

The conviction used as an element could not be used again; punishment set aside
and remanded for third degree punishment.

> "was not available and could not be again used to enhance the punishment"

## Formalization notes

- Governing date: the offense, 14 June 1974. No version of § 12.42 before 1994 is
  modelled (`punishmentOn` gives `none`), so the claims read today's text and the
  checker marks them stale.
- The 1967 conviction is entered as a prior. Leaving it out would put the court's
  answer into the facts.

## Result: the claim fails under today's text (stale)

The block gives second degree. It has no rule that a conviction used as an element
of the offense cannot also enhance. The rule is the court's (*Garcia*, then this
case; followed in *Hernandez v. State*, 1996), not the section's words, and it has
not been undone by any later wording the block reads. Same gap as
`texcrimapp-1996-hernandez-v-state-5263998`.

Not legal advice.
