# Gonzalez v. Avalos

- Court: Supreme Court of Texas
- Docket: not stated in the opinion text
- Decided: 2 March 1995 (per curiam)
- CourtListener cluster: 1742448
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Avalos sued a Department of Human Services supervisor, Gonzalez, individually
over his son's death from abuse the unit had not investigated. Gonzalez moved
for partial summary judgment on official immunity; the trial court denied it
and he took an interlocutory appeal (former § 51.014(5)). The application to
the Supreme Court claimed jurisdiction for a question of law (§ 22.001(a)(6)),
conflict ((a)(2)) and construction of a statute ((a)(3)). There was no dissent
in the court of appeals; the cases said to conflict are factually
distinguishable, and the DHS statutes were construed for the first time.

## What the court held

No jurisdiction: an interlocutory appeal is final in the court of appeals
absent dissent or conflict, so (a)(3) and (a)(6) do not apply, and there is no
conflict. Order granting the writ withdrawn; application dismissed.

> "In interlocutory appeals made final in the court of appeals, supreme court jurisdiction must be sustained under subsection (a)(1) (dissent) or subsection (a)(2) (conflicts), and not under subsection (a)(3) (statutory construction)."

## Formalization notes

- Governing date: the day the order was signed; not stated, 1994 assumed (the
  court quotes § 51.014(5), Supp. 1993). Any day from 14 June 1989 to 31 August
  2017 gives the same result.
- `statuteConstruction` and `importantError` are set true, as the application
  alleged: the point of the case is that they do not help.
- The conflict is recorded with `wouldOverrule := false`, the court's finding
  that each cited case is distinguishable on its facts. The second claim drops
  the conflict altogether, so it tests only that the statute-construction
  ground does not reach a final interlocutory appeal.

Not legal advice.
