# Van Independent School District v. McCarty

- Court: Supreme Court of Texas
- Decided: 27 May 2005
- Docket / cite: 165 S.W.3d 351
- CourtListener cluster: 894670

## Facts (from the opinion)

McCarty was fired on 2 August 2001 and sued the school district for retaliation
under Labor Code chapter 451. The district pleaded that he had not exhausted
administrative remedies (he missed a seven-day deadline to appeal to the board).
The trial court denied the plea; the court of appeals affirmed, holding the
district had waived its deadline by hearing evidence.

## What the court held

The Supreme Court generally lacks jurisdiction over a petition from an
interlocutory appeal, but the decision below conflicted with *Wilmer-Hutchins
ISD v. Sullivan*, which held that exhaustion cannot be excused by estoppel. It
reversed. A dissent doubted the conflict.

> "the court of appeals' opinion conflicts with Wilmer-Hutchins, and we have jurisdiction to correct that conflict."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Dates are stand-ins: McCarty sued after the board's November 2001 decision and the court of appeals decided in 2003.
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- Both flags are set (`wouldOverrule`, `inconsistent`). The court cites § 22.225(c) and (e); (e) is the 2003 inconsistency definition, although the suit was filed before September 2003 and the petition after it. The block reads (e) by the day the action was filed, so for this suit it needs `wouldOverrule`. See `cases/tex-2007-farmers-group-v-lubin-894855/case.md` on which day the 2003 amendments key on.
- `agencyFirst := true` records the exhaustion ground of the plea.
- Not modelled: whether the district waived its deadline.

Not legal advice.
