# Wasylina v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0519-07 (275 S.W.3d 908)
- Decided: 28 January 2009
- CourtListener cluster: 2942507 (cluster 2942504 is the dissent in the same case)
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Wasylina was indicted for manslaughter. Over his objection the jury was also
charged on criminally negligent homicide, and convicted him of that. The court
of appeals held the evidence legally insufficient and rendered an acquittal
because the record showed no evidence that he failed to perceive the risk of
death, only that he acted recklessly. The opinion states no facts of the death.

## What the court held

"We hold that proving the greater culpable mental state of recklessness
necessarily proves the lesser culpable mental state of criminal negligence, and
we therefore reverse the judgment of the court of appeals." Criminally
negligent homicide is a lesser-included offense of manslaughter. No opinion was
given on whether the evidence showed recklessness. Meyers, J., dissented.

Results checked:

1. Proof of recklessness is proof of criminal negligence.
2. One who consciously disregarded the risk acted with criminal negligence,
   though nothing shows he failed to perceive it.
3. Criminally negligent homicide is a lesser-included offense of manslaughter.
4. Rejected (court of appeals): recklessness does not prove criminal negligence.

## Formalization notes

- Governing date: the offense date is not stated; 1 January 2006 is a stand-in
  (the court of appeals decided the appeal in March 2007). None of the rules
  used is dated.
- `recklessMind` is the hypothetical reckless actor the holding speaks of, not a
  finding about Wasylina (the court did not decide that). `oughtToBeAware` is
  left false: that is the court of appeals' point.
- The two homicide offenses are written for art. 37.09 as differing only in the
  culpable mental state (§§ 19.04, 19.05: "causes the death of an individual").
- Not modelled: legal sufficiency review and the hypothetically correct jury
  charge.
- Not legal advice.
