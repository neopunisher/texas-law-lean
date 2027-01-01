import TxLaw.Rules.Core

/-!
# Government Code §§ 411.081, 411.209, 551.071, 552.108, 614.021–614.023

Criminal history record information, exclusion of handgun license holders,
consultation with an attorney in a closed meeting, the law enforcement
exception to public disclosure, and complaints against officers. From the
official text as downloaded. A reading aid, not legal advice.

**Modelled.**
* § 411.081(a)–(c): the sources Subchapter F does not reach, and the two things
  it does not prohibit a criminal justice agency from doing (§ 411.082(3) says
  which agencies are one).
* § 411.209(a)–(j): when a state agency or political subdivision wrongly
  excludes a handgun license holder, the civil penalty, the complaint, the
  notice and cure period, and the suit.
* § 551.071, with §§ 551.101 and 551.103(a) on opening and recording a closed
  meeting.
* § 552.108(a)–(h).
* §§ 614.021–614.023: which officers, the signed written complaint, the copy,
  and the extra conditions on indefinite suspension and termination.

**Versions.** § 411.209(a) and (j) were last amended by H.B. 1927 (87th Leg.,
§ 11), effective September 1, 2021, which struck "or 46.035" from (a) and gave
"premises" the meaning of Penal Code § 46.03 in place of § 46.035. `a` is that
text, and reaches conduct from that day. Earlier conduct is not modelled,
including conduct from September 1, 2019 through August 31, 2021, under the text
of H.B. 1791 (§ 2: "only to conduct that occurs on or after" September 1,
2019). § 552.108(c-1) reaches only a request received on or after September 1,
2023 (H.B. 30, § 2). § 552.108(d)–(h) took effect May 24, 2023 and apply to a
crime whenever it occurred (S.B. 435, § 2). § 552.108(h)(2) changes on April 1,
2027 (H.B. 1610, § 2.08). §§ 614.021–614.023 as amended in 2005 reach only a
complaint filed on or after September 1, 2005 (H.B. 639, § 2).

**Not modelled.** Orders of nondisclosure (Subchapter E-1 of chapter 411,
including § 411.0765, and the former § 411.081(d)), so nothing here that
§ 411.081 leaves unprohibited overrides one; the confidentiality and
dissemination rules of §§ 411.083–411.085; the earlier texts of § 411.209 and of
chapter 614; the former text of § 552.108(c); the offense of § 551.144 and the
remedies for a wrongly closed meeting; consultation by telephone or video
(§ 551.129); the procedure for asking the Attorney General to apply § 552.108
(§§ 552.301–552.302, in `GV.PublicInformationDeadlines`); other exceptions to
disclosure; civil service and collective bargaining rules outside § 614.021(b).
Terms the text leaves open are findings: "related to the offense", "states or
implies", "clearly conflicts", "interfere", "basic information", "reasonable
time", "evidence to prove the allegation".
-/

namespace TxLaw.Rules.GV.MeetingsRecordsAndCriminalHistory
open TxLaw.Rules

def cites : List (Code × String) :=
  [(.GV, "411.081"), (.GV, "411.082"), (.GV, "411.083"), (.GV, "411.209"),
   (.GV, "551.071"), (.GV, "551.074"), (.GV, "551.101"), (.GV, "551.103"),
   (.GV, "552.007"), (.GV, "552.021"), (.GV, "552.022"), (.GV, "552.108"),
   (.GV, "573.022"), (.GV, "573.023"), (.GV, "573.024"), (.GV, "573.025"),
   (.GV, "614.021"), (.GV, "614.022"), (.GV, "614.023"),
   (.GV, "311.005"), (.GV, "311.014"), (.CR, "2A.001"),
   (.PE, "46.03"), (.PE, "30.06"), (.PE, "30.07"), (.HS, "552.002")]
#guard citesExist cites

/-! ## § 411.081: what the criminal history subchapter does not reach -/

namespace S411_081

/-- § 411.082(3): "Criminal justice agency". -/
structure Agency where
  /-- (A): "a federal or state agency". -/
  federalOrState : Bool := false
  /-- (A): "engaged in the administration of criminal justice under a statute
  or executive order". -/
  administersCriminalJustice : Bool := false
  /-- (A): "allocates a substantial portion of its annual budget to" it. -/
  substantialBudgetPortion : Bool := false
  /-- (B): "a nongovernmental railroad or campus police department". -/
  privateRailroadOrCampusPolice : Bool := false
  /-- (B): "has obtained an originating agency identifier from the Federal
  Bureau of Investigation". -/
  hasFbiIdentifier : Bool := false
  deriving DecidableEq, Repr

def criminalJusticeAgency (g : Agency) : Bool :=
  (g.federalOrState && g.administersCriminalJustice && g.substantialBudgetPortion)
    || (g.privateRailroadOrCampusPolice && g.hasFbiIdentifier)

/-- The bodies whose proceedings and opinions (a)(3) and (a)(5) name. -/
inductive Branch where
  | judicial | administrative | legislative | none
  deriving DecidableEq, Repr

/-- The document the information is taken from. **A choice:** "contained in"
is read as asking about the record in hand, not whether the same fact also
appears somewhere public (`CaseLaw.containedElsewhere`). -/
inductive Source where
  /-- A poster, announcement or list; (a)(1). -/
  | notice (forFugitivesOrWanted : Bool)
  /-- A police blotter or other original record of entry; (a)(2). The flags are
  the words that follow "police blotters". -/
  | originalEntry (blotter byCriminalJusticeAgency chronological publicByLawOrPractice : Bool)
  | proceeding (kind : Branch) (isPublic : Bool)
  | courtRecord (ofPublicJudicialProceeding : Bool)
  | opinion (kind : Branch) (published : Bool)
  | clemencyAnnouncement
  /-- Anything else, such as the department's own database. -/
  | other
  deriving DecidableEq, Repr

/-- (a)(1): "posters, announcements, or lists for identifying or apprehending
fugitives or wanted persons". -/
def a1 : Source → Bool
  | .notice wanted => wanted
  | _ => false

/-- (a)(2): "original records of entry, including police blotters maintained by
a criminal justice agency that are compiled chronologically and required by law
or long-standing practice to be available to the public". **A choice:** every
original record of entry is covered, and the words after "including" describe
only the example, since § 311.005(13) makes "including" a term "of enlargement
and not of limitation" (`CaseLaw.originalEntryQualifiers`). -/
def a2 : Source → Bool
  | .originalEntry .. => true
  | _ => false

/-- (a)(2) on the other reading: the entry must itself be chronological, kept
by a criminal justice agency and open by law or practice. -/
def a2Qualified : Source → Bool
  | .originalEntry _ byAgency chrono pub => byAgency && chrono && pub
  | _ => false

/-- (a)(3): "public judicial, administrative, or legislative proceedings". -/
def a3 : Source → Bool
  | .proceeding kind isPublic => isPublic && kind != .none
  | _ => false

/-- (a)(4): "court records of public judicial proceedings". -/
def a4 : Source → Bool
  | .courtRecord pub => pub
  | _ => false

/-- (a)(5): "published judicial or administrative opinions". -/
def a5 : Source → Bool
  | .opinion kind published => published && (kind == .judicial || kind == .administrative)
  | _ => false

/-- (a)(6): "announcements of executive clemency". -/
def a6 : Source → Bool
  | .clemencyAnnouncement => true
  | _ => false

/-- (a): "This subchapter does not apply to criminal history record information
that is contained in" any of (1)–(6). -/
def a (s : Source) : Bool := a1 s || a2 s || a3 s || a4 s || a5 s || a6 s

def subchapterApplies (s : Source) : Bool := !a s

#guard !subchapterApplies (.notice true) && subchapterApplies (.notice false)
#guard !subchapterApplies (.originalEntry true true true true)
#guard !subchapterApplies (.proceeding .legislative true) && subchapterApplies (.proceeding .judicial false)
#guard !subchapterApplies (.courtRecord true) && subchapterApplies (.courtRecord false)
#guard !subchapterApplies (.opinion .administrative true) && subchapterApplies (.opinion .legislative true)
#guard !subchapterApplies .clemencyAnnouncement && subchapterApplies .other

