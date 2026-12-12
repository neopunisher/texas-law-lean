import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Water Code §§ 36.251, 36.412, 36.413, 36.416, 36.4165, 36.418: when a
groundwater district's permit decision is final, and when suit may be filed

A district board's decision on a permit application may be appealed to court
only after it is final, and not later than the 60th day after that. When the
State Office of Administrative Hearings (SOAH) heard the contested case,
§ 36.416(a) says "the hearing shall be conducted as provided by" Subchapters
C, D and F of the Administrative Procedure Act (Gov't Code ch. 2001). Those
subchapters have their own, shorter, rehearing deadline (§ 2001.146(c): 55
days from the decision, against the Water Code's 91 days from the request).

How far "the hearing" reaches is an argument of each rule here (`ApaReach`).
The Supreme Court of Texas took the narrow reading on 4 December 2026
(*Lower Colorado River Authority v. Lost Pines GCD*, No. 24-0958; see
`cases/tex-2026-lcra-v-lost-pines-gcd`). The broad one is what the Austin court
of appeals had followed.

H.B. 1971 (2023) amended § 36.412(a)-(b), added § 36.412(a-1), (b-1), (f) and
§ 36.4165(c)-(g); by its § 8 it reaches only applications submitted on or after
9 June 2023.

Not modelled: the request for findings and conclusions (§ 36.412(a-1), (b)),
when a request for rehearing is on time (taken as a fact), the 45-day
scheduling rule of § 36.412(d), the 180-day decision deadline and deemed
adoption of the proposal for decision in § 36.4165(d), (f)-(g), APA extensions
under § 2001.146(e), and whether an amended petition cures a petition filed too
early.
-/

namespace TxLaw.Rules.WA.GroundwaterPermitFinality

open TxLaw.Rules TxLaw.Authority

/-! ## Authorities -/

def s36_251 : Node :=
  { key := "WA-36.251", kind := .statute, cite := "Tex. Water Code § 36.251(c)"
    supplies := "Suit against a district may be filed only after all administrative appeals to the district are final."
    source := "data/derived/text/WA.jsonl"
    words := "The suit may only be filed after all administrative appeals to the district are final." }

def s36_412 : Node :=
  { key := "WA-36.412", kind := .statute, cite := "Tex. Water Code § 36.412(e)"
    supplies := "A request for rehearing is denied if the board neither grants nor denies it before the 91st day after it is submitted."
    source := "data/derived/text/WA.jsonl"
    words := "The failure of the board to grant or deny a request for rehearing before the 91st day after the date the request is submitted is a denial of the request." }

def s36_413 : Node :=
  { key := "WA-36.413", kind := .statute, cite := "Tex. Water Code § 36.413"
    supplies := "When a permit decision becomes final, the 60-day limit on suit after that, and no suit without a timely request for rehearing."
    source := "data/derived/text/WA.jsonl"
    words := "file a suit against the district under Section 36.251 to appeal a decision on a permit or permit amendment application not later than the 60th day after the date on which the decision becomes final."
    restsOn := ["WA-36.251", "WA-36.412"] }

def s36_416 : Node :=
  { key := "WA-36.416", kind := .statute, cite := "Tex. Water Code § 36.416(a)"
    supplies := "A hearing that SOAH conducts for a district is conducted as provided by APA subchapters C, D and F."
    source := "data/derived/text/WA.jsonl"
    words := "If a district contracts with the State Office of Administrative Hearings to conduct a hearing, the hearing shall be conducted as provided by Subchapters C, D, and F, Chapter 2001, Government Code." }

def s36_4165 : Node :=
  { key := "WA-36.4165", kind := .statute, cite := "Tex. Water Code § 36.4165"
    supplies := "After a SOAH hearing the district's board, not SOAH, makes the final decision."
    source := "data/derived/text/WA.jsonl"
    words := "the board has the authority to make a final decision on consideration of a proposal for decision issued by an administrative law judge."
    restsOn := ["WA-36.416"] }

def s36_418 : Node :=
  { key := "WA-36.418", kind := .statute, cite := "Tex. Water Code § 36.418(b)"
    supplies := "Except as §§ 36.416, 36.4165 and 36.418 provide, the APA does not apply to a hearing under the subchapter."
    source := "data/derived/text/WA.jsonl"
    words := "Chapter 2001, Government Code, does not apply to a hearing under this subchapter." }

def gv2001_146 : Node :=
  { key := "GV-2001.146", kind := .statute, cite := "Tex. Gov't Code § 2001.146(c)"
    supplies := "Under the APA a motion for rehearing is overruled by operation of law at 55 days from the decision."
    source := "data/derived/text/GV.jsonl"
    words := "A state agency shall act on a motion for rehearing not later than the 55th day after the date the decision or order that is the subject of the motion is signed" }

/-! ## Which statute governs which stage -/

inductive Stage where
  | soahHearing
  | boardDecision
  | motionForRehearing
  deriving DecidableEq, Repr

/-- What "the hearing" in § 36.416(a) takes in. -/
inductive ApaReach where
  /-- Only the hearing SOAH conducts, which ends with the proposal for decision. -/
  | theHearingOnly
  /-- The hearing and everything that follows it, rehearing included. -/
  | wholeProceeding
  deriving DecidableEq, Repr

/-- §§ 36.416(a), 36.418(b): the APA governs the stage. -/
def apaGoverns (soahContracted : Bool) (s : Stage) (r : ApaReach) : Bool :=
  soahContracted && (s == .soahHearing || r == .wholeProceeding)

/-! ## The decision and its rehearing -/

/-- The board's answer to a request for rehearing. -/
structure BoardAct where
  day : Day
  granted : Bool
  deriving DecidableEq, Repr

structure Decision where
  /-- § 36.416(a): the district contracted with SOAH for the hearing. -/
  soahContracted : Bool := false
  /-- When the permit application was submitted (decides whether H.B. 1971 (2023)
  applies). -/
  applicationSubmitted : Day
  /-- The date of the board's decision. -/
  signed : Day
  /-- § 36.413(a)(1): the last day on which a request for rehearing could be
  filed. Read only if none was filed. -/
  filingPeriodEnds : Day
  /-- The day a request for rehearing was filed on time, if one was. -/
  requestFiled : Option Day := none
  /-- The board's grant or denial, if it made one. -/
  boardActed : Option BoardAct := none
  /-- § 36.413(a)(2)(B): the written decision rendered after rehearing. -/
  renderedAfterRehearing : Option Day := none
  deriving DecidableEq, Repr

/-- The day the request is denied without any act of the board. Water Code
§ 36.412(e): the 91st day after submission. APA § 2001.146(c): the 55th day
after the decision. -/
def denialByLawDay (d : Decision) (r : ApaReach) : Option Nat :=
  d.requestFiled.map fun f =>
    if apaGoverns d.soahContracted .motionForRehearing r then d.signed.n + 55 else f.n + 91

/-- The board's grant or denial came in time to count: "before the 91st day"
under the Water Code, "not later than the 55th day" under the APA. -/
def actionInTime (d : Decision) (r : ApaReach) : Bool :=
  match d.boardActed, d.requestFiled with
  | some a, some f =>
    if apaGoverns d.soahContracted .motionForRehearing r then a.day.n ≤ d.signed.n + 55
    else a.day.n < f.n + 91
  | _, _ => false

/-- § 36.413(a): the day the decision is final; `none` while rehearing has been
granted and no decision rendered. -/
def finalOn (d : Decision) (r : ApaReach) : Option Nat :=
  match d.requestFiled with
  | none => some d.filingPeriodEnds.n
  | some _ =>
    match d.boardActed, actionInTime d r with
    | some a, true => if a.granted then d.renderedAfterRehearing.map (·.n) else some a.day.n
    | _, _ => denialByLawDay d r

inductive SuitTiming where
  /-- § 36.413(c): no suit if a request for rehearing was not filed on time,
  whether it was late or never filed. -/
  | barred
  /-- § 36.251(c): filed before the decision was final. -/
  | premature
  | timely
  /-- § 36.413(b): filed after the 60th day. -/
  | late
  deriving DecidableEq, Repr

/-- Where a petition filed on `filed` stands. -/
def suitTiming (d : Decision) (filed : Day) (r : ApaReach) : SuitTiming :=
  if d.requestFiled.isNone then .barred
  else match finalOn d r with
    | none => .premature
    | some f =>
      if filed.n < f then .premature else if filed.n ≤ f + 60 then .timely else .late

/-- § 36.4165(e), only for applications submitted on or after 9 June 2023: the
day by which a board that granted rehearing must decide again. -/
def rehearingDecisionDeadline (d : Decision) : Option Nat :=
  if (date 2023 6 9).n ≤ d.applicationSubmitted.n && (d.boardActed.map (·.granted)).getD false then
    some (d.signed.n + 90)
  else none

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.WA, "36.251"), (.WA, "36.412"), (.WA, "36.413"), (.WA, "36.416"), (.WA, "36.4165"),
   (.WA, "36.418"), (.GV, "2001.146")]

