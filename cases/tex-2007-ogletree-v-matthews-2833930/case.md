# Ogletree v. Matthews

- Court: Supreme Court of Texas
- Docket: 06-0502 (262 S.W.3d 316)
- Decided: 30 November 2007
- CourtListener cluster: 2833930
- Duplicate cluster: 894924
- Blocks: `TxLaw.Rules.CP.CommonClaims` (CPRC §§ 74.351, 51.014(a)(9)) and
  `TxLaw.Rules.CP.AppellateJurisdiction` (CPRC § 51.014(a)(9))

## Facts (from the opinion)

John Matthews was admitted to Heart Hospital of Austin on 27 September 2002.
Dr. Ogletree, a urologist, catheterized him, allegedly negligently; he died on
7 October 2002. His family sued both, and timely served reports by a
radiologist (directed to Ogletree's care) and by nurses (directed mostly to the
hospital's staff). Ogletree objected in time and moved to dismiss. The hospital
did not object within 21 days but moved to dismiss anyway, saying reports with
no physician's opinion on causation were no reports. The trial court found the
radiologist's report deficient, denied Ogletree's motion and gave 30 days to
cure; it denied the hospital's motion, finding its objections waived. Both
appealed under § 51.014(a)(9). The court of appeals dismissed Ogletree's appeal
and affirmed as to the hospital.

## What the court decided

Affirmed. A denial coupled with an extension cannot be appealed when a report
was served; the hospital waived its objections.

> "Because the hospital did not object within the twenty-one day period, its
> objections were waived, and the trial court correctly denied its motion to
> dismiss."

Results checked:

1. Ogletree could not appeal the denial coupled with the extension.
2. The hospital's motion was correctly denied: objections waived.
3. Rejected: the hospital's view that its motion should have been granted.
4. The hospital's denial (no extension to it) was appealable.

## Formalization notes

- The filing, service and ruling days are not stated. Stand-ins: filed
  5 January 2004 (after the 2003 amendments, within two years of the death),
  reports served 1 March 2004, hospital's motion 1 June 2004, ruling 1 August
  2004. What matters is that the reports were served within 120 days and the
  hospital's complaint came more than 21 days after service.
- Whether a report was "served" for Ogletree is computed by the block from the
  radiologist's report (timely, opines the claim has merit, implicates him,
  `curableReports`) and fed to the appeal rule.
- The nurses' reports: authors `nurse`, not qualified on causation. The block
  therefore finds them inadequate, and the denial rests on waiver alone, as in
  the opinion.
- Whether the radiologist was qualified against a urologist was not decided on
  appeal and is not claimed.
- Not legal advice.
