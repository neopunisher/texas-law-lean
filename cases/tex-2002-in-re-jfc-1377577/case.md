# In the Interest of J.F.C., A.B.C. and M.B.C.

- Court: Supreme Court of Texas
- Docket: 01-0571
- Decided: 31 December 2002 (96 S.W.3d 256)
- CourtListener cluster: 1377577
- Also in the sample as cluster 5275637 (the same decision, with the dissents)
- Block: `TxLaw.Rules.CP.CommonClaims` (FA § 161.001)

## Facts (from the opinion)

The Department of Protective and Regulatory Services removed three children
(four, two, and seven months old) from their parents in October 1997 under
chapter 262 for abuse or neglect. The trial court entered four orders setting
out what each parent had to do to get them back. Neither parent paid any child
support, attended any parenting or anger-control class, or completed a
psychiatric evaluation. Trial was in February 1999, about sixteen months after
removal; judgment in March 1999 terminated both parents' rights and recited
that termination was in the children's best interest. The jury charge omitted
best interest from material parts, without objection. The court of appeals
reversed and remanded for a new trial.

## What the court decided

The charge was wrong, but the trial court's express finding supplies best
interest under Rule 279; ground (O) was established as a matter of law for each
parent. Reversed, and judgment rendered terminating the parent-child
relationships. Two justices dissented.

> "Accordingly, the parental conduct
> described in subsection 161.001(1)(O) of the Family Code was established as a matter of
> law."

Results checked:

1. Ground (O) is established on these facts.
2. The ground bears the letter O.
3. Termination may be ordered (ground and best interest), though no
   endangerment finding is relied on.
4. Rejected: the court of appeals' result, that the judgment terminating could
   not stand.

## Formalization notes

- Governing date: the suit, filed October 1997; order rendered March 1999. The
  days of the month are stand-ins.
- `monthsInConservatorship := 16`: October 1997 to February 1999.
- `bestInterestFound`: the judgment's express recital. That this finding could
  supply the omitted jury finding (Tex. R. Civ. P. 279) is the court's main
  procedural holding and is not modelled; claim 3 assumes it.
- `unableToComply` is left false: the (d) defense did not exist until 2017, and
  the parents said they chose not to comply.
- Not modelled: Rule 279, broad-form submission, due process and ineffective
  assistance; the endangerment grounds, which the court did not reach.