/-- (b): "This subchapter does not prohibit a criminal justice agency from
disclosing to the public criminal history record information that is related to
the offense for which a person is involved in the criminal justice system."
`true` means this subchapter does not prohibit it, not that some other law
allows it. -/
def b (discloser : Agency) (relatedToOffense : Bool) : Bool :=
  criminalJusticeAgency discloser && relatedToOffense

/-- What an inquiry asks whether the named person was. (c) lists the first four. -/
inductive Event where
  | arrested | detained | indicted | formallyCharged
  /-- Anything else, such as whether the person was convicted. -/
  | other
  deriving DecidableEq, Repr

/-- The words of (c): "arrested, detained, indicted, or formally charged". -/
def Event.listed : Event → Bool
  | .arrested | .detained | .indicted | .formallyCharged => true
  | .other => false

structure Confirmation where
  agency : Agency
  /-- "on specific inquiry". -/
  onSpecificInquiry : Bool
  /-- "about whether a named person". -/
  namesPerson : Bool
  event : Event
  /-- "on a specified date". -/
  specifiesDate : Bool
  /-- What is confirmed is "previous criminal history record information". -/
  previous : Bool
  /-- The information disclosed is related to the offense for which the person
  is now involved in the system, as (b) describes. -/
  relatedToOffense : Bool
  /-- The information disclosed is based on a source listed in (a). -/
  basedOnPublicSource : Bool
  deriving DecidableEq, Repr

/-- The parts of (c) other than the data condition. -/
def cInquiry (x : Confirmation) : Bool :=
  criminalJusticeAgency x.agency && x.onSpecificInquiry && x.namesPerson && x.event.listed
    && x.specifiesDate && x.previous

/-- (c): the subchapter does not prohibit "confirming previous criminal history
record information to any person on specific inquiry ... if the information
disclosed is based on data excluded by Subsection (b)."

**A choice:** the words say Subsection (b), so "data excluded by Subsection (b)"
is the data (b) takes out of the subchapter's prohibition. The list of public
sources is Subsection (a); whether "(b)" stands for "(a)" the text does not say
(`CaseLaw.confirmationCrossReference`). -/
def c (x : Confirmation) : Bool := cInquiry x && x.relatedToOffense

/-- (c) read as pointing to the sources of (a). -/
def cReadAsA (x : Confirmation) : Bool := cInquiry x && x.basedOnPublicSource

def police : Agency :=
  { federalOrState := true, administersCriminalJustice := true, substantialBudgetPortion := true }

def oldArrest : Confirmation :=
  { agency := police, onSpecificInquiry := true, namesPerson := true, event := .arrested,
    specifiesDate := true, previous := true, relatedToOffense := false, basedOnPublicSource := true }

#guard criminalJusticeAgency police && !criminalJusticeAgency { police with substantialBudgetPortion := false }
#guard b police true && !b police false && !b {} true
#guard !c oldArrest && c { oldArrest with relatedToOffense := true } && cReadAsA oldArrest
#guard !c { oldArrest with relatedToOffense := true, event := .other }
#guard !c { oldArrest with relatedToOffense := true, previous := false }
#guard !cReadAsA { oldArrest with previous := false }

/-- Read by its words, (c) permits nothing that (b) does not. -/
theorem c_adds_nothing_to_b (x : Confirmation) (h : c x = true) :
    b x.agency x.relatedToOffense = true := by
  simp only [c, cInquiry, b, Bool.and_eq_true] at h ⊢
  exact ⟨h.1.1.1.1.1.1, h.2⟩

/-- The two readings of the cross-reference differ: an earlier arrest, shown on
a public blotter, unrelated to the present offense. -/
theorem c_two_readings : c oldArrest = false ∧ cReadAsA oldArrest = true := by decide

/-- The two readings of (a)(2) differ for an entry that is not open to the public. -/
theorem original_entry_two_readings :
    a2 (.originalEntry false true true false) = true ∧
    a2Qualified (.originalEntry false true true false) = false := by decide

end S411_081

/-! ## § 411.209: wrongful exclusion of a handgun license holder -/

namespace S411_209

inductive Actor where
  | stateAgency | politicalSubdivision
  /-- A private owner, or anyone else (a). -/
  | other
  deriving DecidableEq, Repr

inductive Tenure where
  | owned | leased
  /-- Neither owned nor leased by the governmental entity. -/
  | neither
  deriving DecidableEq, Repr

/-- What prohibits license holders from carrying at the place, if anything:
"by Section 46.03, Penal Code, or other law". -/
inductive Ban where
  | none | section46_03 | otherLaw
  deriving DecidableEq, Repr

structure Exclusion where
  actor : Actor
  /-- The day of the conduct. -/
  day : Day
  /-- The action "states or implies" that a license holder carrying under
  Subchapter H "is prohibited from entering or remaining". A notice by a
  communication described by Penal Code § 30.06 or § 30.07 is one such action. -/
  statesOrImpliesProhibited : Bool
  /-- (a), (j): "a premises or other place owned or leased by the governmental
  entity"; "premises" has the meaning of Penal Code § 46.03, and "other place"
  is not limited to it. -/
  tenure : Tenure
  ban : Ban := .none
  /-- (i): "a written notice provided by a state hospital under Section
  552.002, Health and Safety Code". -/
  stateHospitalNotice : Bool := false
  deriving DecidableEq, Repr

/-- (i): "Subsection (a) does not apply to" the state hospital's notice. -/
def i (x : Exclusion) : Bool := x.stateHospitalNotice

/-- H.B. 1927 (2021), §§ 11 and 29: (a) and (j) as they now read took effect
September 1, 2021. Before then (a) named "Section 46.03 or 46.035" and
"premises" had the meaning of § 46.035. -/
def currentTextReaches (x : Exclusion) : Bool := date 2021 9 1 ≤ x.day

/-- (a): a violation, under the current text. `false` for conduct before
September 1, 2021 says nothing about the former text. -/
def a (x : Exclusion) : Bool :=
  currentTextReaches x
    && (x.actor == .stateAgency || x.actor == .politicalSubdivision)
    && x.statesOrImpliesProhibited && x.tenure != .neither && x.ban == .none && !i x

def citySign : Exclusion :=
  { actor := .politicalSubdivision, day := date 2026 12 11, statesOrImpliesProhibited := true,
    tenure := .leased }

#guard a citySign && !a { citySign with ban := .section46_03 } && !a { citySign with ban := .otherLaw }
#guard !a { citySign with actor := .other } && !a { citySign with tenure := .neither }
#guard !a { citySign with stateHospitalNotice := true }
#guard a { citySign with day := date 2021 9 1 } && !a { citySign with day := date 2021 8 31 }

/-- (b)(1): "not less than $1,000 and not more than $1,500 for the first violation". -/
def b1 : Cents × Cents := (1_000_00, 1_500_00)

/-- (b)(2): "not less than $10,000 and not more than $10,500 for the second or
a subsequent violation". -/
def b2 : Cents × Cents := (10_000_00, 10_500_00)

/-- (b): the least and most penalty for a violation after `prior` earlier ones.
**A choice:** "first" is counted once for each agency or subdivision, over all
its places (`CaseLaw.firstViolationPerEntity`). -/
def b (prior : Nat) : Cents × Cents := if prior = 0 then b1 else b2

/-- (c): "Each day of a continuing violation of Subsection (a) constitutes a
separate violation." The least total for `days` days after `prior` violations. -/
def cLeast (prior : Nat) : Nat → Cents
  | 0 => 0
  | days + 1 => (b prior).1 + cLeast (prior + 1) days

/-- The most total for the same. -/
def cMost (prior : Nat) : Nat → Cents
  | 0 => 0
  | days + 1 => (b prior).2 + cMost (prior + 1) days

#guard b 0 == (1_000_00, 1_500_00) && b 1 == (10_000_00, 10_500_00)
#guard cLeast 0 3 == 21_000_00 && cMost 0 3 == 22_500_00 && cLeast 2 2 == 20_000_00

