# Montgomery v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 20 September 1978
- CourtListener cluster: 2443754
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

A jury convicted Montgomery of aggravated assault; the trial court found two
previous felony convictions alleged for enhancement true and assessed life
under § 12.42(d). One of the two was a federal conviction for making a false
written statement to a licensed firearms dealer.

The other prior is not described here. The companion opinion *Ex parte
Montgomery* (cluster 2443772) says a 1969 Williamson County burglary conviction
was used in this cause (No. 49,806), and that the judgment here was entered on
10 November 1975.

## What the court held

The federal conduct was not a felony under Texas law, so the federal conviction
could not be used:

> "the prior federal conviction was erroneously used by the court to enhance
> appellant’s punishment."

> "The cause is therefore remanded for assessment of punishment by the court in
> accordance with the provisions of V.T.C.A., Penal Code, § 12.42(a)."

## Formalization notes

- Whether an out-of-state or federal conviction counts is not modelled. The
  holding that the federal one does not is an input: it is left out of `priors`.
  What the block is tested on is what follows: with one usable prior, § 12.42(a)
  and not (d).
- Grade: third degree (aggravated assault under the 1974 § 22.02; the opinion
  does not state it, but *Ex parte Montgomery* treats the companion aggravated
  assault as a third degree felony).
- Burglary prior: offense 1 January 1969 and final within that year are assumed
  (only the year 1969 is known).
- Governing date: the offense, not stated; 1 June 1975 is assumed.
- § 12.42(a) is read in today's text; its wording has changed since ("shall be
  punished for a felony of the second degree" is the same in substance).
