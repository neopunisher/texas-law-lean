import TxLaw.Authority

/-!
# Tex. R. Civ. P. 199.1(c) and 203.6(a): non-stenographic depositions

Any party may have an oral deposition recorded other than stenographically; the
recording, or a transcript of it, is usable like a stenographic deposition
unless the court, for good cause, requires a certified court reporter's
transcript first.

What good cause is stays with the court. The one thing said about it here comes
from *In re Hughey*, No. 25-0463 (Tex. Dec. 4, 2026): that a technological
service or other non-stenographic method made the transcript is not by itself
good cause; unreliability of the method or of the transcript has to be shown.
That gloss is carried by the decision's node in `cases/`, and `goodCause`
implements it. `goodCause` also leaves room for some other good cause, which the
rule's words allow; the opinion says the objector "must demonstrate"
unreliability, read here as speaking to challenges to how a transcript was
made.
-/

namespace TxLaw.CourtRules.DepositionRecording

open TxLaw.Authority

def r199_1c : Node :=
  { key := "TRCP-199.1", kind := .courtRule
    cite := "Tex. R. Civ. P. 199.1(c)"
    supplies := "Any party may record an oral deposition by other than stenographic means and must assure that the recording is intelligible, accurate and trustworthy."
    source := "data/derived/court-rules-text/TRCP.txt"
    words := "Any party may cause a deposition upon oral examination to be recorded by other than stenographic means, including videotape recording. The party requesting the non-stenographic recording will be responsible for obtaining a person authorized by law to administer the oath and for assuring that the recording will be intelligible, accurate, and trustworthy." }

def r203_6a : Node :=
  { key := "TRCP-203.6", kind := .courtRule
    cite := "Tex. R. Civ. P. 203.6(a)"
    supplies := "A non-stenographic recording or transcript is usable like a stenographic deposition unless the court for good cause requires a certified court reporter's transcript."
    source := "data/derived/court-rules-text/TRCP.txt"
    words := "may be used to the same extent as a deposition taken by stenographic means. However, the court, for good cause shown, may require that the party seeking to use a non-stenographic recording or written transcription first obtain a complete transcript of the deposition recording from a certified court reporter."
    restsOn := ["TRCP-199.1"] }

/-- A non-stenographic recording of an oral deposition. -/
structure Recording where
  /-- The requesting party provided a person authorized to give the oath. -/
  oathOfficerProvided : Bool := true
  /-- Notice was served at least five days before, stating the method. -/
  fiveDaysNotice : Bool := true

/-- Rule 199.1(c): the recording was properly taken. -/
def properlyNoticed (r : Recording) : Bool := r.oathOfficerProvided && r.fiveDaysNotice

/-- What an objector has put before the court about a non-stenographic
transcript. -/
structure Objection where
  /-- The method of transcription, or the transcript itself, has been shown to
  be unreliable or inaccurate. -/
  unreliabilityShown : Bool := false
  /-- The objector's point is that whoever or whatever made the transcript is
  not a certified shorthand reporter. It adds nothing by itself. -/
  notACertifiedReporter : Bool := false
  /-- Some other ground the court finds to be good cause. -/
  otherGoodCause : Bool := false

/-- Rule 203.6(a) good cause. -/
def goodCause (o : Objection) : Bool := o.unreliabilityShown || o.otherGoodCause

/-- The maker of the transcript not being a certified reporter is not good
cause. -/
theorem uncertified_alone_is_not_cause (b : Bool) :
    goodCause { notACertifiedReporter := b } = false := rfl

/-- Rule 203.6(a): whether the party may use the recording or its transcript. -/
def mayUse (courtRequiresCertified : Bool) (haveCertifiedTranscript : Bool) : Bool :=
  !courtRequiresCertified || haveCertifiedTranscript

/-- Whether an order conditioning or forbidding use is within the rule: it may
ask for a certified transcript, and only for good cause. -/
def orderWithinRule (forbidsOutright requiresCertified : Bool) (o : Objection) : Bool :=
  !forbidsOutright && (!requiresCertified || goodCause o)

/-- A blanket prohibition is never within the rule. -/
theorem no_blanket_ban (c : Bool) (o : Objection) : orderWithinRule true c o = false := rfl

end TxLaw.CourtRules.DepositionRecording