/-- After one violation, every further day is a "subsequent violation". -/
theorem cLeast_subsequent (days prior : Nat) (h : 0 < prior) :
    cLeast prior days = days * 10_000_00 := by
  induction days generalizing prior with
  | zero => simp [cLeast]
  | succ n ih =>
    have hp : prior ≠ 0 := by omega
    rw [cLeast, ih (prior + 1) (by omega)]
    have hb : (b prior).1 = 10_000_00 := by simp [b, b2, hp]
    rw [hb, Nat.succ_mul, Nat.add_comm]

/-- A first violation that continues: $1,000 for the first day and $10,000 for
each day after. -/
theorem continuing_first (days : Nat) :
    cLeast 0 (days + 1) = 1_000_00 + days * 10_000_00 := by
  rw [cLeast, cLeast_subsequent days 1 (by omega)]
  simp only [b, b1, ite_true]

structure Complaint where
  /-- "A resident of this state". -/
  resident : Bool
  /-- "or a person licensed to carry a handgun under this subchapter". -/
  licensed : Bool
  /-- The written notice "describes the location and general facts of the violation". -/
  noticeDescribes : Bool
  /-- The day the agency or subdivision received that notice. -/
  noticeReceived : Day
  /-- The day it cured the violation, if it has. -/
  curedOn : Option Day := none
  filedOn : Day
  /-- "must include evidence of the violation". -/
  includesEvidence : Bool
  /-- "and a copy of the written notice". -/
  includesNotice : Bool
  deriving Repr

/-- (d): "before the end of the third business day after the date of receiving
the written notice". -/
def dCureEnds (holiday : Holidays) (received : Day) : Day := plusBusinessDays holiday received 3

/-- (d): may the complaint be filed with the attorney general? It may once the
third business day has ended with the violation not cured. -/
def d (holiday : Holidays) (x : Complaint) : Bool :=
  (x.resident || x.licensed) && x.noticeDescribes
    && dCureEnds holiday x.noticeReceived < x.filedOn
    && !x.curedOn.any (· ≤ dCureEnds holiday x.noticeReceived)
    && x.includesEvidence && x.includesNotice

/-- Notice received on Friday, December 11, 2026: the third business day is
Wednesday the 16th. -/
def gripe : Complaint :=
  { resident := true, licensed := false, noticeDescribes := true, noticeReceived := date 2026 12 11,
    filedOn := date 2026 12 17, includesEvidence := true, includesNotice := true }

#guard d noHolidays gripe && !d noHolidays { gripe with filedOn := date 2026 12 16 }
#guard !d noHolidays { gripe with curedOn := some (date 2026 12 16) }
#guard d noHolidays { gripe with curedOn := some (date 2026 12 17) }
#guard !d noHolidays { gripe with resident := false } && !d noHolidays { gripe with includesNotice := false }

/-- (e): where a penalty goes. -/
inductive Fund where
  /-- "the compensation to victims of crime fund established under Subchapter J,
  Chapter 56B, Code of Criminal Procedure". -/
  | victimsOfCrime
  deriving DecidableEq, Repr

inductive Plaintiff where
  | attorneyGeneral
  /-- "the appropriate county or district attorney". -/
  | countyOrDistrictAttorney
  | privatePerson
  deriving DecidableEq, Repr

/-- (e): "A civil penalty collected by the attorney general under this section
shall be deposited to the credit of" the fund. `none`: (e) says nothing. -/
def e : Plaintiff → Option Fund
  | .attorneyGeneral => some .victimsOfCrime
  | _ => none

#guard e .attorneyGeneral == some .victimsOfCrime && e .countyOrDistrictAttorney == none

structure Enforcement where
  /-- A complaint was filed under (d). -/
  complaintFiled : Bool
  /-- (f): the attorney general investigated it. -/
  investigated : Bool
  /-- The attorney general determined "that legal action is warranted". -/
  warranted : Bool
  /-- The day the chief administrative officer received the written notice. -/
  noticeReceived : Option Day
  /-- (f)(1): it "describes the violation". -/
  noticeDescribes : Bool := true
  /-- (f)(2): it "states the amount of the proposed penalty". -/
  noticeStatesAmount : Bool := true
  /-- "found liable by a court for previously violating Subsection (a)". -/
  previouslyFoundLiable : Bool := false
  curedOn : Option Day := none
  deriving Repr

/-- (f)(3): "15 days from receipt of the notice to cure the violation to avoid
the penalty, unless the agency or political subdivision was found liable by a
court for previously violating Subsection (a)". The day of receipt is not
counted, and a last day on a weekend or holiday moves to the next day that is
neither (§ 311.014(a)–(b)). `none`: no cure period. -/
def f3 (holiday : Holidays) (received : Day) (previouslyLiable : Bool) : Option Day :=
  if previouslyLiable then none
  else some ((received.plus 15).rollPast (fun day => isWeekend day || holiday day))

#guard f3 noHolidays (date 2026 12 11) false == some (date 2026 12 28)
#guard f3 noHolidays (date 2026 12 11) true == none

/-- (f): what must have happened before "a suit may be brought", as of the day
of filing. -/
def f (x : Enforcement) (filed : Day) : Bool :=
  x.complaintFiled && x.investigated && x.warranted && x.noticeDescribes && x.noticeStatesAmount
    && x.noticeReceived.any (· ≤ filed)

/-- (g): may `who` sue on `filed` to collect the penalty? The violation must not
have been cured within the period of (f)(3). **A choice:** where (f)(3) gives
no period, there is none to wait out, and suit may follow the notice
(`CaseLaw.suitAgainstRepeatViolator`). -/
def g (holiday : Holidays) (who : Plaintiff) (x : Enforcement) (filed : Day) : Bool :=
  who != .privatePerson && f x filed
    && x.noticeReceived.any (fun received =>
      match f3 holiday received x.previouslyFoundLiable with
      | none => true
      | some last => last < filed && !x.curedOn.any (· ≤ last))

/-- (g): "The attorney general may also file a petition for a writ of mandamus
or apply for other appropriate equitable relief." **A choice:** "also" ties it
to the same conditions as the suit (`CaseLaw.equitableReliefConditions`). -/
def gEquitable (holiday : Holidays) (who : Plaintiff) (x : Enforcement) (filed : Day) : Bool :=
  who == .attorneyGeneral && g holiday who x filed

/-- (g): "a district court in Travis County or in a county in which the
principal office of the state agency or political subdivision is located". -/
def gVenue (county principalOffice : String) : Bool :=
  county == "Travis" || county == principalOffice

/-- (g): "The attorney general may recover reasonable expenses"; the sentence
names no one else. -/
def gExpenses (who : Plaintiff) : Bool := who == .attorneyGeneral

/-- (h): "Sovereign immunity to suit is waived and abolished to the extent of
liability created by this section." -/
def h (liabilityCreatedHere : Bool) : Bool := liabilityCreatedHere

def enforcement : Enforcement :=
  { complaintFiled := true, investigated := true, warranted := true,
    noticeReceived := some (date 2026 12 11) }

#guard g noHolidays .attorneyGeneral enforcement (date 2026 12 29)
#guard !g noHolidays .attorneyGeneral enforcement (date 2026 12 28)
#guard g noHolidays .countyOrDistrictAttorney enforcement (date 2026 12 29)
#guard !g noHolidays .privatePerson enforcement (date 2026 12 29)
#guard !g noHolidays .attorneyGeneral { enforcement with curedOn := some (date 2026 12 28) } (date 2027 1 29)
#guard gEquitable noHolidays .attorneyGeneral enforcement (date 2026 12 29)
#guard !gEquitable noHolidays .countyOrDistrictAttorney enforcement (date 2026 12 29)
#guard gVenue "Travis" "Potter" && gVenue "Potter" "Potter" && !gVenue "Harris" "Potter"
#guard gExpenses .attorneyGeneral && !gExpenses .countyOrDistrictAttorney
#guard h true && !h false

/-- An entity already held liable cannot avoid suit by curing. -/
theorem repeat_violator_cure_no_bar :
    g noHolidays .attorneyGeneral
      { enforcement with previouslyFoundLiable := true, curedOn := some (date 2026 12 12) }
      (date 2026 12 14) = true := by decide

