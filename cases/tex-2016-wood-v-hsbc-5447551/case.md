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

- Action: `otherWithoutExpressPeriod`, the characterization the court of appeals
  used (§ 16.051). The Supreme Court did not call it an action for recovery of
  real property, so `recoveryOfRealProperty` is not used.
- Not legal advice.

## Analysis (both claims fail: a finding)

The block gives this action four years from closing, ending 2 July 2008, so it
reads the suit as out of time. The court holds no limitations period reaches it.

- The block reads § 16.051's words correctly: "Every action for which there is
  no express limitations period, except an action for the recovery of real
  property, must be brought not later than four years after the day the cause
  of action accrues."
- The court's result does not come from those words but from art. XVI, § 50(c):
  a lien that does not secure a conforming debt is not valid, and an action to
  declare that is not cut off by limitations. The block has no way to say that
  an action is subject to no limitations period: its only outlets are
  `recoveryOfRealProperty` and `otherWithExpressPeriod`, which mean "answered
  elsewhere", and neither is what the court held.
- So the gap is in the block's coverage, not in the formalization or the court:
  a suit to quiet title against a constitutionally invalid homestead lien needs
  its own case in the block (or a § 50(c) input). Not marked `#disputed`, since
  the court is not at odds with the law, only with a block that stops at ch. 16.
  The dissent would have given the block's answer.