#guard citesExist cites

/-! ## Statements -/

/-- The SOAH hearing itself follows the APA on either reading. -/
theorem hearing_follows_apa (r : ApaReach) : apaGoverns true .soahHearing r = true := by
  cases r <;> rfl

/-- Without a SOAH contract the APA governs no stage (§ 36.418(b)). -/
theorem no_contract_no_apa (s : Stage) (r : ApaReach) : apaGoverns false s r = false := rfl

/-- On the narrow reading, a SOAH referral does not change the day computed
here: the decision is final on the same day as if the district's own examiner
had heard the case. This is so of the rules modelled; § 36.4165(d), (f)-(g),
for applications submitted on or after 9 June 2023, give referred cases a
deadline and a deemed final order of their own and are not modelled. -/
theorem referral_does_not_move_finality (d : Decision) :
    finalOn d .theHearingOnly = finalOn { d with soahContracted := false } .theHearingOnly := by
  simp [finalOn, actionInTime, denialByLawDay, apaGoverns]

/-- A petition filed before the day of finality is premature (§ 36.251(c)). -/
theorem early_filing_premature (d : Decision) (filed : Day) (r : ApaReach) (f : Nat)
    (hq : d.requestFiled.isNone = false) (hf : finalOn d r = some f) (h : filed.n < f) :
    suitTiming d filed r = .premature := by
  simp [suitTiming, hq, hf, h]