/-- No one sues without a complaint, an investigation and a finding that action
is warranted. -/
theorem suit_needs_investigation (holiday : Holidays) (who : Plaintiff) (x : Enforcement) (filed : Day)
    (hx : x.investigated = false) : g holiday who x filed = false := by
  simp [g, f, hx]

/-- A ban by any law defeats the violation. -/
theorem ban_is_a_defence (x : Exclusion) (hx : x.ban ≠ .none) : a x = false := by
  have : (x.ban == Ban.none) = false := by simpa using hx
  simp [a, this]

end S411_209

/-! ## § 551.071: consultation with an attorney in a closed meeting -/

namespace S551_071

inductive Subject where
  | pendingLitigation | contemplatedLitigation | settlementOffer
  | anythingElse
  deriving DecidableEq, Repr

structure Matter where
  subject : Subject
  /-- "the governmental body seeks the advice of its attorney about" it. -/
  seeksAdvice : Bool
  /-- (2): the attorney's duty to the body under the Texas Disciplinary Rules of
  Professional Conduct "clearly conflicts with this chapter". -/
  dutyClearlyConflicts : Bool := false
  /-- The matter concerns charges against an officer or employee who has asked
  for a public hearing under § 551.074(b). It does not enter § 551.071
  (`CaseLaw.chargesWhenHearingRequested_ruling`). -/
  publicHearingRequested : Bool := false
  deriving DecidableEq, Repr

/-- (1): "when the governmental body seeks the advice of its attorney about:
(A) pending or contemplated litigation; or (B) a settlement offer". -/
def s1 (m : Matter) : Bool := m.seeksAdvice && m.subject != .anythingElse

/-- (2): "on a matter in which the duty of the attorney ... clearly conflicts
with this chapter". -/
def s2 (m : Matter) : Bool := m.dutyClearlyConflicts

/-- "A governmental body may not conduct a private consultation with its
attorney except" under (1) or (2). -/
def permitted (m : Matter) : Bool := s1 m || s2 m

/-- A private consultation covering several matters: each must come within an
exception, since the body may not consult privately on one that does not.
(*Killam Ranch Properties, Ltd. v. Webb County*, 376 S.W.3d 146, 157 (Tex.
App.—San Antonio 2012), says discussion outside the exception violates the
Act.) -/
def consultationPermitted (matters : List Matter) : Bool := matters.all permitted

def lawsuit : Matter := { subject := .pendingLitigation, seeksAdvice := true }
def budget : Matter := { subject := .anythingElse, seeksAdvice := true }

#guard permitted lawsuit && !permitted budget && !permitted { lawsuit with seeksAdvice := false }
#guard permitted { subject := .settlementOffer, seeksAdvice := true }
#guard permitted { budget with dutyClearlyConflicts := true }
#guard consultationPermitted [lawsuit] && !consultationPermitted [lawsuit, budget]

structure Opening where
  /-- "a quorum of the governmental body first convenes in an open meeting". -/
  quorumInOpenMeeting : Bool
  /-- "for which notice has been given as provided by this chapter". -/
  noticeGiven : Bool
  /-- (1): the presiding officer publicly "announces that a closed meeting will
  be held". -/
  announced : Bool
  /-- (2): and "identifies the section or sections of this chapter". -/
  sectionsIdentified : Bool
  deriving DecidableEq, Repr

/-- § 551.101: the steps before a closed meeting, including one under
§ 551.071. -/
def s101 (o : Opening) : Bool :=
  o.quorumInOpenMeeting && o.noticeGiven && o.announced && o.sectionsIdentified

/-- § 551.103(a): a certified agenda or recording of a closed meeting is
required "except for a private consultation permitted under Section 551.071".
`matters` are those of the consultation with the attorney, with anything else
taken up in the closed meeting listed as `anythingElse`. A closed meeting with
none (one held only under § 551.074, say) is no such consultation. -/
def s103aRequired (matters : List Matter) : Bool :=
  !(!matters.isEmpty && consultationPermitted matters)

#guard s101 ⟨true, true, true, true⟩ && !s101 ⟨true, true, true, false⟩
#guard !s103aRequired [lawsuit] && s103aRequired [lawsuit, budget] && s103aRequired []

/-- Litigation or a settlement offer is not enough: the body must be seeking
advice, unless the ethical conflict of (2) applies. -/
theorem advice_needed (m : Matter) (h₁ : m.seeksAdvice = false) (h₂ : m.dutyClearlyConflicts = false) :
    permitted m = false := by simp [permitted, s1, s2, h₁, h₂]

/-- A request for a public hearing changes nothing under § 551.071. -/
theorem public_hearing_no_bar (m : Matter) (r : Bool) :
    permitted { m with publicHearingRequested := r } = permitted m := rfl

end S551_071

/-! ## § 552.108: the law enforcement, corrections and prosecutorial exception -/

namespace S552_108

/-- How an investigation the information relates to has come out. -/
inductive Outcome where
  | pending | conviction | deferredAdjudication
  /-- Concluded with neither. -/
  | closedWithoutEither
  deriving DecidableEq, Repr

/-- A person "described by or depicted in the information, record, or notation". -/
structure Person where
  peaceOfficer : Bool := false
  deceased : Bool := false
  incapacitated : Bool := false
  consents : Bool := false
  deriving DecidableEq, Repr

structure Item where
  /-- "held by a law enforcement agency or prosecutor" (a), or "of a law
  enforcement agency or prosecutor" (b). -/
  lawEnforcementOrProsecutor : Bool
  /-- (a): "deals with the detection, investigation, or prosecution of crime". -/
  dealsWithCrime : Bool
  /-- (b): "An internal record or notation ... maintained for internal use in
  matters relating to law enforcement or prosecution". -/
  internalRecord : Bool := false
  /-- (a)(1): release "would interfere with the detection, investigation, or
  prosecution of crime". -/
  interferesWithCrimeWork : Bool := false
  /-- (b)(1): release "would interfere with law enforcement or prosecution". -/
  interferesWithLawEnforcement : Bool := false
  /-- The investigations in relation to which alone it deals with crime; empty
  if it is not tied only to investigations. -/
  investigations : List Outcome := []
  /-- (a)(3): "relating to a threat against a peace officer or detention officer
  collected or disseminated under Section 411.048". -/
  officerThreat411048 : Bool := false
  /-- (a)(4)(A), (b)(3)(A): "prepared by an attorney representing the state". -/
  preparedByStateAttorney : Bool := false
  /-- "in anticipation of or in the course of preparing for criminal litigation". -/
  forCriminalLitigation : Bool := false
  /-- (a)(4)(B), (b)(3)(B): "reflects the mental impressions or legal reasoning
  of an attorney representing the state". -/
  reflectsStateAttorneyReasoning : Bool := false
  /-- (c): "basic information about an arrested person, an arrest, or a crime". -/
  basicInformation : Bool := false
  /-- Everyone "described by or depicted in" it. No default: an empty list
  meets (c-1)(2) (`c1_2`). -/
  persons : List Person
  deriving DecidableEq, Repr

/-- "only in relation to an investigation that did not result in conviction or
deferred adjudication". **A choice:** a pending investigation has no result yet
and is left to (1) (`CaseLaw.pendingInvestigation`). -/
def onlyUnsuccessful (x : Item) : Bool :=
  !x.investigations.isEmpty && x.investigations.all (· == .closedWithoutEither)

/-- (a)(4)(A)–(B) and (b)(3)(A)–(B). -/
def attorneyWork (x : Item) : Bool :=
  (x.preparedByStateAttorney && x.forCriminalLitigation) || x.reflectsStateAttorneyReasoning

/-- (c-1)(1): "a person who is described by or depicted in the information,
record, or notation, other than a peace officer, is deceased or incapacitated". -/
def c1_1 (x : Item) : Bool :=
  x.persons.any (fun p => !p.peaceOfficer && (p.deceased || p.incapacitated))

/-- (c-1)(2): "each person who is described by or depicted in the information,
record, or notation, other than a person who is deceased or incapacitated,
consents". **A choice:** by its words this is met when there is no such person
(`CaseLaw.nobodyToConsent`). -/
def c1_2 (x : Item) : Bool :=
  x.persons.all (fun p => p.deceased || p.incapacitated || p.consents)

