# Rico v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 68637
- Decided: 16 April 1986, on the State's motion for rehearing (707 S.W.2d 549);
  original submission 29 June 1983
- CourtListener cluster: 2458212
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19)

## Facts (from the opinion)

On 7 June 1980 Rico and Shanda Sanders went into a grocery; he put meat in the
cart and kept watch while she hid it and a bottle of wine in her purse. The
information charged theft only on the theory that Rico aided Sanders. The
charge let the jury convict him for his own conduct or as her aider. There was
no objection at trial (December 1980).

## What the court decided

In 1983 the court reversed: a charge allowing conviction on an unalleged theory
was fundamental error. On rehearing in 1986 it affirmed. The charge held no
error, and in any event no egregious harm appeared, since

> "the automatic reversal rule of Cumbie has been eliminated and a two-step
> inquiry has been substituted in its place."

Results checked:

1. On original submission (1983, later withdrawn): reversed as fundamental error.
2. On rehearing (1986): no automatic reversal on that ground.
3. Without an objection, "some" harm is not enough; egregious harm is needed.

## Formalization notes

- `convictsOnUnallegedTheory := true` grants appellant's reading and the 1983
  majority's: the information alleged party liability only and the charge added
  his own conduct. The 1986 court held this was no error at all (it narrowed his
  liability); the block's `favorsDefendant` would say the same, but that is the
  court's conclusion, so it is left `false` and the claims rest on the change in
  the harm standard.
- `complaint := none`: no trial objection.
- The degree of harm ("no harm at all") is the court's finding and is not claimed.
- Not tested: the pen packets, extraneous acts, ineffective assistance and the
  ownership allegation.
