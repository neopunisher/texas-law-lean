# Miller v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0705-11
- Decided: 21 November 2012
- CourtListener cluster: 2945763
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Just after 12:30 a.m. on 8 May 2008 officers answering a disturbance call
knocked at Miller's apartment. She let them in. She had damaged her own things,
had no injuries and said no one had been violent; only her sleeping children
were there. Within about five minutes she told the officers four times to
leave. They stayed to wait for a warrant check, which they admitted they
planned to leave after. They had no probable cause to arrest her. While they
waited, a trooper saw a burnt marijuana cigarette and foil; she was arrested
and two baggies with traces of powder were found. There was no search warrant
and no consent to search.

## What the court decided

The court of appeals upheld the denial of the motion to suppress under the
emergency doctrine. The Court of Criminal Appeals reversed: the investigation
was over, consent to enter had been revoked, and the officers had no right to be
where they saw the items, so plain view did not apply.

> "by remaining in her apartment, the officers were not at a vantage point where
> they had the right to be."

Results checked:

1. The initial entry, by invitation, was lawful.
2. The items seen after she revoked consent must be suppressed.
3. Rejected (court of appeals): the items were admissible.

## Formalization notes

- Governing date: the search, 8 May 2008.
- `consent := false` after the revocation; `emergency := false`: the officers
  saw no injury and no other adult, and by their own account were only waiting
  for a warrant check.
- `plainView` is not set from the court's conclusion. The block asks whether the
  item was "seen from a place the officer had a right to be", so it is computed:
  `officersMayBeThere` runs `justified` on the officers' presence itself, and
  the answer is used as `plainView`.
- Whether remaining was criminal trespass (art. 38.23 by way of Penal Code
  § 30.05) was dismissed as improvidently granted; `brokeStatute` is left false.
- The arrest and the baggies found after it rest on what was seen in the same
  unlawful presence and are not claimed separately.
