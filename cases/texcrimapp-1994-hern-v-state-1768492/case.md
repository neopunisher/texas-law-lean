# Hern v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 107-94
- Decided: 2 November 1994 (892 S.W.2d 894)
- CourtListener cluster: 1768492
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders` (with `maxConfinement` from `TxLaw.Rules.Core`)

## Facts (from the opinion)

On 10 July 1992 Hern pleaded guilty to an indictment charging theft of a firearm
over $400, a third degree felony. The indictment had no enhancement allegations.
The trial court admonished him on a range of not less than 2 nor more than 20
years (the second degree range) and, under the plea agreement, sentenced him to
20 years. It then granted a new trial on its own motion, and the State
reindicted him with enhancement allegations. A footnote says a reindictment of
9 July 1992, on which the parties did not proceed, had an enhancement paragraph
that would have made the punishment that of a second degree felony under
§ 12.42(a).

## What the court held

The conviction was void because the sentence exceeded the maximum for a third
degree felony. The trial court could not set it aside on its own motion, but
because it was void the State may reindict and reprosecute; habeas relief on
double jeopardy was rightly denied.

> "appellant's conviction was void because the sentence exceeded the maximum allowed for a third degree felony"

Results checked:

1. With no enhancement alleged, the punishment is that of a third degree felony.
2. Twenty years is above the maximum of that range.
3. Rejected: the second degree range the trial court recited.

## Formalization notes

- Governing date: 10 July 1992, the day of the plea. The opinion does not give
  the offense date; it is on or before that day.
- `grade := .third` is the grade of the offense pleaded to, taken from the
  indictment as the opinion describes it. The block does not derive it: the
  dated rules of `Theft` start on 1 September 2011, and today's § 31.03(e)(4)(C)
  makes theft of a firearm a state jail felony, so the Theft block is not used.
- `priors := []`: the indictment he pleaded to alleged none. The reindictments'
  enhancement allegations are not entered; the opinion does not say what
  convictions they alleged.
- No version of § 12.42 before 1 September 1994 is modelled (`punishmentOn`
  gives `none`), so the claims read today's text and the checker may mark them
  stale. The third degree range (2 to 10 years) was the same in 1992.
- Not modelled: the double jeopardy holding, the trial court's power to grant a
  new trial on its own motion, and the effect of a void sentence.

## Result

All three claims hold under today's text and are marked stale (§§ 12.35 and
12.42 amended from 1 September 1994, and no dated rule reaches 1992).

Not legal advice.
