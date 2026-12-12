# Drilex Systems, Inc. v. Flores

- Court: Supreme Court of Texas
- Decided: 26 August 1999 (1 S.W.3d 112; opinion substituted on rehearing)
- CourtListener cluster: 1788945
- Block: `TxLaw.Rules.CP.ProportionateResponsibility`

## Facts (from the opinion)

Jorge Flores's hand was severely injured during a well-drilling operation. He,
his wife and their three children sued Amoco, Drilex and others. Before trial
Amoco settled with all of the plaintiffs for $774,675. The jury found Drilex
60 percent, Amoco 30 percent and Jorge Flores 10 percent responsible, and
awarded $2,145,000 in all (Jorge $2,000,000, Maria $100,000, each child
$15,000). Drilex elected the dollar-for-dollar credit. The court of appeals
allocated the settlement plaintiff by plaintiff and awarded $1,128,508.10 to
Jorge and $69,761.91 to Maria.

## What the court decided

The whole family is one "claimant" under § 33.011(1), so the whole settlement
is deducted from the whole award; the court of appeals' allocation was error.

> "Accordingly, the $2,145,000 to be recovered by the family must be reduced
> by $774,675, the sum of the dollar amounts of all settlements received by
> the family."

The court's arithmetic: $2,145,000 less 10 percent ($214,500) less $774,675
leaves $1,155,825, allocated among the family by their shares of the verdict.

Results checked:

1. The family's recovery is $1,155,825.
2. The court of appeals' total of $1,198,270.01 ($1,128,508.10 + $69,761.91),
   rejected.
3. Jorge's 10 percent does not bar recovery.

## Formalization notes

- The one-claimant holding itself (§ 33.011(1)) is not modelled: the block's
  `damages` is a single claimant's figure, and the family total is put there.
  So claim 1 tests the order and arithmetic of § 33.012(a) then (b), not who
  is a claimant.
- The percentage allocation among the family members is not modelled.
- Governing date: the opinion does not give the date of the injury. 1 January
  1993 is a stand-in inside the period of the text the Court quotes (former
  § 33.012(b)(1), with the election of former § 33.014). The block reads the
  current § 33.012(b), which is the dollar credit Drilex elected, without the
  election; a stale warning is expected.
- `liable` is left at its default for Drilex. MASX and MASCO are taken with
  Drilex as one defendant, as the opinion does.
- Drilex, at 60 percent, would be jointly and severally liable under
  § 33.013(b)(1); the opinion does not discuss it, so no claim is made.

Not legal advice.
