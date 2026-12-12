# Heggen v. Pemelton

- Court: Supreme Court of Texas
- Docket: D-1288 (836 S.W.2d 145)
- Decided: 24 June 1992; judgment modified 9 September 1992
- CourtListener cluster: 1653490
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

The Pemeltons married in 1960. Ms. Heggen's parents gave her a 32-acre ranch
in 1969, her separate property, where the couple lived. She filed for divorce
in January 1988. The decree awarded her the 32-acre homestead, ordered her to
pay Mr. Pemelton $150,000 for his community interest in the homestead, and put
an equitable lien on the homestead to secure it. The judgment said the sum was
part of the division of community property and was given as his interest in the
homestead. The court of appeals affirmed.

## What the court decided

Reversed and remanded. The lien secured a money judgment that was not purchase
money, taxes or improvements contracted for in writing, so it could not reach
the homestead. A lien could secure Mr. Pemelton's reimbursement for community
improvements only if it met the constitutional conditions.

> "did not fit into any of the categories allowed by the Texas Constitution"

Results checked:

1. The equalizing judgment cannot be secured by a lien on the homestead.
2. On the date, the categories were purchase money, taxes and improvements.
3. On the record it was not a valid improvement lien.
4. On remand, a written contract with both spouses' consent would support one.

## Formalization notes

- Governing date: the decree that imposed the lien. The opinion does not date
  it; it was entered after January 1988 and before the appeal decided in 1991.
  1 January 1989 stands in; § 50 did not change between 1973 and 1995.
- After the divorce she is taken as a single adult. Children are not
  mentioned; a family homestead is protected the same way.
- The judgment is `DebtKind.other`: a money judgment to equalize a division.
  The block's docstring for `.other` names this case, so claim 1 is not fully
  independent of the block. Claim 2 is: it reads the dated list.
- The same decree made today might fall under § 50(a)(3), which since 1995
  includes a debt of one spouse to the other "resulting from a division or an
  award of a family homestead in a divorce proceeding". The court did not face
  that text, and the dated rule rightly leaves it out in 1989.
- Claims 3 and 4 use `improvementLienValid` in its pre-1998 form. No written
  contract appears in the record.
- Justice Cornyn concurred only in the judgment.

Not legal advice.
