# San Jacinto River Authority v. City of Conroe

- Court: Supreme Court of Texas
- Docket: 22-0649
- Decided: 12 April 2024
- CourtListener cluster: 9493412
- Block: `TxLaw.Rules.CP.AppellateJurisdiction` (Government Code § 311.034)

## Facts (from the opinion)

The River Authority sold surface water to two cities under contracts that
require pre-suit mediation of performance defaults. It sued the cities for
unpaid rates. Local Government Code § 271.154 makes agreed adjudication
procedures enforceable. The trial court granted the cities' pleas to the
jurisdiction; the court of appeals affirmed because there had been no pre-suit
mediation, citing Government Code § 311.034.

## What the court decided

Reversed and remanded. The procedures do not limit the waiver of immunity.
§ 311.034 does not reach them: they are not statutory, and § 271.154 does not
require anything before suit.

> "We conclude that this statute does not apply to section 271.154 of the Local
> Government Code because contractually selected adjudication procedures are not
> statutory and their enforcement by a court would necessarily occur after suit
> is brought."

Results checked:

1. The contract's mediation clause is not jurisdictional.
2. § 271.154 is not a statutory prerequisite to suit.
3. Rejected: the court of appeals' holding that failure to mediate deprived the
   trial court of jurisdiction.

## Formalization notes

- The clause: `inStatute := false` (it is in the contract), required and due
  before suit, as the contracts say.
- § 271.154 itself: in a statute, but its words require nothing of a claimant
  and nothing before suit.
- Ruling date 12 April 2024.
- Not modelled: whether the claims were payment or performance defaults, and
  the essential-terms requirement of § 271.151.
- The block's own worked example states claim 1.
- Not legal advice.
