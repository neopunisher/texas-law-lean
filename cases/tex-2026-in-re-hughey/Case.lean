import TxLaw.Cases.Harness
import TxLaw.Rules.GV.DepositionReporting
import TxLaw.CourtRules.DepositionRecording
import TxLaw.Precedent.Mandamus
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-hughey/case.md`, formalized. -/

namespace Cases.Tex2026InReHughey

open TxLaw.Rules.GV (DepositionReporting.Deposition)
open TxLaw.CourtRules

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-hughey", kind := .decision
    cite := "In re Hughey, No. 25-0463 (Tex. Dec. 4, 2026)"
    supplies := "Government Code § 154.101(f) governs who may report a deposition in shorthand, not who may transcribe a recording; objecting to a non-stenographic transcript requires showing it or its method unreliable."
    source := "data/raw/scotx/2026-12-04/txt/250463.txt"
    words := "the party objecting to a deposition transcript must demonstrate the unreliability of the transcription method or of the transcript itself."
    restsOn := ["GV-154.001", "GV-154.101", "Acts2023-ch861-10.010", "TRCP-199.1",
      "TRCP-203.6", "827_SW2d_833", "148_SW3d_124"] }

-- The deposition was taken after the 2023 amendment; its day is not given.
#date "the deposition of Ms. Redd" (date 2024 1 1)

/-! ### Was the deposition "reported"? -/

/-- Recorded on Zoom; Skribe's software made a transcript and a transcriptionist
who is not a certified shorthand reporter assisted (the opinion does not say how; it
is entered as typing from the recording). No one took shorthand. -/
def redd : GV.DepositionReporting.Deposition :=
  { methods := [.audiovisualRecording, .speechToText, .typedFromRecording] }

#rules redd

#claim "The deposition was not \"reported\"" : GV.DepositionReporting.reported redd = false
#claim "So § 154.101(f) does not bar its transcript" : GV.DepositionReporting.s101f redd = true
#rejected "Reddico and the trial court: the transcript did not comply with chapter 154" :
  GV.DepositionReporting.s101f redd = false

/-! ### Good cause under Rule 203.6(a) -/

/-- Reddico questioned neither the reliability nor the accuracy of the
transcript; it relied on who made it. -/
def objection : DepositionRecording.Objection := { notACertifiedReporter := true }

#rules objection

#claim "That the transcriber is not a certified reporter is not good cause" :
  DepositionRecording.goodCause objection = false
#rejected "The order quashing the notices and forbidding use of the Redd transcript" :
  DepositionRecording.orderWithinRule true false objection = true
#claim "Unreliability, if shown on remand, would be good cause" :
  DepositionRecording.goodCause { objection with unreliabilityShown := true } = true

/-! ### The writ -/

/-- Had Hughey complied and produced stenographic transcripts, the dispute would
have been moot and nothing left to appeal. -/
def lostByCompliance : Bool := true

def review : Mandamus.Facts :=
  { misappliedLaw := !DepositionRecording.orderWithinRule true false objection
      && GV.DepositionReporting.s101f redd
    benefitsOutweighDetriments := lostByCompliance }

#rules review

#claim "Mandamus is conditionally granted: vacate the order" :
  Mandamus.writIssues review = true
#rejected "Court of appeals: no mandamus" : Mandamus.writIssues review = false

end Cases.Tex2026InReHughey
