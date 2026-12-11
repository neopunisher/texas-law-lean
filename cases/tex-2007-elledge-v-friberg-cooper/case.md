# Elledge v. Friberg-Cooper Water Supply Corp.

- Court: Supreme Court of Texas (per curiam)
- Docket: 06-0677
- Decided: 24 August 2007 (240 S.W.3d 869)
- CourtListener cluster: 894894
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code §§ 16.003(a), 16.004(a)(3))

## Facts (from the opinion)

In August 2000 Wichita County contracted with Elledge to improve rural
waterline service. Elledge billed Friberg-Cooper (not a party to the contract)
for his insurance and equipment, and it paid. On 30 August 2004, "more than two
years but less than four years after the final invoice payment", Friberg-Cooper
sued Elledge for restitution on an unjust-enrichment theory.

## What was decided

"Unjust enrichment claims are governed by the two-year statute of limitations
in section 16.003 of the Civil Practice and Remedies Code." The court read
§ 16.003's "taking or detaining the personal property of another" to cover
extra-contractual unjust-enrichment claims and "debt" in § 16.004 as contract
claims, and held Friberg-Cooper's claims "time-barred under the applicable
two-year limitations period". Reversed: the court of appeals had applied the
four-year "debt" period of § 16.004(a)(3) and held the suit timely.

## Governing date

The day the claim accrued (the final invoice payment), from which the period
runs. The date is not stated; 29 August 2002 is the latest day consistent with
"more than two years" before 30 August 2004, and so the most favourable to
Friberg-Cooper.

## Formalization notes

- Action: `takingOrDetaining`, the court's own placement of unjust enrichment.
  The block takes the characterization as input; it does not decide it.
- The reversed court-of-appeals result ("timely") is claimed on the Supreme
  Court's characterization. On the court of appeals' characterization (`debt`,
  four years) the block would also say timely; the comparison claim shows the
  four-year period it relied on.

## Analysis

All claims hold or fail as expected, but are marked stale because § 16.003 was
amended in 2005 (S.B. 15, adding the § 16.0031 cross-reference to (a)); that
amendment does not change the two-year period for taking or detaining property.
