# Timms v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 27 October 1976
- CourtListener cluster: 1761280
- Block: `TxLaw.Rules.PE.CriminalMischief`

## Facts (from the opinion)

The indictment alleged that on or about 28 November 1974 Timms intentionally and
knowingly damaged an automobile owned by Sue Payne, causing pecuniary loss of
more than $200 but less than $10,000. It did not allege that he acted without
the owner's effective consent. He stood convicted of third degree criminal
mischief; this was an appeal from an order revoking probation.

## What the court held

Intentional or knowing damage to another's tangible property

> "does not constitute an offense if done with the consent of the owner of the
> property."

Lack of effective consent is an essential element, so the indictment was
fundamentally defective. Judgment reversed, prosecution dismissed.

Results checked:

1. The acts alleged, done with the owner's consent, are no offense.
2. The same acts without consent are an offense.
3. Rejected: that the acts alleged are an offense whatever the owner's consent.

## Formalization notes

- Governing date: the alleged offense, 28 November 1974. The block dates only the
  2025 changes to § 28.03 (`committed`, not set here; none of them bears on
  these facts), so it reads today's § 28.03(a) and the claims may be marked
  stale. The
  opening words of (a) and (a)(1), as the opinion quotes the 1974 text, are the
  ones the block reads.
- This is a weak test. The holding is about what an indictment must plead, which
  no block models; what is checked is the rule it rests on, that consent takes
  the conduct outside the offense. The indictment says nothing about consent, so
  both values are tried.
- `loss := 1_000_00` is a figure inside the alleged range; it plays no part in
  whether there is an offense.
- The grade is not claimed: the 1974 value bands ($200 to $10,000, third
  degree) differ from today's and were not in issue.

## Analysis

All claims hold under today's text and are marked stale: § 28.03 has been
amended many times since 1974 and the block dates only the 2025 changes. The opening
words that carry the consent element are the same as those the opinion quotes.
