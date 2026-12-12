# Sanders v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 63900 · Decided: 22 December 1982; on State's motion for rehearing 4 January 1984 (664 S.W.2d 705)
- CourtListener cluster: 2446663
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment`, `TxLaw.Rules.Theft`

## Facts (from the opinion)

The appellant was convicted of theft from the person, § 31.03(d)(4)(B), of money
of about $19 (ten years). The State's evidence: he took it from the
complainant's person as the complainant entered a bank. His testimony: he stole
it but found it on the bank's steps. He asked for a charge on misdemeanor theft
of property worth $5 or more but less than $20, § 31.03(d)(2)(A), and was
refused.

## What the court held

On original submission the court reversed: (d)(2)(A) could be a lesser included
offense under art. 37.09(2), and the testimony raised it. On rehearing it
affirmed:

> "Less serious risk of injury does not alone suffice. Value between $5.00 and
> $20.00 also must be shown."

So the appellant was not entitled to the charge.

Results checked:

1. On the State's evidence the offense is a third degree felony regardless of value.
2. Art. 37.09(2) does not reach (d)(2)(A).
3. (d)(2)(A) is not a lesser included offense of (d)(4)(B) (the original holding, rejected).
4. No entitlement to the requested charge.

## Formalization notes

- The offense date is not in the opinion; 1 January 1979 is assumed.
- The elements are the words of the two subdivisions as the court reads them:
  theft, plus either "from the person" or the value range.
- `injury := 1` on theft from the person and 0 on theft by value gives the
  original panel's "risk of injury" reading its best chance: the two still differ
  in the value element, which is the rehearing's point.
- The victim is the named complainant in both.

## Analysis

The three art. 37.09 results hold: the block's comparison reaches the rehearing's
answer from the elements alone, and the appellant's account, which would satisfy
the second step, never gets there. The checker marks these three stale only
because art. 37.07, another section in the block's heading, has been amended;
they read art. 37.09, which is not among the amended sections listed.

Claim 1 fails under today's text and is stale, not a finding: § 31.03(e)(4)(B)
now makes theft from the person a state jail felony; in the text the court
applied it was third degree, and the dated theft rules start on 1 September 2011.
Not legal advice.
