# Deaver v. Desai

- Court: Court of Appeals of Texas, Fourteenth District (Houston), No. 14-14-00683-CV
  (CourtListener files it under `tex`)
- Decided: 3 December 2015 (substitute opinion)
- CourtListener cluster: 4280526
- Blocks: `TxLaw.Rules.CP.CivilLimitations` (§§ 16.002(a), 16.003(a)),
  `TxLaw.Rules.CP.TcpaMotionTimeline` (§ 27.005)

## Facts (from the opinion)

Deaver ran a website attacking Riddhi Desai, who had represented his former
wife, and her daughter Shilpi. The website was last updated in August 2011 and
he swore it had not changed in three years. In 2011 a police officer called him
about Riddhi's complaint about the website. In 2014 the Desais sued for
defamation, intentional infliction of emotional distress and civil theft.
Deaver moved to dismiss under the TCPA and pleaded limitations. The trial court
denied the motion.

## What the court held

Reversed in part. Defamation (one year) and intentional infliction of emotional
distress (two years) were barred, and the Desais produced nothing against the
defense, so both had to be dismissed under § 27.005(d) even assuming a prima
facie case. The civil theft claim was not shown to relate to free speech.

> "the one-year limitation period would have ended in August of 2012 at the latest."

## Results checked

1. The defamation suit, filed in 2014, was out of time.
2. The emotional distress suit, filed in 2014, was out of time.
3. The one-year period ended in August 2012 at the latest.
4. Both claims must be dismissed under the TCPA even with a prima facie case.
5. Rejected: the trial court's denial of dismissal of those claims.

## Formalization notes

- Governing date: accrual. Defamation: the last update, taken at its latest,
  31 August 2011 (the Desais did not invoke the discovery rule). Emotional
  distress: the opinion says only "in 2011"; 31 December 2011 is used.
- The petition's filing day is not stated; 1 January 2014, the earliest day in
  2014 (cause number 2014-18950), is used. Both choices favour the Desais.
- Intentional infliction of emotional distress is entered as `personalInjury`
  (§ 16.003(a)); the block has no separate item. The court applied two years.
- For the TCPA step, `defenseAsMatterOfLaw` is computed from the limitations
  block (not within `lastDay`), not copied from the holding. `freeSpeech` is the
  court's step-one finding and `primaFacie := true` its assumption for argument.
- § 27.005(d) then read "establishes by a preponderance of the evidence each
  essential element of a valid defense"; the block reads the current words
  (amended 2019).
- The civil theft claim is not claimed: its result rests only on the step-one
  finding.
