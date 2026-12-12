# Deen v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 15 February 2017
- CourtListener cluster: 5447704
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Deen served a four-year sentence for aggravated robbery (below the five-year
minimum) with a concurrent sentence for cocaine possession. Thirty days after his
release (9 November 2010) he possessed less than one gram of cocaine, a state
jail felony. The State alleged the aggravated robbery to raise the range to third
degree under § 12.35(c)(2)(A). He pleaded true; the trial court assessed four
years. The court of appeals held the prior void and unavailable.

## What the court held

Deen is estopped from attacking the lenient judgment, so it could be used.

> "Because Appellant is estopped, he is not entitled to a new punishment hearing."

## Formalization notes

- Governing date: the new offense, about December 2010; 15 December 2010 stands in.
- Only the alleged prior is in the facts (the block's `priors` is what is shown
  on the trial). The cocaine prior was not used to enhance.
- Estoppel and the voidness of an illegally lenient judgment are not modelled.

## Result: the third degree claim fails (finding)

The block agrees § 12.35(c) applies but then gives second degree: it uses the one
aggravated robbery again as the prior felony of former § 12.42(a)(3). The court
treated the punishment range as third degree (2 to 10 years). This is the
anti-double-use rule of *Hernandez v. State* (1996), which the block does not have
(`one_prior_serves_twice`). See `texcrimapp-1996-hernandez-v-state-5263998`.
A second, unused conviction (the cocaine possession) would by the words support
second degree; it was not alleged for that.

Not legal advice.
