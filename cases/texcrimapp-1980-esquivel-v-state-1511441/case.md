# Esquivel v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 62779
- Decided: 9 January 1980 (595 S.W.2d 516)
- CourtListener cluster: 1511441
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder of a police officer on 8 June 1978; trial on the merits began
14 August 1978.

- Three veniremen had heard of the case from the media and said they had formed
  an opinion on guilt that would influence their verdict. The trial court
  excused them on its own motion.
- Venireperson Guidry said she would vote against capital punishment whatever
  the facts, could never assess death, and that the possible death sentence
  would interfere with her answers. The State's challenge was sustained.
- Venireperson Gil said she would require the State to prove a motive before
  she could convict. The State's challenge was sustained.

## What the court decided

Affirmed. The three were subject to challenge for cause (then art.
35.16(a)(9), a conclusion as to guilt) but not absolutely disqualified, so the
court should not have excused them on its own motion; no harm and no objection.
Guidry and Gil were properly excused.

> "A trial court should not on its own motion excuse a prospective juror for cause unless he is absolutely disqualified from serving on the jury."

Results checked:

1. The three veniremen with a conclusion on guilt were challengeable for cause.
2. They were not absolutely disqualified.
3. The State could challenge Guidry, and sustaining the challenge was upheld.

## Formalization notes

- Governing date: 14 August 1978, the day trial began.
- The claims use the undated `challengeable`: `challengeableOn` answers `none`
  before 26 August 1991, so the checker marks them stale. The grounds used
  (a conclusion on guilt, scruples against death) are the same in substance in
  the text the opinion quotes; the numbering differs ((a)(9) then, (a)(10) now).
- The three veniremen: `conclusion := {saysWillInfluence := true}`, source the
  default `hearsayOrReports` (media coverage).
- Guidry: `stances := [.neverDeath]`, capital trial in which the State sought
  death.
- Gil is not claimed. He would require the State to prove something that is
  not an element (motive), and the court upheld that challenge under art.
  35.16(b)(3). The block now has `Stance.requiresProofOfNonElement` for this;
  no claim has been added.
- The holding that the sua sponte excusals were harmless, and that error was
  not preserved, is not modelled.
