# Lightner v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 31 March 1976 (535 S.W.2d 176)
- CourtListener cluster: 1515483
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On 25 September 1974 in Irving, Lightner took money from the cash register of
Triangle Cleaners. An employee discovered it, ran out and yelled for police;
Lightner ran to his car. An officer stopped him behind the shopping center,
about 100 yards from the theft, within a few minutes. During a pat down
Lightner turned and struck the officer in the chest with his elbow; the
officer's chest was bruised. Lightner testified that he took the money but that
the struggle had nothing to do with the theft. Forty-four dollars was found in
his car.

## What the court held

The evidence was sufficient for robbery. The 1974 Penal Code reaches violence
used in immediate flight to keep stolen property; the old rule that the violence
must come before the taking no longer applies. Affirmed.

> "there is sufficient evidence to show that appellant injured the police officer in an effort to maintain control of the stolen property while in immediate flight from the theft"

Results checked:

1. Robbery (§ 29.02(a)(1)), second degree, by injury to the officer in flight.

The judgment is recorded as a conviction for aggravated robbery, but the only
ground was whether there was a robbery, so no aggravator is claimed or tested.

## Formalization notes

- Governing date: the offense, 25 September 1974.
- `timing := .immediateFlight` and `intendedToGetOrKeep := true` are the two
  findings the court drew from the evidence (distance and time; why he struck).
  The block takes both as inputs and computes neither. What the claim tests is
  the rule: force used after a completed taking, in flight, against someone who
  is not the owner, is robbery. It does not test whether these facts amount to
  "immediate flight".
- `harm := { impairment := true }`: the bruised chest, § 1.07(a)(8).
- `harmMental := .knowing`: he turned and struck the officer with his elbow. Any
  of intentional, knowing or reckless gives the same result.
- Not legal advice.