/-- § 36.413(c): without a timely request for rehearing there is no suit,
although the decision is final (§ 36.413(a)(1)). -/
theorem no_request_no_suit (d : Decision) (filed : Day) (r : ApaReach)
    (h : d.requestFiled = none) : suitTiming d filed r = .barred := by
  simp [suitTiming, h]

/-- The § 36.4165(e) deadline does not exist for an application submitted before
H.B. 1971 took effect. -/
theorem former_law_has_no_rehearing_deadline (d : Decision)
    (h : d.applicationSubmitted.n < (date 2023 6 9).n) : rehearingDecisionDeadline d = none := by
  have : ¬ (date 2023 6 9).n ≤ d.applicationSubmitted.n := by omega
  simp [rehearingDecisionDeadline, this]

/-- The two readings part ways: a grant on day 93 after the decision, on a
request filed on day 21, counts under the Water Code and is a nullity under the
APA. -/
example :
    let d : Decision :=
      { soahContracted := true, applicationSubmitted := date 2020 1 1, signed := date 2021 11 15,
        filingPeriodEnds := date 2021 12 6, requestFiled := some (date 2021 12 6),
        boardActed := some ⟨date 2022 2 16, true⟩ }
    actionInTime d .theHearingOnly = true ∧ actionInTime d .wholeProceeding = false ∧
      finalOn d .theHearingOnly = none := by decide

/-! ## Left open -/

namespace CaseLaw

/-- `finalOn`; the District argued for a second request for rehearing and the
Supreme Court remanded without deciding (No. 24-0958, Dec. 4, 2026). -/
def secondRequestForRehearing : OpenQuestion where
  sections := [(.WA, "36.412"), (.WA, "36.413")]
  question := "Is a written decision rendered after rehearing final when rendered, under \
    § 36.413(a)(2)(B), or must a party file a further request for rehearing before suing?"
  assumed := "Final when rendered (`finalOn` takes `renderedAfterRehearing`)."

theorem secondRequestForRehearing_settled : Settled secondRequestForRehearing := sorry

end CaseLaw

end TxLaw.Rules.WA.GroundwaterPermitFinality
