# Grapevine Excavation, Inc. v. Maryland Lloyds

- Court: Supreme Court of Texas (certified question from the Fifth Circuit)
- Decided: 6 July 2000, rehearing overruled 18 January 2001 (35 S.W.3d 1)
- CourtListener cluster: 1576008
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (CPRC §§ 38.001, 38.006)

## Facts (from the opinion)

Grapevine sued its insurer, Maryland Lloyds, for breach of contract for refusing
to defend it. The Fifth Circuit held Maryland had breached and asked whether the
policyholder may recover attorney's fees although the insurer is subject to
statutes listed in § 38.006.

## What the court held

Yes, unless fees are available under another statutory scheme.

> "the insurer is liable for reasonable attorney's fees incurred in pursuing the
> breach-of-contract action under section 38.001 unless the insurer is liable for
> attorney's fees under another statutory scheme."

Results checked:

1. The insurer owes fees under § 38.001.
2. It would not, if another statute gave fees.
3. (rejected) Maryland's reading: a listed insurer is exempt outright.

## Formalization notes

- `payer := .corporation`. A Lloyd's plan is in law an association of
  underwriters, not a corporation; the court did not address this. `.individual`
  would give the same results.
- The certified question assumes a successful suit; the amount of damages is not
  determined, so `damages := $1` stands for "something recovered".
- Filing and presentment dates are stand-ins (1997); they do not affect the
  result for this payer.
