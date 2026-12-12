# Colquitt v. Brazoria County

- Court: Supreme Court of Texas (per curiam)
- Decided: 1 October 2010
- CourtListener cluster: 895262
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Colquitt fell while working at the Brazoria County jail. Within two months (55
days) he filed suit against the County and served it with the petition; he gave
no separate written notice under Tort Claims Act § 101.101. About two years
later the County filed a plea to the jurisdiction for want of notice. The trial
court denied it. The court of appeals reversed and dismissed, holding that the
2005 amendment to Government Code § 311.034 made notice before filing
jurisdictional.

## What the court decided

Reversed. The notice requirement is a statutory prerequisite and is now
jurisdictional, but § 311.034 does not change its period: a petition served
within the six months is notice.

> "The Tort Claims Act, however, does not require that notice be given before
> filing suit."

Results checked:

1. The order denying the County's plea was appealable under § 51.014(a)(8).
2. The six-month notice requirement is jurisdictional against a governmental
   unit (the court's statement of the rule; it applies where the period has run
   before suit).
3. Rejected: that notice before filing was a jurisdictional condition here,
   where suit was filed inside the six months.

## Formalization notes

- The accident date is not given. Stand-ins: accident 1 January 2006, suit filed
  25 February 2006 (55 days later), six months ending 1 July 2006, plea denied
  1 June 2008. `dueBeforeSuit` for this suit is computed from those dates: the
  period had not run when the suit was filed.
- Claim 2 sets `dueBeforeSuit := true`, the ordinary case the court describes
  ("pre-suit notice may be required if the lawsuit is filed more than six months
  after the incident").
- The block has no test of whether notice was given, so the holding that the
  served petition satisfies § 101.101 is not computed. For this suit the block
  reaches "no dismissal for want of jurisdiction" by finding no pre-suit
  condition, where the court says the (jurisdictional) notice requirement was met.
- (a)(8): the motion argued that immunity was not waived (`governmentalImmunity`).
- The court also found conflict jurisdiction (with *Cavazos v. City of Mission*).
  Not claimed: whether two decisions "hold differently" is itself the judgment,
  and the block takes it as an input.
- Not legal advice.
