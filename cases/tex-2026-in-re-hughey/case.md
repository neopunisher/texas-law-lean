# In re Hughey

- Court: Supreme Court of Texas (original proceeding, mandamus); Chief Justice
  Blacklock
- Docket: 25-0463
- Date: 4 December 2026 (argued 6 October 2026)
- Opinion: `data/raw/scotx/2026-12-04/txt/250463.txt`

## Facts

Hughey sued Reddico Construction for wrongful termination and noticed a
corporate representative's deposition to be recorded non-stenographically
through Skribe.ai. It was recorded on Zoom; a notary swore the witness. Skribe
made a transcript by speech-to-text with help from a transcriptionist who is not
a certified shorthand reporter. The witness reviewed, corrected and certified
it. Hughey noticed three more; Reddico moved to quash and to forbid use of the
transcript, relying mainly on Gov't Code § 154.101(f). Reddico did not question
the transcript's accuracy. The trial court granted the motion in full; the court
of appeals denied mandamus (735 S.W.3d 810).

## What the Court held

Mandamus conditionally granted. "Reported" in § 154.101(f) means taken down in
shorthand; the statute does not say who may transcribe a recording, and the 2023
Legislature directed that it be read consistently with Rules 199.1(c) and
203.6(a). The objector must show the method or transcript unreliable. Whether
Skribe is reliable was not decided. No adequate appeal: compliance would have
mooted the question.

## Formalization notes

- New block `GV.DepositionReporting` (§§ 154.001(a)(5), 154.101(f), 154.112(b),
  154.114); court rules `DepositionRecording` (Rules 199.1(c), 203.6(a)).
- The block keeps both readings of § 154.101(f): read alone, and as construed.
- Input: that compliance with the order would have mooted the dispute.
- The day of the deposition is not stated; 1 January 2024 stands for a day after
  the amendment took effect.
- The good-cause and order claims restate Hughey's holding as the block defines
  it: `goodCause` ignores who made the transcript, and `orderWithinRule` rejects
  any outright ban. What is unreliable is the court's judgment, an input.
- The opinion says the objector "must demonstrate" unreliability. `goodCause`
  also allows some other good cause, because Rule 203.6(a) says only "good
  cause" and the holding was about who or what made the transcript.

## Findings and doubts

- The opinion says Act of May 28, 2023, ch. 861, § 10.010 directs that Chapter
  154 "shall be construed to be consistent with" the two rules. The enrolled text
  (H.B. 3474, `data/raw/session-laws/88R/HB03474F.htm`) says "This article" --
  article 10, on deposition, transcription and interpretation services -- and
  adds "as of September 1, 2023". The article includes the amendment to
  § 154.101(f) (§ 10.008), so the direction still reaches the provision in
  question, but it is not a direction about chapter 154 as a whole.
- Part II.C paraphrases Rule 203.6(a) as letting the court require the
  deposition "to be taken by" a certified court reporter; the rule, and the
  opinion's own block quote, only let it require a certified reporter's
  transcript made from the recording. The block follows the rule.
- The opinion cites Rule 203.2 for the witness's opportunity to change the
  transcript without noting that Rule 203.1(c)(3) exempts non-stenographic
  recordings from presentation and signature.
