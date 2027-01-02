import TxLaw.Authority
import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 150.001–150.002: the certificate of merit

A suit for damages arising out of the professional services of an architect,
engineer, landscape architect or land surveyor must be filed with the affidavit
of a third-party professional, or be dismissed. Written from the official text
as downloaded (current through 2025), with the dates of S.B. 1928 (2019) and
H.B. 2007 (2023) from the enrolled bills.

**What is computed.** Whether a certificate is required ((a), (h), (i));
whether the affiant is qualified ((a)(1)–(3) and the last sentence of (b));
whether the affidavit came in time ((a), (c), with Gov't Code § 311.014(b) for a
last day on a weekend or legal holiday); and what a motion to dismiss must do
((e)).

**Readings taken** (no case answers them in this file).
* The "area of practice of the defendant" is the practice that goes with the
  defendant's license (*Zody v. Aran & Franklin*, Tex. Dec. 4, 2026).
* (b)'s last sentence names the practice of "architecture, engineering, or
  surveying" and not landscape architecture. It is read as written, so a
  landscape architect who affies must also practise one of the three
  (`CaseLaw.landscapeArchitect`).
* § 150.001 defines the practice of architecture and of engineering
  (by Occupations Code §§ 1051.001 and 1001.003) but not of surveying.
* (a)'s "third-party" is not defined; whether the affiant is one is a finding
  (`Affiant.thirdParty`).
* (c)'s "will expire" looks forward from the filing: limitations that had
  already run do not come within it.
* (c)'s 30 days are a period under Gov't Code § 311.014(b) (CPRC § 1.002).
  So, by choice, is the time as the court extends it
  (`CaseLaw.extendedDayOnAWeekend`). Also by choice, the 10-day window is not
  carried past a weekend or holiday (`CaseLaw.tenthDayOnAWeekend`).

**Not modelled.** Actions commenced before June 10, 2019, under the earlier
words of (a); arbitration procedure; whether (b)'s statement of each theory is
good enough (an input); (d) the time to answer; (f) the appeal; (g); whether an
affidavit already on file, or incorporated by reference, is filed "with the
complaint" (left undecided); whether a dismissal is with prejudice
(discretionary). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.CertificateOfMerit

open TxLaw.Authority

def cp150001 : Node :=
  { key := "CP-150.001", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 150.001"
    supplies := "Who is a licensed or registered professional (including a firm where one practices), what a complaint is, and where the practices of architecture and engineering are defined."
    source := "data/derived/text/CP.jsonl"
    words := "\"Licensed or registered professional\" means a licensed architect, licensed professional engineer, registered professional land surveyor, registered landscape architect, or any firm in which such licensed or registered professional practices"
    restsOn := ["OC-1001.003"]
    alsoRelies := ["Tex. Occ. Code § 1051.001"] }

def cp150002 : Node :=
  { key := "CP-150.002", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 150.002"
    supplies := "A claim arising out of professional services must be filed with a qualified third-party professional's affidavit, or be dismissed."
    source := "data/derived/text/CP.jsonl"
    words := "(1) is competent to testify; (2) holds the same professional license or registration as the defendant; and (3) practices in the area of practice of the defendant and offers testimony based on the person's:"
    restsOn := ["CP-150.001"] }

def oc1001003 : Node :=
  { key := "OC-1001.003", kind := .statute
    cite := "Tex. Occ. Code § 1001.003"
    supplies := "What the practice of engineering includes: among much else, design, analysis, and engineering for construction, alteration or repair of real property."
    source := "data/derived/text/OC.jsonl"
    words := "(7) engineering for construction, alteration, or repair of real property;" }

def in2210254 : Node :=
  { key := "IN-2210.254", kind := .statute
    cite := "Tex. Ins. Code § 2210.254"
    supplies := "A windstorm qualified inspector is a department appointment open to engineers and to people who are not engineers."
    source := "data/derived/text/IN.jsonl"
    words := "(a) For purposes of this chapter, a \"qualified inspector\" includes: (1) a person determined by the department to be qualified because of training or experience to perform building inspections; (2) a licensed professional engineer;" }

/-! ## Types -/

/-- The licenses and registrations (a) lists; `notListed` is any other. -/
inductive License where
  | architect | professionalEngineer | landscapeArchitect | landSurveyor | notListed
  deriving DecidableEq, Repr

/-- A practice a licensed person carries on. -/
inductive Practice where
  | architecture | engineering | surveying | landscapeArchitecture
  deriving DecidableEq, Repr

/-- The practice that goes with a license. -/
def License.practice : License → Option Practice
  | .architect => some .architecture
  | .professionalEngineer => some .engineering
  | .landSurveyor => some .surveying
  | .landscapeArchitect => some .landscapeArchitecture
  | .notListed => none

