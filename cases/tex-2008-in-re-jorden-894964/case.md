# In re Jorden

- Court: Supreme Court of Texas
- Citation: 249 S.W.3d 416 (Tex. 2008); No. 06-0369
- Date: 28 March 2008
- CourtListener cluster: 894964

## Facts (from the opinion)

- A son filed a Rule 202 petition to depose two doctors, their practice and a
  hospital before suing them over his mother's death. The trial court refused
  leave; the Twelfth Court of Appeals reversed.
- The doctors sought mandamus in the Supreme Court. Courts of appeals were
  split on whether such depositions are allowed before an expert report.

## What the court held (the part checked)

The split did not give the Court conflicts jurisdiction by petition for review:
a presuit deposition order sought from an anticipated defendant is neither
final nor appealable. Mandamus was available, and was granted.

> "This split alone does not invoke our conflicts jurisdiction, as that is generally limited to cases brought"

Results checked:

1. The deposition order is not appealable by right under § 51.014(a).
2. The conflict between courts of appeals does not give § 22.001(a)(2)
   jurisdiction, because the case was not brought to the court of appeals from
   an appealable judgment.

## Formalization notes

- Block: `CP.AppellateJurisdiction`.
- The day the trial court signed its order and the day the petition was filed
  are not in the opinion; 1 June 2005 and 1 May 2005 are placeholders. Any days
  from 1 September 2003 to 31 August 2017 give the same results.
- The order is `motion := .discovery`. In the review it is `interlocutory` (the
  court: neither final nor appealable), under no subdivision of § 51.014(a),
  with no dissent and a real conflict between courts of appeals (stated as a
  split with opposite answers).
- Not modelled: mandamus, which is how the case was decided; § 74.351(s).

## Analysis

Claim 2 failed at first because `Review` had no field for former § 22.001(a)'s
condition that the case come "from appealable judgment of the trial courts". The
block now has `appealableOrder`, set to false here on the court's statement that
the order is "neither final nor appealable". The claim therefore rests on that
one fact; the block does not work it out from the order.
