# Patterson v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: PD-0117-03 (152 S.W.3d 88)
- Decided: 10 November 2004
- CourtListener cluster: 2936195
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Patterson spent the night at co-workers' home. He got into bed with their
eleven-year-old daughter, unbuttoned his pants, tried without success to make
her touch his genitals, and then penetrated her anus with his penis. After she
returned from the bathroom the same thing happened again. The jury convicted
him of aggravated sexual assault by penetration (count I, with a paragraph of
indecency by contact), aggravated sexual assault by contact (count II, with an
attempted indecency by contact) and indecency with a child by exposure (count
III).

## What the court decided

The Third Court of Appeals reversed the indecency by contact and indecency by
exposure convictions on double jeopardy grounds and affirmed the rest. The CCA
affirmed, on the construction of § 3.03 rather than the Constitution: the
exposure was part of the assault.

> "Under the facts of these incidents, exposure was incident to and subsumed by
> the aggravated sexual assault."

Results checked:

1. Aggravated sexual assault by penetration, first degree.
2. Aggravated sexual assault by contact (the child's anus and his genitals).
3. The exposure, taken alone, is indecency with a child by exposure.
4. The exposure is not a second offense beside the penetration.
5. Contact on the way to the penetration is not a second offense (court of
   appeals, noted as correct and not challenged).
6. Rejected: the State's position that the exposure was a separate offense.

## Formalization notes

- The offense date is not in the opinion. 1 January 2000 is assumed (the court
  of appeals decided in 2002); any date from 1 September 1994 to 31 August 2001
  gives the same answers to claims 1 to 3.
- Intent to arouse or gratify, and intent or knowledge, are taken from the
  jury's verdict; the opinion does not discuss them.
- `monthsActorOlder := 240` is assumed (an adult drinking with the parents). It
  only rules out the age defense to § 21.11.
- The `true` in `.exposure true` ("only a step in a penetration charged")
  carries the opinion's reading of the record: no occasion when the exposure
  stood apart from the assault. Claim 4 therefore tests only that the block
  gives the *Patterson* consequence for that fact. `separateOffenses` cites
  *Patterson*, so claims 4 to 6 are regression tests, not independent checks.
- The attempted indecency by contact (attempt is not modelled) and § 3.03's
  consecutive sentences are not formalized.
- *Speights v. State* (2015) later held that *Loving* controls exposure beside
  contact and did not reexamine *Patterson* for penetration.