/-- (c-1): is "the exception to disclosure provided by Subsection (a)(2)" lifted
for a request received on `received`? -/
def c1 (received : Day) (x : Item) : Bool := date 2023 9 1 ≤ received && (c1_1 x || c1_2 x)

def a1 (x : Item) : Bool := x.interferesWithCrimeWork
def a2 (received : Day) (x : Item) : Bool := onlyUnsuccessful x && !c1 received x
def a3 (x : Item) : Bool := x.officerThreat411048
def a4 (x : Item) : Bool := attorneyWork x

/-- (a): information excepted if any of (1)–(4) holds. -/
def a (received : Day) (x : Item) : Bool :=
  x.lawEnforcementOrProsecutor && x.dealsWithCrime && (a1 x || a2 received x || a3 x || a4 x)

def b1 (x : Item) : Bool := x.interferesWithLawEnforcement
/-- (b)(2). **A choice:** (c-1) names only Subsection (a)(2), so it does not lift
(b)(2), though it speaks of "records, or notations"
(`CaseLaw.consentAndInternalNotations`). -/
def b2 (x : Item) : Bool := onlyUnsuccessful x
def b3 (x : Item) : Bool := attorneyWork x

/-- (b): an internal record or notation is excepted if any of (1)–(3) holds. -/
def b (x : Item) : Bool :=
  x.lawEnforcementOrProsecutor && x.internalRecord && (b1 x || b2 x || b3 x)

/-- (a)–(c): is the item excepted from § 552.021? "This section does not except
... basic information". -/
def excepted (received : Day) (x : Item) : Bool :=
  !x.basicInformation && (a received x || b x)

/-- (c): "A governmental body shall promptly release basic information ... unless
the governmental body seeks to withhold the information as provided by another
provision of this chapter, and regardless of whether the governmental body
requests an attorney general decision ... regarding other information". -/
def cPromptRelease (soughtUnderOtherProvision _askedAttorneyGeneral : Bool) : Bool :=
  !soughtUnderOtherProvision

def closedFile : Item :=
  { lawEnforcementOrProsecutor := true, dealsWithCrime := true,
    investigations := [.closedWithoutEither], persons := [{}] }

#guard excepted (date 2026 12 11) closedFile
#guard !excepted (date 2026 12 11) { closedFile with investigations := [.conviction] }
#guard !excepted (date 2026 12 11) { closedFile with investigations := [.deferredAdjudication] }
#guard !excepted (date 2026 12 11) { closedFile with investigations := [.pending] }
#guard excepted (date 2026 12 11) { closedFile with investigations := [.pending], interferesWithCrimeWork := true }
#guard !excepted (date 2026 12 11) { closedFile with basicInformation := true }
#guard !excepted (date 2026 12 11) { closedFile with lawEnforcementOrProsecutor := false }
-- The suspect has died: (a)(2) is lifted for a request from September 1, 2023.
#guard !excepted (date 2023 9 1) { closedFile with persons := [{ deceased := true }] }
#guard excepted (date 2023 8 31) { closedFile with persons := [{ deceased := true }] }
-- A living officer is among those who must consent under (c-1)(2).
#guard excepted (date 2026 12 11) { closedFile with persons := [{ consents := true }, { peaceOfficer := true }] }
#guard !excepted (date 2026 12 11) { closedFile with persons := [{ consents := true }, { peaceOfficer := true, consents := true }] }
#guard excepted (date 2026 12 11) { closedFile with investigations := [.conviction], officerThreat411048 := true }
#guard excepted (date 2026 12 11) { closedFile with investigations := [], preparedByStateAttorney := true, forCriminalLitigation := true }
#guard !excepted (date 2026 12 11) { closedFile with investigations := [], preparedByStateAttorney := true }
#guard cPromptRelease false true && !cPromptRelease true false

/-- Basic information is never excepted by this section. -/
theorem basic_never_excepted (received : Day) (x : Item) (h : x.basicInformation = true) :
    excepted received x = false := by simp [excepted, h]

/-- (c-1) touches only (a)(2): where release would interfere, consent or death
changes nothing. -/
theorem consent_does_not_lift_interference (received : Day) (x : Item) (ps : List Person)
    (hl : x.lawEnforcementOrProsecutor = true) (hd : x.dealsWithCrime = true)
    (hb : x.basicInformation = false) (hi : x.interferesWithCrimeWork = true) :
    excepted received { x with persons := ps } = true := by
  simp [excepted, a, a1, hl, hd, hb, hi]

/-- The same closed-file record, held as an internal notation, stays excepted
under (b)(2) after the person in it has died. -/
theorem internal_notation_survives_c1 :
    let x : Item := { closedFile with internalRecord := true, persons := [{ deceased := true }] }
    c1 (date 2026 12 11) x = true ∧ a (date 2026 12 11) x = false ∧
    excepted (date 2026 12 11) x = true := by decide

/-- A dead peace officer is kept out of (c-1)(1), yet (c-1)(2) is met by its
words, there being no one left whose consent is needed. -/
theorem dead_officer_alone :
    let x : Item := { closedFile with persons := [{ peaceOfficer := true, deceased := true }] }
    c1_1 x = false ∧ c1_2 x = true := by decide

/-! ### (d)–(h): viewing by victims and family -/

/-- A person's relationship to a victim. -/
inductive Relation where
  | parent | child | spouse | parentInLaw | childInLaw | stepparent | stepchild
  | sibling | grandparent | grandchild | other
  deriving DecidableEq, Repr

/-- Related by blood or adoption in the first degree (§ 573.023(a)). -/
def Relation.firstByBlood : Relation → Bool
  | .parent | .child => true
  | _ => false

/-- Related by marriage in the first degree (§§ 573.024(a), 573.025). -/
def Relation.firstByMarriage : Relation → Bool
  | .spouse | .parentInLaw | .childInLaw | .stepparent | .stepchild => true
  | _ => false

structure Tie where
  relation : Relation
  /-- The marriage that made a relationship by affinity had already ended,
  before the victim's death, by divorce or a spouse's death. -/
  marriageEndedEarlier : Bool := false
  /-- "a child of that marriage is living". -/
  childOfMarriageLiving : Bool := false
  deriving DecidableEq, Repr

/-- (h)(1): "a person related to a victim of a crime within the first degree of
consanguinity or affinity". **A choice:** degrees are computed as in chapter
573, but the victim's own death is not treated as ending the victim's marriage,
so a surviving spouse counts (`CaseLaw.survivingSpouse`). -/
def h1 (t : Tie) : Bool :=
  t.relation.firstByBlood
    || (t.relation.firstByMarriage && (!t.marriageEndedEarlier || t.childOfMarriageLiving))

/-- The surviving spouse if § 573.024(b) applies: "The ending of a marriage by
divorce or the death of a spouse ends relationships by affinity created by that
marriage unless a child of that marriage is living". -/
def survivingSpouseUnder573 (childOfMarriageLiving : Bool) : Bool := childOfMarriageLiving

#guard h1 { relation := .parent } && h1 { relation := .spouse } && h1 { relation := .stepchild }
#guard !h1 { relation := .sibling } && !h1 { relation := .grandparent }
#guard !h1 { relation := .spouse, marriageEndedEarlier := true }

inductive ReportPart where
  | narrative | autopsyReport | toxicologyReport
  | photograph | medicalImage
  deriving DecidableEq, Repr

/-- The law under which a medical examiner made the report. -/
inductive ExaminerLaw where
  /-- Code of Criminal Procedure art. 49.25. -/
  | article49_25
  /-- Subchapter C, chapter 49A, from April 1, 2027. -/
  | chapter49ASubC
  | other
  deriving DecidableEq, Repr

/-- (h)(2): "Medical examiner's report", on the day `asOf`. The term "does not
include a photograph or medical image contained in a report". Before April 1,
2027 it names article 49.25; from then, Subchapter C of chapter 49A. **A
choice:** from then a report made under former article 49.25 still counts, the
recodification being nonsubstantive (`CaseLaw.formerArticleReports`). -/
def h2 (asOf : Day) (law : ExaminerLaw) (part : ReportPart) : Bool :=
  (if asOf < date 2027 4 1 then law == .article49_25
    else law == .chapter49ASubC || law == .article49_25)
    && part != .photograph && part != .medicalImage

