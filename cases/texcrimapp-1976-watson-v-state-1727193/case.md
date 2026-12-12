# Watson v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 11 February 1976
- CourtListener cluster: 1727193
- Blocks: `TxLaw.Rules.PE.RepeatFelonyOffenders`, `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On 14 August 1974 Watson entered a service station in Wichita Falls, told the
attendant to give him all the money, had him lie on the floor, threatened to kill
him years later if he did not keep his head turned away, took about $150 from
the drawer and a customer's $10 bill, and fled. He was not shown to be armed. He
was convicted of robbery under § 29.02; punishment, enhanced under § 12.42 by a
prior felony conviction for sale of heroin, was 40 years.

## What the court held

Affirmed. Robbery is not governed by a special enhancement provision; the
general repeat offender statute applies.

> "punishment for robbery or aggravated robbery may be enhanced under the provisions of said Sec. 12.42"

Results checked:

1. The facts are robbery, a second degree felony (dated rule).
2. With one prior felony, it is punished as a first degree felony (§ 12.42(b)).
3. Rejected: § 12.42 cannot reach robbery, which stays punished as second degree.

## Formalization notes

- Governing date: the offense, 14 August 1974.
- `threatened := true`, `threatMental := .intentional`: the jury's robbery
  verdict. The threat spoken of in the opinion was of killing years later; the
  demand and the order to lie down carry the threat of present injury. Sufficiency
  was not challenged.
- The customer's $10 bill is not treated as a second robbery.
- The prior is a `.other` felony (not a state jail felony, which did not exist
  in 1974).
- The grade given to the § 12.42 facts is `.second`, written out rather than
  taken from `robberyGradeOn`, so that the undated § 12.42 claims are not marked
  as dated.

## Analysis

The § 12.42 claims read today's text and are stale: § 12.42(b) still raises a
second degree felony to first on one prior felony. `punishmentOn` has no version
before 1 September 1994.

Not legal advice.
