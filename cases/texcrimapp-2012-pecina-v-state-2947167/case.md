# Pecina v. State

- Court: Court of Criminal Appeals of Texas (PD-1095-10)
- Decided: 25 January 2012
- CourtListener cluster: 2947167
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 15.17 and the right to counsel after magistration)

## Facts (from the opinion)

The same questioning as in the 2008 opinion (cluster 1488320). Detectives
brought a magistrate to appellant's hospital room. After his art. 15.17 rights
he said he wanted a court-appointed attorney and also wanted to talk to the
detectives waiting outside. They gave him Miranda warnings; he waived them
every time and never asked for a lawyer during the interview.

## What the court held

*Montejo v. Louisiana* (2009) overruled *Michigan v. Jackson*. A request to the
magistrate says nothing about counsel at a later interrogation. He never
invoked the right after the Miranda warnings, so the statements were
admissible. The court of appeals (on remand), which held he had invoked the
Fifth Amendment right at magistration, was reversed.

> "We hold that, because appellant never invoked his right to interrogation
> counsel after the police gave him Miranda warnings, the trial judge did not
> err in denying appellant’s motion to suppress."

Results checked:

1. The Sixth Amendment right attached at the magistration.
2. Police could approach him and use the statement.
3. (Rejected) The court of appeals' result that police could not.

## Formalization notes

- The day of questioning is not given; 1 January 2005 stands in (the appeal
  docket is from 2005).
- `sameOffense := true`, `suspectInitiated := false`: as in the 2008 case (the
  court did not revisit initiation; it held it no longer mattered).
- Art. 15.17 warnings quoted in the opinion's footnote 4 are not tested; no
  one complained they were short.

## Analysis

Results 2 and 3 failed at first because `policeMayApproach` keyed *Michigan v.
Jackson* to the day of questioning. It now takes the day of decision: *Pecina*
(2012) applied *Montejo* to questioning from years before it, in a case still on
appeal, while the 2008 opinion, decided before *Montejo*, applied the bar
(cluster 1488320).

Not legal advice.