#guard h2 (date 2027 1 1) .article49_25 .toxicologyReport && !h2 (date 2027 1 1) .article49_25 .photograph
#guard !h2 (date 2027 1 1) .chapter49ASubC .narrative && h2 (date 2027 4 1) .chapter49ASubC .narrative

inductive Viewer where
  /-- (h)(3): "an individual who suffered personal injury or death as a result
  of criminal conduct". -/
  | victim
  | relative (t : Tie)
  | other
  deriving DecidableEq, Repr

inductive Evidence where
  /-- A medical examiner's report; `subjectWasVictim` is whether the person it
  is about "was a victim of the crime". The viewer's tie is to that person. -/
  | report (law : ExaminerLaw) (part : ReportPart) (subjectWasVictim : Bool)
  | video
  deriving DecidableEq, Repr

structure Request where
  asOf : Day
  /-- "evidence of a crime that resulted in the death of a person". -/
  crimeCausedDeath : Bool
  /-- "and that occurred in the prosecutor's jurisdiction". -/
  inJurisdiction : Bool
  evidence : Evidence
  viewer : Viewer
  deriving DecidableEq, Repr

/-- (d)(1): the report, to "a family member of the person who is the subject of
the report", who "was a victim of the crime". -/
def d1 (r : Request) : Bool :=
  match r.evidence, r.viewer with
  | .report law part subjectWasVictim, .relative t => h2 r.asOf law part && h1 t && subjectWasVictim
  | _, _ => false

/-- (d)(2): "video evidence of the crime", to "a victim of the crime or a family
member of a victim of the crime". -/
def d2 (r : Request) : Bool :=
  match r.evidence, r.viewer with
  | .video, .victim => true
  | .video, .relative t => h1 t
  | _, _ => false

/-- (d): "a prosecutor may permit a person to view". Permission is the
prosecutor's to give; this says when it may be given. -/
def d (r : Request) : Bool :=
  date 2023 5 24 ≤ r.asOf && r.crimeCausedDeath && r.inJurisdiction && (d1 r || d2 r)

/-- (e): the viewer "may not duplicate, record, capture, or otherwise
memorialize the information". -/
def eMayMemorialize : Bool := false

/-- (e): "A prosecutor may require a person to sign a confidentiality agreement
before permitting the person to view". -/
def eMayView (r : Request) (agreementRequired signed : Bool) : Bool :=
  d r && (!agreementRequired || signed)

/-- How information came to be seen. -/
inductive Disclosure where
  /-- Made available voluntarily under § 552.007(a). -/
  | voluntary
  /-- A viewing under § 552.108(d). -/
  | viewingUnderD
  deriving DecidableEq, Repr

/-- (f) with § 552.007(b): information voluntarily made available "must be made
available to any person"; a viewing under (d) "is not a voluntary disclosure". -/
def f (how : Disclosure) : Bool := how == .voluntary

/-- (f): providing confidential or excepted information under (d) "does not
waive or affect the confidentiality of the information" or the right to assert
exceptions later. -/
def fWaives : Bool := false

/-- (g): (d) "does not affect" the right to obtain the report or video under
other law. -/
def g (underD underOtherLaw : Bool) : Bool := underD || underOtherLaw

def mother : Request :=
  { asOf := date 2026 12 11, crimeCausedDeath := true, inJurisdiction := true,
    evidence := .report .article49_25 .autopsyReport true, viewer := .relative { relation := .parent } }

#guard d mother && !d { mother with asOf := date 2023 5 23 } && !d { mother with crimeCausedDeath := false }
#guard !d { mother with viewer := .relative { relation := .sibling } }
#guard !d { mother with evidence := .report .article49_25 .autopsyReport false }
#guard !d { mother with viewer := .victim } && d { mother with evidence := .video, viewer := .victim }
#guard !eMayMemorialize && eMayView mother false false && !eMayView mother true false
#guard f .voluntary && !f .viewingUnderD && !fWaives
#guard g false true && !g false false

/-- The two readings of (h)(1) differ for a widow or widower with no child of
the marriage. -/
theorem surviving_spouse_two_readings :
    h1 { relation := .spouse } = true ∧ survivingSpouseUnder573 false = false := by decide

end S552_108

/-! ## §§ 614.021–614.023: complaints against officers and fire fighters -/

namespace S614

inductive Officer where
  /-- § 614.021(a)(1): "a law enforcement officer of the State of Texas". -/
  | stateLawEnforcement
  /-- (a)(2): a fire fighter employed by this state. -/
  | stateFireFighter
  /-- (a)(2): a fire fighter employed by a political subdivision. -/
  | localFireFighter
  /-- (a)(3): a peace officer under art. 2A.001 or other law, of a political
  subdivision. -/
  | localPeaceOfficer
  /-- (a)(4) -/
  | localDetentionOfficer
  | localCountyJailer
  | other
  deriving DecidableEq, Repr

/-- A meet and confer or collective bargaining agreement covering the officer. -/
structure Agreement where
  /-- "under Chapter 143 or 174, Local Government Code". -/
  underChapter143or174 : Bool
  /-- "provisions relating to the investigation of" a complaint. -/
  investigationProvisions : Bool
  /-- "and disciplinary action resulting from" a complaint. -/
  disciplineProvisions : Bool
  deriving DecidableEq, Repr

/-- § 614.021(a): the officers listed. -/
def s021a : Officer → Bool
  | .other => false
  | _ => true

/-- § 614.021(b): the exclusion, for "a peace officer or fire fighter appointed
or employed by a political subdivision" covered by such an agreement. It does
not name detention officers or county jailers. -/
def s021b (o : Officer) (agreement : Option Agreement) : Bool :=
  (o == .localPeaceOfficer || o == .localFireFighter)
    && agreement.any (fun g => g.underChapter143or174 && g.investigationProvisions && g.disciplineProvisions)

def s021 (o : Officer) (agreement : Option Agreement) : Bool := s021a o && !s021b o agreement

def goodAgreement : Agreement := ⟨true, true, true⟩

#guard s021 .localPeaceOfficer none && !s021 .localPeaceOfficer (some goodAgreement)
#guard s021 .localPeaceOfficer (some { goodAgreement with disciplineProvisions := false })
#guard s021 .localDetentionOfficer (some goodAgreement) && !s021 .other none

structure Complaint where
  filed : Day
  /-- § 614.022(1): "in writing". -/
  inWriting : Bool
  /-- § 614.022(2): "signed by the person making the complaint". -/
  signedByMaker : Bool
  /-- Whether that person is the victim of the misconduct. The text does not ask,
  and the signer need not be (`CaseLaw.whoMakesTheComplaint_ruling`). -/
  makerIsVictim : Bool := true
  deriving DecidableEq, Repr

/-- § 614.022: may the head of the agency or department consider the complaint,
where the subchapter applies? -/
def s022 (c : Complaint) : Bool := c.inWriting && c.signedByMaker

/-- § 614.023(a): the officers whose copy is required: "a law enforcement officer
of this state or a fire fighter, detention officer, county jailer, or peace
officer appointed or employed by a political subdivision". **A choice:**
"appointed or employed by a political subdivision" governs the whole series,
"fire fighter" included, so a fire fighter of the state is not named
(`CaseLaw.stateFireFighter`). -/
def s023aOfficer : Officer → Bool
  | .stateLawEnforcement | .localFireFighter | .localPeaceOfficer
  | .localDetentionOfficer | .localCountyJailer => true
  | .stateFireFighter | .other => false

inductive Action where
  | reprimand | suspensionForTerm | demotion | otherDisciplinary
  | indefiniteSuspension | termination
  deriving DecidableEq, Repr

