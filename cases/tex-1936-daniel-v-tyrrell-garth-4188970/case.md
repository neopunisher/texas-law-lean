# Daniel v. Tyrrell & Garth Investment Co.

- Court: Supreme Court of Texas
- Decided: 8 April 1936
- CourtListener cluster: 4188970
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. II, § 1)

## Facts (from the opinion)

A 1929 Act put title insurers under the Board of Insurance Commissioners, which
was to fix their rates. Section 3 also let an interested person sue in the
District Court of Travis County to review a rate order, "in which suit the Court
may enter a judgment correcting the Board’s order and fixing such rates as may
be proper". Tyrrell & Garth had an earlier contract with a title company at
lower rates and sued to enforce it.

## What the court held

The Act applies to the earlier contract and the police power allows that; the
Court of Civil Appeals is reversed. The part of § 3 that lets the district court
fix rates is void under art. II, § 1, and is severable. A court may review rates
and may adjudge them unjust or illegal, but may not substitute its own.

> "the part of the Act under consideration which attempts to confer the
> rate-making power on the District Court of Travis County is in contravention
> of Section 1, Article II, of our State Constitution."

Results checked:

1. The district court may not be given the power to fix title insurance rates.
2. A court may review the Board's rates and adjudge them unjust or illegal.

## Formalization notes

- Governing date: the Act's effective date, 27 February 1929. Art. II, § 1 has
  not changed.
- Fixing rates for the future is `.makeLaw`. The opinion says it "is settled by
  the authorities of this State that rate-making ... is a legislative power";
  that classification is taken as a premise. It does most of the work: the block
  then only asks whether the actor's department is the power's department and
  whether the constitution expressly permits the exception. This is a thin test.
- Reviewing and annulling a rate order is `.decideCases`.
- `expresslyPermitted := false`: no provision the opinion names lets a court fix
  rates.
- Not modelled: the judgment's main ground (police power over an existing
  contract and the Act's lack of an exception), so the Court of Civil Appeals'
  result is not stated as a `#rejected`; and severability.

Not legal advice.
