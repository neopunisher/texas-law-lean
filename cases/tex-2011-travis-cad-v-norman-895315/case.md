# Travis Central Appraisal District v. Norman

- Court: Supreme Court of Texas
- Decided: 29 April 2011
- CourtListener cluster: 895315
- Block: `TxLaw.Rules.CP.AppellateJurisdiction` (CPRC § 51.014(a)(8), Gov't
  Code § 22.225(b)(3))

## Facts (from the opinion)

Norman started work for the appraisal district in January 2006, was fired about
six months later after filing a workers' compensation claim, and sued for
retaliatory discharge under Labor Code ch. 451. The district, a political
subdivision, filed a plea to the jurisdiction urging that she had not exhausted
its grievance procedure. The trial court denied the plea; the district
appealed. The court of appeals affirmed (274 S.W.3d 902, 2008), rejecting the
exhaustion argument and an argument that immunity had not been waived.

## What the court decided

On the merits, the 2005 no-waiver provision of Labor Code § 504.053(e) means
chapter 504 no longer waives immunity for retaliatory discharge; judgment
reversed and case dismissed. On jurisdiction (note 1), the Court's review of
this interlocutory appeal is limited by § 22.225(b)(3), but it may decide
whether the court of appeals correctly applied its own jurisdiction.

> "Although this is an interlocutory appeal over which our jurisdiction is
> limited"

Results checked:

1. The denial of the plea was appealable by right, under § 51.014(a)(8).
2. The court of appeals' judgment on this interlocutory appeal was final under
   former § 22.225(b)(3).
3. The Supreme Court could nonetheless decide the court of appeals'
   jurisdiction.

## Formalization notes

- An appraisal district is taken as `specialDistrict`, a governmental unit.
- The plea's argument is exhaustion (`agencyFirst`).
- The dates the trial court signed the order (2007) and the suit was filed
  (late 2006) are stand-ins; only their falling between 1997 and September
  2017 matters.
- No dissent or conflict below is set: the opinion names none and treats its
  jurisdiction as limited.
- The merits (no waiver, by § 504.053(e)) are not claimed. The block's
  `waivesImmunity` takes as input whether the statute can be read to keep
  immunity, which is the question the court answered; claiming it would not be
  a test. Labor Code chs. 451 and 504 are not modelled.
