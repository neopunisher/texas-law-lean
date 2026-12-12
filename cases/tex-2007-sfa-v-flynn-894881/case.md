# Stephen F. Austin State University v. Flynn

- Court: Supreme Court of Texas
- Decided: 29 June 2007
- Docket / cite: 228 S.W.3d 653 (also CourtListener cluster 2834008, the same opinion)
- CourtListener cluster: 894881

## Facts (from the opinion)

Flynn, cycling on a trail across SFA's campus, was knocked down by water from a
sprinkler and sued under the Tort Claims Act. The trial court denied SFA's plea
to the jurisdiction and motion to dismiss; the court of appeals affirmed. The
suit was filed before the 2003 amendment redefining conflicts.

## What the court held

An interlocutory appeal is generally final in the court of appeals. The former
definition of conflict applied, and it was met: the court of appeals' reading of
the recreational use statute conflicted with *Guadalupe-Blanco River Authority
v. Pitonyak*. On the merits, the recreational use statute barred the claim.

> "An interlocutory appeal is generally final in the court of appeals."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Dates are stand-ins: the opinion says only that the case was filed before the 2003 legislation took effect; the court of appeals decided in 2004.
- The block does not decide whether two decisions conflict. The `conflict` flag is the court's comparison of the two holdings, described above, so the claims test only what the block computes around it: finality of the appeal, the exception to it, the path by which jurisdiction follows and the version of the standard picked by date.
- `wouldOverrule := true`: *Pitonyak* rejected treating a governmental unit as owner for the Tort Claims Act but not for the recreational use statute; the court below did the latter.
- Not modelled: the recreational use statute and the discretionary-powers exception (the merits).

Not legal advice.