/-- The practices (b)'s last sentence names. -/
def Practice.namedInB : Practice → Bool
  | .landscapeArchitecture => false
  | _ => true

/-- An appointment or designation that is not a professional license or
registration, such as appointment as a windstorm qualified inspector. -/
inductive Designation where
  | windstormQualifiedInspector | other
  deriving DecidableEq, Repr

/-- The claim against the professional. -/
structure Claim where
  /-- The day the action was commenced. -/
  commenced : Day
  /-- A claim for damages, contribution or indemnification (§ 150.001(1-a)). -/
  forDamages : Bool := true
  /-- It arises out of the provision of professional services. -/
  professionalServices : Bool := true
  /-- The license that brings the defendant within the chapter: the
  defendant's own, or for a firm that of the professional who practises in it
  (§ 150.001(1-c)). -/
  defendant : License
  /-- Appointments or designations the defendant also holds. -/
  defendantDesignations : List Designation := []
  /-- (h): a suit for the payment of fees. -/
  forFees : Bool := false
  /-- (i): a third-party claim or cross-claim by a design-build firm, team or
  member, arising from a single-contract governmental design-build project. -/
  designBuildThirdParty : Bool := false
  deriving DecidableEq, Repr

/-- The person who signs. -/
structure Affiant where
  license : License
  /-- (b): "licensed or registered in this state". -/
  licensedInTexas : Bool
  /-- (a): "an affidavit of a third-party licensed architect, licensed
  professional engineer, registered landscape architect, or registered
  professional land surveyor". "Third-party" is not defined. -/
  thirdParty : Bool := true
  /-- (a)(1). -/
  competent : Bool
  /-- The practices the affiant is actively engaged in. -/
  activelyEngaged : List Practice
  /-- (a)(3): the testimony is offered on the affiant's knowledge, skill,
  experience, education, training and practice, and says how that practice
  supports it. -/
  testifiesFromPractice : Bool := true
  designations : List Designation := []
  deriving DecidableEq, Repr

structure Affidavit where
  affiant : Affiant
  /-- (b): it sets out, for each theory of recovery, the negligence, error or
  omission claimed and its factual basis. -/
  statesEachTheory : Bool
  deriving DecidableEq, Repr

/-- How the affidavit reached the court, seen from the pleading that is the
"complaint". -/
inductive FiledHow where
  | withComplaint
  /-- Already on file from earlier proceedings, not filed again. -/
  | onFileFromEarlier
  /-- Filed by supplement on a later day. -/
  | afterward (day : Day)
  | never
  deriving DecidableEq, Repr

