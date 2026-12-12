# Armendariz v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 0070-02 (123 S.W.3d 401)
- Decided: 10 December 2003
- CourtListener cluster: 1495683
- Blocks: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01),
  `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)
- The same opinion is also clusters 2936025 and 1991772.

## Facts (from the opinion)

On 10 June 1999 Odessa officers, with an Ector County deputy, Paquette, watched
Armendariz on an anonymous tip. Paquette, undercover, saw him commit a traffic
offense (passing on the shoulder), radioed it to the Odessa officers and told
them to stop the car. They stopped it inside Ector County but outside the city
limits, received his voluntary consent to search, and found cocaine. Paquette
kept radio contact and arrived a few minutes later.

## What the court decided

The Eighth Court of Appeals held that the cocaine should have been suppressed.
The CCA reversed. Under art. 14.01(b) as read in *Astran v. State*, Paquette in
effect made the arrest, within his own county, so the city officers'
jurisdiction did not matter:

> "appellant's arrest was lawful because Paquette himself, in effect, arrested
> appellant"

(the court's words for what the trial court could reasonably have concluded).

Results checked:

1. Art. 14.01 authorizes the arrest, taken as Paquette's.
2. The cocaine is not excluded under art. 38.23.
3. Rejected: it is excluded (court of appeals).

## Formalization notes

- Governing date: the stop, 10 June 1999.
- The arrest is modelled as Paquette's: a peace officer who saw the offense.
  Attributing the Odessa officers' stop to him is the *Astran* step; neither
  block computes it, and the art. 14.01 block says an officer outside his
  authority is not modelled. So these claims test only art. 14.01(b) (any
  offense within view, here a minor traffic offense) and what follows under
  art. 38.23. Geographic jurisdiction and art. 14.03(d) and (g) are not tested.
- `offense := .classC`: the traffic offense. The grade does not matter to (b).
- The suppression item is the stop (`sawTrafficViolation := true`); the search
  rested on consent, which the block would also accept on its own.