structure Discipline where
  officer : Officer
  agreement : Option Agreement := none
  complaint : Complaint
  /-- The day the officer was given a copy of the signed complaint. -/
  copyGiven : Option Day
  /-- (a): that copy was given "within a reasonable time after the complaint is
  filed". -/
  copyWithinReasonableTime : Bool := true
  action : Action
  actionDay : Day
  /-- (c): the action is "based on the subject matter of the complaint". -/
  onSubjectOfComplaint : Bool := true
  /-- (c)(1): "the complaint is investigated". -/
  investigated : Bool := false
  /-- (c)(2): "there is evidence to prove the allegation of misconduct". -/
  evidenceProves : Bool := false
  deriving DecidableEq, Repr

/-- § 614.023(a): "shall be given ... within a reasonable time after the
complaint is filed". What is reasonable is a finding. -/
def s023a (x : Discipline) : Bool := x.copyGiven.any (fun _ => x.copyWithinReasonableTime)

/-- The complaint had been filed by the day of the action. **A choice:**
§ 614.023(b) and (c) are applied only to such a complaint, so one filed later
does not undo discipline already taken (`CaseLaw.complaintAfterAction`). -/
def filedByAction (x : Discipline) : Bool := x.complaint.filed ≤ x.actionDay

/-- § 614.023(b): "Disciplinary action may not be taken against the officer or
employee unless a copy of the signed complaint is given". `true`: (b) does not
stand in the way. **Choices:** the copy must be given no later than the day of
the action, and one given late under (a) still counts
(`CaseLaw.copyBeforeAction`). For a signed written complaint, (b), unlike (c),
is not limited to action based on the complaint (`CaseLaw.unrelatedDiscipline`).
An oral or unsigned complaint may not be considered (§ 614.022) and there is no
"signed complaint" to copy, so action based on its subject matter is barred,
but it does not bar discipline on other grounds (`CaseLaw.unsignedComplaint`). -/
def s023b (x : Discipline) : Bool :=
  !filedByAction x
    || (if s022 x.complaint then x.copyGiven.any (· ≤ x.actionDay) else !x.onSubjectOfComplaint)

/-- § 614.023(c): "may not be indefinitely suspended or terminated from
employment based on the subject matter of the complaint unless: (1) the
complaint is investigated; and (2) there is evidence to prove the allegation". -/
def s023c (x : Discipline) : Bool :=
  if filedByAction x && (x.action == .indefiniteSuspension || x.action == .termination)
      && x.onSubjectOfComplaint
  then x.investigated && x.evidenceProves else true

/-- H.B. 639 (2005), § 2: the amendments apply "only in relation to a complaint
filed on or after" September 1, 2005. -/
def currentTextReaches (c : Complaint) : Bool := date 2005 9 1 ≤ c.filed

/-- Does § 614.023 as it now reads bar the action? `false` for an earlier
complaint says nothing about the former law. -/
def barred (x : Discipline) : Bool :=
  currentTextReaches x.complaint && s021 x.officer x.agreement && s023aOfficer x.officer
    && !(s023b x && s023c x)

def signed : Complaint := { filed := date 2026 11 2, inWriting := true, signedByMaker := true }

def firing : Discipline :=
  { officer := .localPeaceOfficer, complaint := signed, copyGiven := some (date 2026 11 9),
    action := .termination, actionDay := date 2026 12 11, investigated := true, evidenceProves := true }

#guard !barred firing && barred { firing with copyGiven := none }
#guard barred { firing with copyGiven := some (date 2026 12 12) }
#guard barred { firing with investigated := false } && barred { firing with evidenceProves := false }
#guard !barred { firing with action := .reprimand, investigated := false, evidenceProves := false }
#guard barred { firing with complaint := { signed with signedByMaker := false } }
#guard barred { firing with action := .reprimand, onSubjectOfComplaint := false, copyGiven := none }
#guard !barred { firing with onSubjectOfComplaint := false, investigated := false }
#guard !barred { firing with agreement := some goodAgreement, copyGiven := none }
#guard !barred { firing with complaint := { signed with filed := date 2005 8 31 }, copyGiven := none }

def unsigned : Complaint := { signed with inWriting := false, signedByMaker := false }

-- An unsigned complaint bars action on its subject matter, and nothing else.
#guard barred { firing with complaint := unsigned, action := .reprimand }
#guard !barred { firing with complaint := unsigned, action := .reprimand,
                             onSubjectOfComplaint := false, copyGiven := none }
#guard !barred { firing with complaint := unsigned, onSubjectOfComplaint := false, copyGiven := none }
-- Action taken before the complaint is filed (November 2) is not reached.
#guard !barred { firing with action := .reprimand, onSubjectOfComplaint := false,
                             actionDay := date 2026 10 1, copyGiven := none }
#guard !barred { firing with actionDay := date 2026 11 1, copyGiven := none, investigated := false }
#guard barred { firing with actionDay := date 2026 11 2, copyGiven := none }

/-- The copy reaches the officer before the action, but not within a reasonable
time after the complaint was filed. -/
def lateFiring : Discipline := { firing with copyWithinReasonableTime := false }

#guard s023a firing && !s023a lateFiring && !s023a { firing with copyGiven := none }

/-- A copy given late, but before the action, satisfies (b) even though (a) was
broken; the text states no consequence for breaking (a) alone. -/
theorem late_copy_satisfies_b :
    s023a lateFiring = false ∧ s023b lateFiring = true ∧ barred lateFiring = false := by decide

/-- Whether the copy came within a reasonable time never changes `barred`. -/
theorem barred_ignores_reasonable_time (x : Discipline) (r : Bool) :
    barred { x with copyWithinReasonableTime := r } = barred x := rfl

/-- Nothing is barred by a complaint not yet filed. -/
theorem nothing_barred_before_complaint (x : Discipline) (h : x.actionDay < x.complaint.filed) :
    barred x = false := by
  have hf : filedByAction x = false := decide_eq_false (Nat.not_le.mpr h)
  simp [barred, s023b, s023c, hf]

/-- An oral or unsigned complaint bars no discipline on other grounds. -/
theorem unsigned_unrelated_not_barred (x : Discipline) (h : s022 x.complaint = false)
    (hu : x.onSubjectOfComplaint = false) : barred x = false := by
  simp [barred, s023b, s023c, h, hu]

/-- A fire fighter employed by the state is within the subchapter, but is not
among the officers § 614.023(a) names. -/
theorem state_fire_fighter_gap :
    s021 .stateFireFighter none = true ∧ s023aOfficer .stateFireFighter = false := by decide

/-- (c) adds nothing for discipline short of indefinite suspension or
termination. -/
theorem lesser_action_needs_no_investigation (x : Discipline)
    (h₁ : x.action ≠ .indefiniteSuspension) (h₂ : x.action ≠ .termination) : s023c x = true := by
  simp [s023c, h₁, h₂]

/-- Who the complainant is does not matter to § 614.022. -/
theorem victim_not_required (c : Complaint) (v : Bool) : s022 { c with makerIsVictim := v } = s022 c := rfl

end S614

/-! ## Questions the text leaves to case law -/

namespace CaseLaw

def containedElsewhere : OpenQuestion where
  sections := [(.GV, "411.081"), (.GV, "411.083")]
  question := "Does § 411.081(a) take information out of the subchapter wherever it is held, if it \
    is also contained in a listed public source, or only as taken from that source?"
  assumed := "Only as taken from that source (`S411_081.Source`)."

theorem containedElsewhere_settled : Settled containedElsewhere := sorry

def originalEntryQualifiers : OpenQuestion where
  sections := [(.GV, "411.081"), (.GV, "311.005")]
  question := "In § 411.081(a)(2), must every original record of entry be chronological and \
    required to be public, or do those words describe only the police blotters given as an example?"
  assumed := "They describe only the example (`S411_081.a2`)."

theorem originalEntryQualifiers_settled : Settled originalEntryQualifiers := sorry

def confirmationCrossReference : OpenQuestion where
  sections := [(.GV, "411.081")]
  question := "§ 411.081(c) asks for data \"excluded by Subsection (b)\", but the excluded sources \
    are listed in Subsection (a). Which does it mean?"
  assumed := "Subsection (b), as written (`S411_081.c`), which leaves (c) adding nothing."

theorem confirmationCrossReference_settled : Settled confirmationCrossReference := sorry

