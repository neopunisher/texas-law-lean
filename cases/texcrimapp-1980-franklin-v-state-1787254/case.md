# Franklin v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 19 November 1980
- CourtListener cluster: 1787254
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

On 28 July 1977 the appellant robbed a Houston supermarket with a pistol. The
jury convicted him of aggravated robbery and found that he had been convicted
previously of two felonies. The trial court sentenced him to life under § 12.42(d)
and refused a punishment-stage instruction on temporary insanity from
intoxication in mitigation (§ 8.04).

## What the court held

Affirmed. There was no reversible error in the procedure: once the jury finds the
two priors,

> "the penalty is fixed by law and it would not be proper for the jury to assess punishment"

or consider voluntary intoxication in doing so.

Results checked:

1. With two priors found, punishment is fixed at life.
2. No lesser term was open.

## Formalization notes

- The dates and order of the priors are not stated; sequence is assumed, as the
  indictment alleged habitual status and the evidence was undisputed.
- § 8.04 (mitigation for temporary insanity from intoxication) is not
  formalized in this case; `PE.InsanityDefense` states it
  (`VoluntaryIntoxication.admissibleInMitigation`).

## Analysis

Both claims fail and are stale: the block gives life or 25 to 99 years. The court
applied the 1974 text of § 12.42(d), which fixed life; the range came with a
later amendment in the 1980s. The dated rules start on 1 September 1994, so this
is not a finding about the block's reading.
