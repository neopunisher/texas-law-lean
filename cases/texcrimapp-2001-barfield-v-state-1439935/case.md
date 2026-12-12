# Barfield v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 1303-99
- Decided: 19 December 2001 (63 S.W.3d 446)
- CourtListener cluster: 1439935
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.07, § 2(a))

## Facts (from the opinion)

Barfield was indicted in district court for felony DWI, alleging two prior DWI
convictions, and as a habitual felony offender. He waived a jury and pleaded not
guilty. The judge heard the evidence on the instant DWI, found him guilty, and
only then heard the State's documentary proof of the prior convictions.

## What the court decided

The Fourteenth Court of Appeals looked only at the evidence introduced before
the finding of guilt and held felony DWI unproved. The Court of Criminal Appeals
reversed and affirmed the district court: a bench trial on a plea of not guilty
is not bifurcated under art. 37.07, § 2(a), so the later evidence counts.

> "The court of appeals erred to limit its consideration of the evidence to that which was introduced at the “guilt” stage of this non-jury trial."

Results checked:

1. The trial was not a bifurcated trial under art. 37.07, § 2(a).
2. The same trial before a jury would have been.

## Formalization notes

- `bifurcated justiceOrMunicipalMisdemeanor juryTrial pleaNotGuilty` with
  `false false true`: felony in district court, jury waived, plea of not guilty.
- The second claim is the court's statement that the statute applies to pleas of
  not guilty before a jury, on these facts with a jury.
- The governing date is the trial, not given in the opinion (before the 1999
  decision of the court of appeals); 1 January 1998 stands in.
- Both claims are reported stale: art. 37.07 was amended in 1999 and 2001 and
  `bifurcated` has no dated form. The words of § 2(a) the opinion quotes ("tried
  before a jury on a plea of not guilty") are the words the block reads, so the
  amendments do not appear to matter here. Stale is not a finding.
- Not modelled: what evidence a reviewing court considers. The felony grade and
  the habitual enhancement turned on proof, not on a dispute the grading blocks
  compute, so no grade is claimed.
