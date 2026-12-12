# Wood v. HSBC Bank USA, N.A.

- Court: Supreme Court of Texas
- Decided: 20 May 2016
- CourtListener cluster: 5447551
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.051)

## Facts (from the opinion)

The Woods took a home-equity loan on their homestead on 2 July 2004. Nearly
eight years later they gave notice that it did not comply with Tex. Const. art.
XVI, § 50(a)(6) (closing fees over 3%, among other things); the lenders did not
cure. On 9 July 2012 they sued to quiet title, among other claims. The court of
appeals held the liens voidable and the residual four-year statute, running
from closing, applied.

## What the court held

No statute of limitations applies to the action; the court of appeals is
reversed in part.

> "We. conclude that liens securing constitutionally noncompliant home-equity loans are invalid until cured and thus not subject to any statute of limitations."

(The stray period after "We" is in the source text.)

Results checked: the July 2012 quiet-title claim was not barred.

## Formalization notes

- Action: `quietTitleInvalidHomesteadLien` (Tex. Const. art. XVI, § 50(c)). The
  lien is taken to be invalid as alleged: the defect was noticed and not cured.
  The court decided limitations, and remanded the rest.
- Not legal advice.

## Analysis

The block first had no way to say that an action has no limitations period, so
it gave this suit § 16.051's four years, ending 2 July 2008, and both claims
failed. It now reads art. XVI, § 50(c) over § 16.051 (`s50c`, `timely`), as the
court did. § 16.051's words alone would give four years, which is the dissent's
answer and the court of appeals'.
