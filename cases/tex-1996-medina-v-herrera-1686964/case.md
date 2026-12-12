# Medina v. Herrera

- Court: Supreme Court of Texas
- Docket: 95-0885
- Decided: 10 May 1996, rehearing overruled 19 September 1996 (927 S.W.2d 597)
- CourtListener cluster: 1686964
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

Medina alleged that his supervisor, Herrera, punched him on a forklift on 31
October 1991 and that he hurt his back getting away. He claimed and was paid
workers' compensation benefits (over $50,000 by the time of the motion), then
sued his employer and Herrera on 28 October 1993 for intentional tort. The
court held that the Workers' Compensation Act does not apply to a worker's
intentional tort claim against the employer, but that Medina had elected the
compensation remedy.

## What the court decided

The claim against the employer is barred by election of remedies; the claim
against the co-worker is not. Applying the election defense does not violate
open courts, because no legislative act barred the intentional tort claim.

> "Thus, Medina’s intentional tort claim against Interstate has not been barred by the Legislature, but rather by his own voluntary election of an inconsistent remedy under the Workers’ Compensation Act."

Results checked:

1. No open courts violation as to the intentional tort claim against the
   employer: no statute abrogates it.

## Formalization notes

- Governing date: suit filed, 28 October 1993.
- `source := .commonLaw` (intentional tort), `abolishes := false` (the court's
  statutory ground: the Act does not reach intentional torts, so no law takes
  the claim away), `substituteRemedy := false` (the Act gives no remedy in place
  of a claim it does not touch), `restrictedByLaw := false` in the claim (no
  statute restricts the claim either).
- The election-of-remedies holding is not computed by any block and is not
  claimed.
- Not legal advice.

## Analysis

The claim holds with `restrictedByLaw := false`: § 13 says every injured person
"shall have remedy by due course of law", and where no law abolishes or
restricts the claim that remedy is still there. The `#rules` row shows `none`
because it takes the field's default, `true`.
