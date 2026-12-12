# Spillman v. State

- Court: Court of Criminal Appeals of Texas (not designated for publication)
- Docket: PD-0695-20, PD-0696-20, PD-0697-20
- Decided: 30 March 2022
- CourtListener cluster: 6457312
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

At about 9:45 p.m. on 12 August 2016, Officer Carper stopped Spillman in Hunt
County; Officer Reeves came as backup. During a second search Carper took
Spillman's arm; Spillman tensed, raised a clenched fist, grabbed Carper and
pulled and jerked as Reeves pushed in. Carper felt pain and popping in his leg
and fell (a doctor later found a torn anterior cruciate ligament). Reeves threw
both men to the ground and scraped his elbow, drawing blood. The jury,
instructed on resisting arrest, convicted on two counts of assault of a public
servant, alleging that Spillman intentionally, knowingly or recklessly caused
bodily injury to each officer while he was lawfully discharging an official
duty. The State relied only on recklessness.

## What the court decided

Affirmed. A rational jury could find that Spillman acted recklessly and
voluntarily and was a but-for cause of both officers' injuries.

> "We find the evidence sufficient to uphold Appellant’s convictions for assault of a public"
> "servant." (the sentence breaks across a line in the text)

Results checked:

1. Assault of a public servant on Carper is a third-degree felony.
2. The same on Reeves.

## Formalization notes

- Governing date: the offense, 12 August 2016. § 22.01(b-2) (assault on a known
  peace officer, second degree) applies only from 1 September 2017, so the
  dated rule must give third degree; today's text would give second degree
  (recorded as an `example` in `Case.lean`).
- `injuryMens := reckless` is the finding the court upheld.
- `roles := [peaceOfficer]` (police officers, so public servants);
  `actorKnewRole`, `performingDuty`, `dutyLawful`: a traffic stop and search by
  police, not disputed in the opinion.
- Carper: `pain` and `impairment`. The torn ligament was not alleged as serious
  bodily injury, so none is entered. Reeves: `impairment` (the scrape).
- Not modelled: voluntary act (§ 6.01) and concurrent causation (§ 6.04), which
  were most of the dispute; the possession conviction; resisting arrest.

Not legal advice.
