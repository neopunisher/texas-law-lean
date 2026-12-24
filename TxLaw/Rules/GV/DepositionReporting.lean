import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Government Code §§ 154.001(a)(5), 154.101(f), 154.112, 154.114: who must report a deposition

Written from the official text, current through 2025.

**Modelled.** § 154.001(a)(5): what "shorthand reporting" is. § 154.101(f):
"all depositions conducted in this state must be reported by a certified
shorthand reporter", except as § 154.112 and Civ. Prac. & Rem. Code § 20.001
provide. A deposition conducted elsewhere is outside (f). § 154.112(b): an
uncertified person may report an oral deposition on an affidavit or stipulation
that no certified reporter is available. § 154.114: the chapter does not apply
to a party, a party's attorney, or their full-time employees.

**Two readings.** Read alone, (f) requires a certified reporter at every
deposition, recorded or not (`s101f_readAlone`). The 2023 act that changed
"recorded" to "reported" also directs that its article be construed to be
consistent with Tex. R. Civ. P. 199.1(c) and 203.6(a) (Act of May 28, 2023,
88th Leg., R.S., ch. 861, §§ 10.008, 10.010), which allow non-stenographic
recording and transcripts. The Supreme Court of Texas held on 4 December 2026
(*In re Hughey*, No. 25-0463) that (f) therefore governs only depositions that
are "reported", that is, taken down in shorthand (`s101f`).

Not modelled: § 154.112(a) and (d)–(h) (temporary employment, filing and
penalties), or (c), which takes a deposition taken outside this state for use
here out of § 154.112 (it changes no result, since (f) does not reach that
deposition); which persons § 20.001 lets take a deposition on written questions.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.DepositionReporting

open TxLaw.Rules TxLaw.Authority

/-- A way of taking down or capturing what is said at a deposition. -/
inductive Method where
  | writtenShorthand
  | machineShorthand
  | oralStenography
  /-- A video or audio recording. -/
  | audiovisualRecording
  /-- Software turning a recording into text. -/
  | speechToText
  /-- A person typing from a recording, without shorthand. -/
  | typedFromRecording
  deriving DecidableEq, Repr

/-- § 154.001(a)(5): the verbatim record is made in written symbols in
shorthand, machine shorthand or oral stenography. -/
def isShorthand : Method → Bool
  | .writtenShorthand | .machineShorthand | .oralStenography => true
  | _ => false

structure Deposition where
  /-- Every method used to record or transcribe it. -/
  methods : List Method
  /-- "conducted in this state" (§ 154.101(f)). -/
  conductedInThisState : Bool := true
  /-- The person taking it down is a certified shorthand reporter. -/
  certifiedReporter : Bool := false
  /-- That person is a party, a party's attorney, or a full-time employee of
  either (§ 154.114). -/
  partyAttorneyOrStaff : Bool := false
  /-- A deposition on written questions taken as Civ. Prac. & Rem. Code
  § 20.001 provides. -/
  writtenQuestionsUnder20001 : Bool := false
  /-- An affidavit delivered, or a stipulation on the record, that no certified
  reporter is available (§ 154.112(b)). -/
  unavailabilityShown : Bool := false

/-- The deposition is "reported": someone made a shorthand transcription. -/
def reported (d : Deposition) : Bool := d.methods.any isShorthand

/-- The exceptions to subsection (f). -/
def excepted (d : Deposition) : Bool :=
  d.partyAttorneyOrStaff || d.writtenQuestionsUnder20001 || d.unavailabilityShown

/-- § 154.101(f) read in isolation: whether the deposition satisfies it. -/
def s101f_readAlone (d : Deposition) : Bool :=
  excepted d || !d.conductedInThisState || (reported d && d.certifiedReporter)

/-- § 154.101(f) as construed: a deposition that is not reported, or not
conducted in this state, is outside it. -/
def s101f (d : Deposition) : Bool :=
  excepted d || !d.conductedInThisState || !reported d || d.certifiedReporter

/-- A deposition taken down without shorthand complies, whoever takes it down
and whatever makes the transcript. -/
theorem no_shorthand_no_bar (d : Deposition) (h : ∀ m ∈ d.methods, isShorthand m = false) :
    s101f d = true := by
  have : reported d = false := by
    simp only [reported, List.any_eq_false]
    intro m hm
    simp [h m hm]
  simp [s101f, this]

/-- Shorthand at a deposition conducted in this state still needs a certified
reporter or an exception. -/
theorem shorthand_needs_certificate (d : Deposition) (hs : d.conductedInThisState = true)
    (hr : reported d = true) (hc : d.certifiedReporter = false) (he : excepted d = false) :
    s101f d = false := by
  simp [s101f, hs, hr, hc, he]

/-- (f) does not reach a deposition conducted outside this state, on either reading. -/
theorem out_of_state_is_outside_f (d : Deposition) (h : d.conductedInThisState = false) :
    s101f d = true ∧ s101f_readAlone d = true := by
  simp [s101f, s101f_readAlone, h]

-- Taken in machine shorthand, outside Texas, by a reporter with no Texas certificate.
#guard s101f { methods := [.machineShorthand], conductedInThisState := false }
#guard s101f { methods := [.machineShorthand] } == false

/-- The readings differ on a video deposition. -/
theorem readings_differ :
    s101f { methods := [.audiovisualRecording] } = true ∧
    s101f_readAlone { methods := [.audiovisualRecording] } = false := by decide

def cites : List (Code × String) :=
  [(.GV, "154.001"), (.GV, "154.101"), (.GV, "154.112"), (.GV, "154.114"), (.CP, "20.001")]

#guard citesExist cites

def shorthandDefined : Node :=
  { key := "GV-154.001", kind := .statute
    cite := "Tex. Gov't Code § 154.001(a)(5)"
    supplies := "Shorthand reporting is making a verbatim record in shorthand, machine shorthand or oral stenography."
    source := "data/derived/text/GV.jsonl"
    words := "using written symbols in shorthand, machine shorthand, or oral stenography." }

def certifiedReporters : Node :=
  { key := "GV-154.101", kind := .statute
    cite := "Tex. Gov't Code § 154.101(f)"
    supplies := "As In re Hughey construes it: a deposition conducted in this state that is reported must be reported by a certified shorthand reporter, subject to the stated exceptions."
    source := "data/derived/text/GV.jsonl"
    words := "all depositions conducted in this state must be reported by a certified shorthand reporter."
    restsOn := ["GV-154.001"]
    alsoRelies := ["Tex. Gov't Code § 154.112", "Tex. Gov't Code § 154.114",
      "Tex. Civ. Prac. & Rem. Code § 20.001"] }

def construction2023 : Node :=
  { key := "Acts2023-ch861-10.010", kind := .statute
    cite := "Act of May 28, 2023, 88th Leg., R.S., ch. 861, § 10.010(a)"
    supplies := "The deposition article of the 2023 act is construed to be consistent with Tex. R. Civ. P. 199.1(c) and 203.6(a)."
    source := "data/raw/session-laws/88R/HB03474F.htm"
    words := "to be consistent with the procedures set forth in Rules 199.1(c) and" }

end TxLaw.Rules.GV.DepositionReporting
