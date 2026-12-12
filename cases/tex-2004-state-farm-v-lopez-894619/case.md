# State Farm Mutual Automobile Insurance Co. v. Lopez

- Court: Supreme Court of Texas
- Decided: 3 December 2004 (on rehearing)
- Docket / cite: 156 S.W.3d 550
- CourtListener cluster: 894619

## Facts (from the opinion)

Policyholders sued State Farm in 1998 for dividends from its surplus. The trial
court certified a class after a hearing on 31 August 1999, without a trial plan.
State Farm took an interlocutory appeal; the court of appeals affirmed, holding
both that State Farm had waived the trial-plan complaint and that *Bernal* did
not require a plan in every certification order.

## What the court held

Interlocutory appeals are generally final in the courts of appeals, but the
decision conflicted with *Southwestern Refining v. Bernal*, giving conflicts
jurisdiction. The 2003 amendment that let class-certification orders reach the
Supreme Court without a conflict did not apply to this appeal. The certification
was reversed.

> "the court of appeals’ decision conflicts with Bernal, and we have jurisdiction in this interlocutory appeal."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Filed 1998; the order is dated 1 September 1999 as a stand-in for the day after the 31 August 1999 hearing (any day before 2017 gives the same results).
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `wouldOverrule := true`: *Bernal* required the trial court to show how the class claims would be tried; the court of appeals held no plan was needed.
- Not modelled: the Rule 42 analysis and the alternative-holding point.

Not legal advice.