def firstViolationPerEntity : OpenQuestion where
  sections := [(.GV, "411.209")]
  question := "Is the \"first violation\" of § 411.209(b) counted once for the agency or \
    subdivision, or afresh for each place, sign or complaint?"
  assumed := "Once for the entity (`S411_209.b`)."

theorem firstViolationPerEntity_settled : Settled firstViolationPerEntity := sorry

def suitAgainstRepeatViolator : OpenQuestion where
  sections := [(.GV, "411.209")]
  question := "§ 411.209(g) allows suit if the violation is not cured within the period of (f)(3), \
    but (f)(3) gives an entity already held liable no such period. When may it be sued?"
  assumed := "Once the notice is received (`S411_209.g`)."

theorem suitAgainstRepeatViolator_settled : Settled suitAgainstRepeatViolator := sorry

def equitableReliefConditions : OpenQuestion where
  sections := [(.GV, "411.209")]
  question := "Must the attorney general meet the conditions for a penalty suit before petitioning \
    for mandamus or other equitable relief under § 411.209(g)?"
  assumed := "Yes (`S411_209.gEquitable`)."

theorem equitableReliefConditions_settled : Settled equitableReliefConditions := sorry

def chargesWhenHearingRequested : OpenQuestion where
  sections := [(.GV, "551.071"), (.GV, "551.074")]
  question := "An officer facing charges has asked for a public hearing under § 551.074(b). May the \
    governmental body still discuss the charges privately with its attorney under § 551.071?"
  assumed := "Yes, where the consultation is about the litigation (`S551_071.permitted`)."

def chargesWhenHearingRequested_ruling : Ruling chargesWhenHearingRequested where
  citation := "Markowski v. City of Marlin, 940 S.W.2d 720, 725 (Tex. App.—Waco 1997, writ denied)"
  opinion := 1781249
  court := .appeals
  words := "we hold that when a pending lawsuit involves unresolved charges or complaints about an \
    officer or employee, it is permissible for the council to discuss those charges with its \
    attorney as long as the discussion relates to the lawsuit."
  holding := "A request for a public hearing does not stop a private consultation about a pending \
    suit that involves the same charges."
  changed := false
  currency := "§§ 551.071 and 551.074 are unchanged since their codification in 1993."

def pendingInvestigation : OpenQuestion where
  sections := [(.GV, "552.108")]
  question := "Does a pending investigation count as one that \"did not result in conviction or \
    deferred adjudication\" under § 552.108(a)(2) and (b)(2)?"
  assumed := "No; a pending matter is excepted under (1) if release would interfere \
    (`S552_108.onlyUnsuccessful`)."

theorem pendingInvestigation_settled : Settled pendingInvestigation := sorry

def consentAndInternalNotations : OpenQuestion where
  sections := [(.GV, "552.108")]
  question := "§ 552.108(c-1) lifts only Subsection (a)(2), yet speaks of \"records, or \
    notations\". Does it also lift (b)(2)?"
  assumed := "No (`S552_108.b2`)."

theorem consentAndInternalNotations_settled : Settled consentAndInternalNotations := sorry

def nobodyToConsent : OpenQuestion where
  sections := [(.GV, "552.108")]
  question := "Is § 552.108(c-1)(2) met when no living, capable person is described or depicted, \
    for instance when the only one is a dead peace officer whom (c-1)(1) leaves out?"
  assumed := "Yes, by its words (`S552_108.c1_2`)."

theorem nobodyToConsent_settled : Settled nobodyToConsent := sorry

def survivingSpouse : OpenQuestion where
  sections := [(.GV, "552.108"), (.GV, "573.024")]
  question := "Is a deceased victim's surviving spouse a \"family member\" under § 552.108(h)(1) \
    when no child of the marriage is living, given that § 573.024(b) ends affinity on a spouse's death?"
  assumed := "Yes (`S552_108.h1`)."

theorem survivingSpouse_settled : Settled survivingSpouse := sorry

def formerArticleReports : OpenQuestion where
  sections := [(.GV, "552.108")]
  question := "From April 1, 2027, is a report made under former article 49.25 still a \"medical \
    examiner's report\" under § 552.108(h)(2)?"
  assumed := "Yes (`S552_108.h2`)."

theorem formerArticleReports_settled : Settled formerArticleReports := sorry

def whoMakesTheComplaint : OpenQuestion where
  sections := [(.GV, "614.022"), (.GV, "614.023")]
  question := "Must the signed complaint be the victim's own, or may another person who makes the \
    complaint, such as a supervisor, sign it? (Guthery v. Taylor, 112 S.W.3d 715 (Tex. App.—\
    Houston [14th Dist.] 2003), required the victim's. The Supreme Court of Texas rejected that \
    limit in Colorado County v. Staff, 510 S.W.3d 435 (Tex. 2017).)"
  assumed := "Anyone who makes the complaint (`S614.s022`)."

def whoMakesTheComplaint_ruling : Ruling whoMakesTheComplaint where
  citation := "Harris County Appraisal District v. Texas Workforce Commission, 519 S.W.3d 113, 121 \
    (Tex. 2017) (restating Colorado County v. Staff, 510 S.W.3d 435, 452-54 (Tex. 2017))"
  opinion := 5287090
  court := .highest
  words := "we went on to reason that although the two words are similar, the special definition of \
    “complainant” in section 143.123(a)(1) should not limit the definition of “person making the \
    complaint” in section 614.022 because doing so would frustrate the Legislature’s intent in \
    enacting the later statute."
  holding := "The signer need not be the victim: \"person making the complaint\" is not limited by \
    the victim-only definition of \"complainant\" in Local Government Code § 143.123(a)(1)."
  changed := false
  currency := "§ 614.022 has not been amended since 2005. Colorado County v. Staff is not on disk; \
    the words are the Supreme Court's later account of its own holding there."

def stateFireFighter : OpenQuestion where
  sections := [(.GV, "614.021"), (.GV, "614.023")]
  question := "§ 614.021(a)(2) reaches fire fighters employed by the state. Does § 614.023, which \
    names a fire fighter \"appointed or employed by a political subdivision\", protect them?"
  assumed := "No (`S614.s023aOfficer`)."

theorem stateFireFighter_settled : Settled stateFireFighter := sorry

def copyBeforeAction : OpenQuestion where
  sections := [(.GV, "614.023")]
  question := "Must the copy required by § 614.023(b) be given before the disciplinary action, or \
    is it enough that it is given at some time? Does a copy given before the action, but not within \
    the reasonable time of (a), satisfy (b)?"
  assumed := "It must be given no later than the day of the action, and one late under (a) counts \
    (`S614.s023b`)."

theorem copyBeforeAction_settled : Settled copyBeforeAction := sorry

def unrelatedDiscipline : OpenQuestion where
  sections := [(.GV, "614.023")]
  question := "Does § 614.023(b) bar discipline on grounds unrelated to a pending signed complaint \
    until the officer has a copy of it?"
  assumed := "Yes, by its words, since only (c) says \"based on the subject matter of the \
    complaint\" (`S614.s023b`)."

theorem unrelatedDiscipline_settled : Settled unrelatedDiscipline := sorry

def unsignedComplaint : OpenQuestion where
  sections := [(.GV, "614.022"), (.GV, "614.023")]
  question := "What does an oral or unsigned complaint bar, when § 614.023(b) speaks only of a copy \
    of \"the signed complaint\": discipline based on its subject matter, all discipline, or none?"
  assumed := "Discipline based on its subject matter, and no other (`S614.s023b`)."

theorem unsignedComplaint_settled : Settled unsignedComplaint := sorry

def complaintAfterAction : OpenQuestion where
  sections := [(.GV, "614.022"), (.GV, "614.023")]
  question := "Do § 614.023(b) and (c) reach disciplinary action already taken when a complaint on \
    the same subject is filed?"
  assumed := "No: only a complaint filed by the day of the action (`S614.filedByAction`)."

theorem complaintAfterAction_settled : Settled complaintAfterAction := sorry

end CaseLaw

end TxLaw.Rules.GV.MeetingsRecordsAndCriminalHistory
