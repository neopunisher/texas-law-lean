# Pecina v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 29 October 2008 (268 S.W.3d 564)
- CourtListener cluster: 1488320
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 15.17 and the right to counsel after magistration)

## Facts (from the opinion)

Police believed appellant had killed his wife and stabbed himself. With an
arrest warrant, detectives brought a magistrate to his hospital room. The
magistrate read him his art. 15.17 rights and asked whether he wanted a
court-appointed attorney; he said he did. She then asked whether he wanted to
speak to the detectives; he said yes. The detectives gave Miranda warnings,
which he waived, and he confessed.

## What the court held

The right to counsel attached at the arraignment, he invoked it, and he did not
initiate contact with the police, so the waiver was invalid (*Michigan v.
Jackson*). The court of appeals, which held he had reinitiated contact, was
reversed; remanded for harm analysis.

> "Therefore, he should not have been questioned without an attorney present."

Results checked:

1. The Sixth Amendment right attached at the magistration.
2. Police could not question him.
3. (Rejected) The court of appeals' result that the questioning was proper.

## Formalization notes

- The day of questioning is not given (the court of appeals docket is from
  2005). 1 January 2005 stands in; any day before 26 May 2009 gives the same
  result.
- `suspectInitiated := false`: the detectives brought the magistrate to him,
  and he spoke of talking only when she asked. That this "yes" is not
  initiation is also the court's legal ruling.
- `sameOffense := true`: arraigned on the warrant for his wife's murder and
  questioned about it.
- *Montejo v. Louisiana* (2009) later overruled the rule applied here; see
  `texcrimapp-2012-pecina-v-state-2947167`. Cluster 2939863 is a second copy of
  this opinion.
- Not legal advice.
