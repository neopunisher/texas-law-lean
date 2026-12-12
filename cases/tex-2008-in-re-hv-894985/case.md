# In the Matter of H.V.

- Court: Supreme Court of Texas
- Decided: 11 April 2008
- Docket / cite: 252 S.W.3d 319
- CourtListener cluster: 894985

## Facts (from the opinion)

H.V., sixteen, bought a gun on 7 September 2003 and was later charged in
juvenile court over a classmate's death. The juvenile court suppressed a
statement and the gun; the State took an interlocutory appeal under Family Code
§ 56.03 and the court of appeals affirmed. No specific statute granted Supreme
Court jurisdiction, and there was no dissent relied on. The State alleged an
error of law requiring correction.

## What the court held

Juvenile cases go to the Supreme Court as civil cases generally. The "important
error" ground does not reach most interlocutory appeals, so jurisdiction
required a conflict. For cases filed after 2003, inconsistency that should be
clarified is enough, and there was such a conflict with other courts of appeals.

> "Accordingly, we have jurisdiction in this case if the court of appeals has held differently from a prior decision of another court of appeals"

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- The action was filed after the 7 September 2003 purchase; the order and filing days are stand-ins (the court of appeals decided in 2005).
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `inconsistent := true`, `wouldOverrule := false`: the court found only the broader, post-2003 kind of conflict.
- `importantError := true` records the State's alleged ground.
- The suppression order is not one of § 51.014(a), so `under51_014a` is empty. The merits (Miranda and Article 38.22) are not in this block.

Not legal advice.