structure Filing where
  complaintFiled : Day
  how : FiledHow
  /-- The day limitations would expire: the last day to file suit, after any
  extension of it (§ 16.072). -/
  limitationsExpires : Option Day := none
  /-- The claimant alleged that, for want of time, no affidavit could be prepared. -/
  allegedNoTime : Bool := false
  /-- The court, for good cause, extended the time through this day. -/
  extendedThrough : Option Day := none
  /-- Legal holidays (Gov't Code § 311.014(b)). -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-! ## The text, clause by clause -/

/-- (a), (h), (i): is a certificate required? (i) applies only to actions
commenced on or after September 1, 2023. -/
def required (c : Claim) : Bool :=
  c.forDamages && c.professionalServices && c.defendant != .notListed && !c.forFees &&
  !(c.designBuildThirdParty && decide (date 2023 9 1 ≤ c.commenced))

/-- (a)(2): "the same professional license or registration as the defendant". -/
def sameLicense (c : Claim) (a : Affiant) : Bool :=
  a.license == c.defendant && c.defendant != .notListed

/-- (a)(3): practises in the area of practice of the defendant and testifies
from it. -/
def practicesInArea (c : Claim) (a : Affiant) : Bool :=
  match c.defendant.practice with
  | some p => a.activelyEngaged.contains p && a.testifiesFromPractice
  | none => false

/-- (b), last sentence: licensed in Texas and actively engaged in the practice
of architecture, engineering or surveying. -/
def activeSentence (a : Affiant) : Bool :=
  a.licensedInTexas && a.activelyEngaged.any Practice.namedInB

/-- (a)(1)–(3) and (b): is the affiant a third party, and qualified against
this defendant? -/
def qualified (c : Claim) (a : Affiant) : Bool :=
  a.thirdParty && a.competent && sameLicense c a && practicesInArea c a && activeSentence a

/-- (c): "the period of limitation will expire within 10 days of the date of
filing", and the claimant has alleged that for that reason no affidavit could be
prepared. Limitations that ran before the filing are not about to expire. **A
choice:** the 10th day is not moved off a weekend or holiday; see
`CaseLaw.tenthDayOnAWeekend`. -/
def exceptionApplies (f : Filing) : Bool :=
  f.allegedNoTime && f.limitationsExpires.any fun l =>
    decide (f.complaintFiled.n ≤ l.n) && decide (l.n ≤ f.complaintFiled.n + 10)

/-- Gov't Code § 311.014(b): a period whose last day is a Saturday, Sunday or
legal holiday runs through the next day that is none of these. -/
def lastDay (f : Filing) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || f.holidays.contains x

/-- (a), (c): was the affidavit filed in time? `none`: undecided (an affidavit
merely already on file). **A choice:** the day a court extends the time through
moves off a weekend or holiday as the 30th day does; see
`CaseLaw.extendedDayOnAWeekend`. -/
def timely (f : Filing) : Option Bool :=
  match f.how with
  | .withComplaint => some true
  | .never => some false
  | .onFileFromEarlier => none
  | .afterward d =>
      some (exceptionApplies f &&
        (decide (d ≤ lastDay f (f.complaintFiled.plus 30)) ||
          f.extendedThrough.any fun e => decide (d ≤ lastDay f e)))

/-- What a motion to dismiss under (e) must do. -/
inductive Result where
  /-- No certificate is required. -/
  | notRequired
  /-- The action is older than the words read here. -/
  | earlierText
  | survives
  /-- (e): "shall result in dismissal of the complaint against the defendant". -/
  | mustDismiss
  /-- It turns on a question not decided. -/
  | undecided
  deriving DecidableEq, Repr

/-- One affidavit tested. -/
def test (c : Claim) (d : Affidavit) (f : Filing) : Result :=
  if decide (c.commenced < date 2019 6 10) then .earlierText
  else if !required c then .notRequired
  else if !(qualified c d.affiant && d.statesEachTheory) then .mustDismiss
  else match timely f with
    | some true => .survives
    | some false => .mustDismiss
    | none => .undecided

/-- A motion against a pleading with the affidavits offered: one good one is
enough. With none offered the pleading fails. -/
def motion (c : Claim) (offered : List (Affidavit × Filing)) : Result :=
  if decide (c.commenced < date 2019 6 10) then .earlierText
  else if !required c then .notRequired
  else if offered.any fun p => test c p.1 p.2 == .survives then .survives
  else if offered.any fun p => test c p.1 p.2 == .undecided then .undecided
  else .mustDismiss

/-! ## Statements -/

def cites : List (Code × String) :=
  [(.CP, "150.001"), (.CP, "150.002"), (.CP, "1.002"), (.CP, "16.072"), (.GV, "311.014"),
   (.OC, "1001.003"), (.OC, "1051.001"), (.IN, "2210.254")]

#guard citesExist cites

/-- The amendments of 2019 and 2023 to § 150.002 are accounted for by the
commencement date in `Claim`. -/
def versioned : List (Code × String) := [(.CP, "150.001"), (.CP, "150.002")]

/-- With no affidavit at all, a required certificate means dismissal. -/
theorem none_offered (c : Claim) (h : required c = true) (hd : ¬ c.commenced < date 2019 6 10) :
    motion c [] = .mustDismiss := by
  simp [motion, h, hd]

/-- One affidavit that survives saves the pleading, whatever the others are. -/
theorem one_is_enough (c : Claim) (l : List (Affidavit × Filing)) (p : Affidavit × Filing)
    (hp : p ∈ l) (h : test c p.1 p.2 = .survives) : motion c l = .survives := by
  have hr : ¬ c.commenced < date 2019 6 10 := by
    intro hc; simp [test, hc] at h
  have hq : required c = true := by
    cases hq : required c
    · simp [test, hr, hq] at h
    · rfl
  have ha : (l.any fun p => test c p.1 p.2 == .survives) = true :=
    List.any_eq_true.mpr ⟨p, hp, by simp [h]⟩
  simp [motion, hr, hq, ha]

/-- Against an engineer or engineering firm only an engineer will do. -/
theorem engineer_needed (c : Claim) (a : Affiant) (hc : c.defendant = .professionalEngineer)
    (h : qualified c a = true) : a.license = .professionalEngineer := by
  simp only [qualified, sameLicense, Bool.and_eq_true] at h
  have := h.1.1.2.1
  rw [hc] at this
  simpa using this

/-- Holding the license is not enough: the affiant must be doing the work. -/
theorem license_alone_fails (c : Claim) (a : Affiant) (h : a.activelyEngaged = []) :
    qualified c a = false := by
  have : activeSentence a = false := by simp [activeSentence, h]
  simp [qualified, this]

/-- The literal reading of (b): a landscape architect who practises only
landscape architecture cannot give the certificate, even against a landscape
architect. -/
theorem landscape_gap (c : Claim) (a : Affiant)
    (h : a.activelyEngaged = [.landscapeArchitecture]) : qualified c a = false := by
  have : activeSentence a = false := by simp [activeSentence, h, Practice.namedInB]
  simp [qualified, this]

/-- An affiant who is not a third party does not qualify, whatever else is true. -/
theorem third_party_needed (c : Claim) (a : Affiant) (h : a.thirdParty = false) :
    qualified c a = false := by
  simp [qualified, h]

/-- Limitations that ran before the filing do not bring (c) into play. -/
theorem expired_no_exception (f : Filing) (l : Day) (hl : f.limitationsExpires = some l)
    (h : l.n < f.complaintFiled.n) : exceptionApplies f = false := by
  have : ¬ f.complaintFiled.n ≤ l.n := by omega
  simp [exceptionApplies, hl, this]

/-! ## Worked examples -/

/-- A suit against an engineer. -/
def engineerSued : Claim := { commenced := date 2025 5 1, defendant := .professionalEngineer }

/-- An outside engineer's affidavit that states each theory. -/
def outsideEngineer : Affidavit :=
  { affiant := { license := .professionalEngineer, licensedInTexas := true, competent := true,
                 activelyEngaged := [.engineering] },
    statesEachTheory := true }

#guard test engineerSued outsideEngineer
  { complaintFiled := date 2025 5 1, how := .withComplaint } == .survives

-- The same affidavit fails if the affiant is found not to be a third party.
#guard test engineerSued
  { outsideEngineer with affiant := { outsideEngineer.affiant with thirdParty := false } }
  { complaintFiled := date 2025 5 1, how := .withComplaint } == .mustDismiss

/-- Filed Thursday 1 May 2025 with limitations running on the 8th; day 30 is
Saturday 31 May. -/
def supplemented (on : Day) : Filing :=
  { complaintFiled := date 2025 5 1, how := .afterward on,
    limitationsExpires := some (date 2025 5 8), allegedNoTime := true }

-- Monday 2 June is in time, Tuesday the 3rd is not, unless the 2nd is a holiday.
#guard test engineerSued outsideEngineer (supplemented (date 2025 6 2)) == .survives
#guard test engineerSued outsideEngineer (supplemented (date 2025 6 3)) == .mustDismiss
#guard test engineerSued outsideEngineer
  { supplemented (date 2025 6 3) with holidays := [date 2025 6 2] } == .survives

-- An extension through Saturday 14 June reaches Monday the 16th.
#guard timely { supplemented (date 2025 6 16) with extendedThrough := some (date 2025 6 14) }
  == some true

-- Limitations that expire on the day of filing, or 10 days on, come within (c);
-- the 11th day, or a day already past, does not.
#guard exceptionApplies { supplemented (date 2025 5 20) with limitationsExpires := some (date 2025 5 1) }
#guard exceptionApplies { supplemented (date 2025 5 20) with limitationsExpires := some (date 2025 5 11) }
#guard !exceptionApplies { supplemented (date 2025 5 20) with limitationsExpires := some (date 2025 5 12) }
#guard test engineerSued outsideEngineer
  { supplemented (date 2025 5 20) with limitationsExpires := some (date 2025 3 1) } == .mustDismiss

/-! ## Questions for case law -/

namespace CaseLaw

def landscapeArchitect : OpenQuestion where
  sections := [(.CP, "150.002")]
  question := "§ 150.002(b) requires the affiant to be actively engaged in architecture, \
    engineering, or surveying. Can a landscape architect who practises only landscape \
    architecture give the certificate against a landscape architect?"
  assumed := "No: the sentence is read as written."

theorem landscapeArchitect_settled : Settled landscapeArchitect := sorry

/-- `exceptionApplies`. -/
def tenthDayOnAWeekend : OpenQuestion where
  sections := [(.CP, "150.002"), (.GV, "311.014")]
  question := "§ 150.002(c) reaches a case where limitations will expire within 10 days of \
    filing. If the 10th day is a weekend or legal holiday and limitations expires on the next \
    business day, does Gov't Code § 311.014(b) bring the case within the exception?"
  assumed := "No: the 10 days are counted as they fall."

theorem tenthDayOnAWeekend_settled : Settled tenthDayOnAWeekend := sorry

/-- `timely`. -/
def extendedDayOnAWeekend : OpenQuestion where
  sections := [(.CP, "150.002"), (.GV, "311.014")]
  question := "If the day through which a court extends the time under § 150.002(c) is a \
    weekend or legal holiday, is an affidavit filed on the next business day in time?"
  assumed := "Yes: the time as extended is a period under Gov't Code § 311.014(b)."

def extendedDayOnAWeekend_statute : StatuteAnswer extendedDayOnAWeekend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes, filing on the next business day is in time. The time as extended under CPRC § \
    150.002(c) is still a period under a code section, and CPRC § 1.002 applies ch. 311. 'Any \
    period' covers it. Tex. R. Civ. P. 4 reaches the same result for court-ordered periods."
  changed := false

end CaseLaw

end TxLaw.Rules.CP.CertificateOfMerit
