import TxLaw.Rules.Core
import TxLaw.Rules.GV.ContemptAndBusinessCourt
import TxLaw.Rules.CR.ChargingLanguageAndAppealJudgments

/-!
# Government Code §§ 21.001, 22.108, 25A.006, 25.1032, 30.00014, 30.00027

Courts' inherent powers, the criminal appellate rules, filing in and removal to
the business court, the Harris County civil courts at law, and appeals from
municipal courts of record. Written from the official text, current through 2025.

**Modelled.**

* § 21.001(a)–(c): the powers a court has, its duty to control proceedings, and
  when a judge may ask a person to remove religious apparel.
* § 22.108(a)–(c): the Court of Criminal Appeals' rulemaking power, its limit,
  how long a rule lasts, filing and publication.
* § 25A.006(a)–(g) and (i)–(l): venue pleading, dismissal, transfer, removal,
  remand, the notice deadline, and the county of a jury trial (with
  § 25A.015(b)–(e)); § 25A.021 for older actions.
* § 25.1032(a), (c), (d), (f), (i), (j), (l): jurisdiction, eminent domain,
  salaries, dockets and fees.
* § 30.00014(a)–(e) and (g): who may appeal and to which court, what the appeal
  is decided on, the motion for new trial, the notice of appeal, custody and the
  transcript fee; with the appeal bond of § 30.00015, which a defendant not in
  custody must also file.
* § 30.00027(a)–(b): the further appeal to a court of appeals.

**Dates.**

* § 25A.006 reaches only civil actions "commenced on or after September 1,
  2024" (H.B. 19, § 8; H.B. 40, § 72). H.B. 40 rewrote (a) and (f) from
  September 1, 2025; both texts are modelled, chosen by the day of the filing.
* § 25.1032(c) said "regardless of the amount in controversy" for a petition
  filed before September 1, 2015 (H.B. 2536, 84th Leg., § 2). H.B. 2536 also
  prints (d) as added; (d) is modelled as it reads now. The amount of
  § 25.0003(c) is taken by the day of filing: $200,000, then $250,000 from
  September 1, 2020 (S.B. 2342, §§ 36–37), then $325,000 from December 4, 2025
  (H.B. 16, 89th Leg., 2nd C.S., § 2.19). Amounts before 2015 are not used.
* § 30.00027(a)(2) applies to an appeal "pending or filed on or after" June 17,
  2011 (S.B. 480, § 6).
* § 30.00014(g) also charged the clerk's record for an offense begun before
  January 1, 2020 (S.B. 346, §§ 4.15, 5.01).

**Not modelled.**

* § 21.001: what is "necessary" or "religious apparel" (findings), and powers a
  court has apart from this section.
* § 22.108: which rules the court has adopted.
* § 25A.006(h), which only makes a filing subject to Civ. Prac. & Rem. Code
  § 10.001; the Supreme Court's removal rules; which counties are in which
  division (§ 25A.003) and which divisions operate (findings).
* § 25.1032(b), (e), (g), (h), (k), repealed. Jurisdiction that other law gives
  (§ 25.0003 and the county courts' general jurisdiction).
* § 30.00014(f), repealed in 2019 (the old text, for older offenses, is not
  modelled). The record, briefs, disposition and certificate
  (§§ 30.00016–30.00026), except the four dispositions. The State's time to
  appeal (art. 44.01(d)).
* § 30.00014(e) sends a defendant in custody to Code Crim. Proc. art. 44.13,
  which is not in the code as downloaded; only "the notice of appeal is given"
  is modelled.
* § 30.00001(c): a specific provision for a particular municipality controls
  over this subchapter. Those provisions are not read, nor are the appeal rules
  of Code Crim. Proc. ch. 45A (art. 45A.203 dates the bond of an appeal from a
  justice or municipal court from the judgment; § 30.00015 is followed here).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.CourtJurisdictionAndProceedings

open TxLaw.Rules
open TxLaw.Rules.GV.ContemptAndBusinessCourt (BClaim s004b_list reachesAction)

def cites : List (Code × String) :=
  [(.GV, "21.001"), (.GV, "22.108"), (.GV, "25A.004"), (.GV, "25A.006"), (.GV, "25A.015"),
   (.GV, "25A.021"), (.GV, "25.0003"), (.GV, "25.0006"), (.GV, "25.0008"), (.GV, "25.1032"),
   (.GV, "30.00001"), (.GV, "30.00002"), (.GV, "30.00014"), (.GV, "30.00015"),
   (.GV, "30.00024"), (.GV, "30.00027"), (.GV, "311.014"), (.CR, "4.03"), (.CR, "44.01"),
   (.PR, "21.001"), (.PR, "21.013")]

#guard citesExist cites

/-- § 311.014(b): a day that is "a Saturday, Sunday, or legal holiday". -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- § 311.014(a)–(b): the last day of `n` days after `from_`. -/
def lastDay (holiday : Holidays) (from_ : Day) (n : Nat) : Day :=
  (from_.plus n).rollPast (closed holiday)

/-! ## § 21.001: inherent power and duty of courts -/

/-- What (a) asks about a power a court means to use. -/
structure Power where
  /-- It is a writ or order. -/
  writOrOrder : Bool := false
  /-- "necessary for the exercise of its jurisdiction" -/
  necessaryToExerciseJurisdiction : Bool := false
  /-- "necessary for ... the enforcement" of an order of the court. -/
  necessaryToEnforceAnOrder : Bool := false
  /-- The order enforced is one of its "lawful orders". -/
  thatOrderIsLawful : Bool := false
  /-- "necessary ... in aid of its jurisdiction" -/
  necessaryInAid : Bool := false
  /-- "or proper in aid of its jurisdiction" -/
  properInAid : Bool := false
  deriving DecidableEq, Repr

/-- (a): "A court has all powers necessary for the exercise of its jurisdiction
and the enforcement of its lawful orders, including authority to issue the writs
and orders necessary or proper in aid of its jurisdiction." "Or proper" is said
of writs and orders only. -/
def s21001a (p : Power) : Bool :=
  p.necessaryToExerciseJurisdiction ||
    (p.necessaryToEnforceAnOrder && p.thatOrderIsLawful) ||
    (p.writOrOrder && (p.necessaryInAid || p.properInAid))

#guard s21001a { writOrOrder := true, properInAid := true }
#guard !s21001a { properInAid := true }
#guard s21001a { necessaryToEnforceAnOrder := true, thatOrderIsLawful := true }
#guard !s21001a { necessaryToEnforceAnOrder := true }

/-- How the proceedings are run. -/
structure Proceedings where
  dignity : Bool
  orderly : Bool
  expeditious : Bool
  /-- "so that justice is done" -/
  justiceDone : Bool
  deriving DecidableEq, Repr

/-- (b): "A court shall require that proceedings be conducted with dignity and
in an orderly and expeditious manner and control the proceedings so that justice
is done." All four are the court's duty; the text ranks none above another. -/
def s21001b_met (p : Proceedings) : Bool := p.dignity && p.orderly && p.expeditious && p.justiceDone

#guard s21001b_met ⟨true, true, true, true⟩ && !s21001b_met ⟨true, true, true, false⟩

/-- Who objects to the apparel. -/
inductive Objector where
  /-- "a party in the proceeding" -/
  | party
  | someoneElse
  /-- Nobody: the judge raises it. -/
  | nobody
  deriving DecidableEq, Repr

/-- A way the judge might go on without removal. -/
structure Alternative where
  reasonable : Bool
  /-- (3)(A): "assure a fair hearing" -/
  assuresFairHearing : Bool
  /-- (3)(B): "protect the fair administration of justice" -/
  protectsAdministration : Bool
  deriving DecidableEq, Repr

/-- What (c) asks before a judge "may ... request that a person remove an item
of religious apparel". -/
structure ApparelRequest where
  duringCourtProceeding : Bool := true
  objector : Objector
  /-- (2)(A): the judge concludes the apparel "will interfere with" "the
  objecting party's right to a fair hearing". -/
  interferesWithObjectorsFairHearing : Bool := false
  /-- (2)(B): or with "the proper administration of justice". -/
  interferesWithAdministration : Bool := false
  alternatives : List Alternative := []
  deriving DecidableEq, Repr

/-- (c)(3): "no reasonable alternative exists under which the judge may: (A)
assure a fair hearing; and (B) protect the fair administration of justice". An
alternative counts only if it does both. -/
def noReasonableAlternative (r : ApparelRequest) : Bool :=
  !r.alternatives.any fun a => a.reasonable && a.assuresFairHearing && a.protectsAdministration

/-- (c): may the judge ask? Outside a court proceeding the subsection forbids
nothing. Inside one, only if (1), (2) and (3) all hold. -/
def s21001c_mayRequest (r : ApparelRequest) : Bool :=
  !r.duringCourtProceeding ||
    (r.objector == .party &&
      (r.interferesWithObjectorsFairHearing || r.interferesWithAdministration) &&
      noReasonableAlternative r)

def veil : ApparelRequest := { objector := .party, interferesWithObjectorsFairHearing := true }

#guard s21001c_mayRequest veil
#guard s21001c_mayRequest
  { veil with interferesWithObjectorsFairHearing := false, interferesWithAdministration := true }
#guard !s21001c_mayRequest { veil with objector := .nobody }
#guard !s21001c_mayRequest { veil with objector := .someoneElse }
#guard !s21001c_mayRequest { veil with alternatives := [⟨true, true, true⟩] }
-- an alternative that assures a fair hearing but does not protect the administration of justice
#guard s21001c_mayRequest { veil with alternatives := [⟨true, true, false⟩] }

/-- **Without a party's objection the judge may not ask, whatever the judge
concludes.** -/
theorem no_party_objection_no_request (r : ApparelRequest) (h : r.duringCourtProceeding = true)
    (ho : r.objector ≠ .party) : s21001c_mayRequest r = false := by
  have : (r.objector == Objector.party) = false := by
    cases hr : r.objector <;> simp_all <;> decide
  simp [s21001c_mayRequest, h, this]

/-! ## § 22.108: rules of appellate procedure in criminal cases -/

inductive Stage where
  | pretrial | trial | posttrial | appellate | review
  deriving DecidableEq, Repr

structure CourtRule where
  criminalCase : Bool := true
  stage : Stage
  /-- What it does to "the substantive rights of a litigant". -/
  abridges : Bool := false
  enlarges : Bool := false
  modifies : Bool := false
  deriving DecidableEq, Repr

/-- (a): "rulemaking power to promulgate rules of posttrial, appellate, and
review procedure in criminal cases except that its rules may not abridge,
enlarge, or modify the substantive rights of a litigant." -/
def s22108a (r : CourtRule) : Bool :=
  r.criminalCase && (r.stage == .posttrial || r.stage == .appellate || r.stage == .review) &&
    !(r.abridges || r.enlarges || r.modifies)

#guard s22108a { stage := .appellate } && s22108a { stage := .posttrial }
#guard !s22108a { stage := .trial } && !s22108a { stage := .appellate, criminalCase := false }
#guard !s22108a { stage := .appellate, enlarges := true }

structure Adopted where
  /-- The time "the court of criminal appeals considers expedient". -/
  effective : Day
  /-- The day the legislature disapproved, modified or changed it. -/
  legislatureActed : Option Day := none
  /-- The day the court's own later amendment replaced it. -/
  courtAmended : Option Day := none
  /-- The clerk filed it "with the secretary of state". -/
  filedWithSecretaryOfState : Bool := true
  inTexasRegister : Bool := true
  inBarJournal : Bool := true
  deriving DecidableEq, Repr

/-- (b): is the rule, in the form adopted, in effect on `d`? It is effective
when the court says and remains "unless and until disapproved, modified, or
changed by the legislature"; the court may also amend it "from time to time".

A choice: the rule is gone on the day of the change, not the day after
(`CaseLaw.dayOfRuleChange`). -/
def s22108b_inEffect (r : Adopted) (d : Day) : Bool :=
  decide (r.effective ≤ d) && r.legislatureActed.all (fun x => decide (d < x)) &&
    r.courtAmended.all (fun x => decide (d < x))

/-- (b), last sentence: the clerk "shall file with the secretary of state". -/
def s22108b_filed (r : Adopted) : Bool := r.filedWithSecretaryOfState

/-- (c): "shall be published in the Texas Register and in the Texas Bar
Journal": both. -/
def s22108c (r : Adopted) : Bool := r.inTexasRegister && r.inBarJournal

def trapRule : Adopted := { effective := date 1997 9 1 }

#guard s22108b_inEffect trapRule (date 1997 9 1) && !s22108b_inEffect trapRule (date 1997 8 31)
#guard !s22108b_inEffect { trapRule with legislatureActed := some (date 2026 1 1) } (date 2026 1 1)
#guard s22108b_inEffect { trapRule with legislatureActed := some (date 2026 1 1) } (date 2025 12 31)
#guard s22108c trapRule && !s22108c { trapRule with inBarJournal := false }
#guard s22108b_filed trapRule

/-- **A rule stays in effect for good unless the legislature or the court acts.** -/
theorem rule_lasts (r : Adopted) (d : Day) (h : r.effective ≤ d) (hl : r.legislatureActed = none)
    (hc : r.courtAmended = none) : s22108b_inEffect r d = true := by
  simp [s22108b_inEffect, h, hl, hc]

/-! ## § 25A.006: filing in, removal to and remand from the business court -/

/-- The two texts of (a) and (f). -/
inductive Text25A where
  /-- H.B. 19 (2023). -/
  | hb19
  /-- As H.B. 40 amended it, from September 1, 2025. -/
  | hb40
  deriving DecidableEq, Repr

def textOn (filed : Day) : Text25A := if date 2025 9 1 ≤ filed then .hb40 else .hb19

#guard textOn (date 2025 8 31) == .hb19 && textOn (date 2025 9 1) == .hb40

/-- How venue is said to be established. -/
inductive VenueBasis where
  /-- (1) "law" -/
  | law
  /-- (2) "a party's governing documents", with the claim of the action. -/
  | governingDocuments (claim : BClaim)
  /-- (3) "a written contract, if the contract specifies a county as venue for
  the action" -/
  | writtenContract (specifiesCounty : Bool)
  deriving DecidableEq, Repr

/-- "an action described by Section 25A.004(b)(2), (4), (5), or (7)". -/
def governingDocumentsAction (c : BClaim) : Bool :=
  s004b_list c && match c with
    | .governance | .byOrganizationOrOwner .. | .breachOfDuty .. | .businessOrganizationsCode => true
    | _ => false

/-- (a), last sentence: "Venue may be established as provided by" (1)–(3). The
2023 text had only law and the contract. -/
def s006a_basis (t : Text25A) : VenueBasis → Bool
  | .law => true
  | .governingDocuments c => t == .hb40 && governingDocumentsAction c
  | .writtenContract s => s

structure Filing where
  /-- "within the jurisdiction of the business court" (§ 25A.004) -/
  withinJurisdiction : Bool
  /-- Facts are pleaded "to establish venue in a county in a division of the
  business court". -/
  pleadsVenueInADivision : Bool
  basis : VenueBasis := .law
  filed : Day
  deriving DecidableEq, Repr

/-- (a): an action "may be filed in the business court" if within its
jurisdiction, and the party filing "must plead facts to establish venue". The
filing commences the action, which H.B. 19 § 8 reaches only from September 1,
2024 (an older one goes by `s021a`). -/
def s006a (f : Filing) : Bool :=
  reachesAction f.filed && f.withinJurisdiction && f.pleadsVenueInADivision &&
    s006a_basis (textOn f.filed) f.basis

#guard s006a ⟨true, true, .governingDocuments .governance, date 2025 9 1⟩
#guard s006a ⟨true, true, .law, date 2024 9 1⟩ && !s006a ⟨true, true, .law, date 2024 8 31⟩
#guard !s006a ⟨true, true, .governingDocuments .governance, date 2025 8 31⟩
-- a derivative proceeding is (b)(1), which (2) does not list
#guard !s006a ⟨true, true, .governingDocuments (.derivative .corporation true), date 2025 9 1⟩
#guard !s006a_basis .hb40 (.governingDocuments (.securities .organization))
#guard s006a_basis .hb19 (.writtenContract true) && !s006a_basis .hb40 (.writtenContract false)

/-- How the action came before the business court. -/
inductive Arrival where
  | filedThere
  /-- By a party's notice under (d). -/
  | removed
  /-- By the presiding judge of the region under (k). -/
  | transferredByPresidingJudge
  deriving DecidableEq, Repr

/-- The option "of the party filing the action" under (b). -/
inductive FilerOption where
  | transfer | dismiss
  deriving DecidableEq, Repr

inductive Disposition where
  | stays
  /-- Transfer to another division of the business court. -/
  | toDivision
  /-- To "a district court or county court at law in a county of proper venue". -/
  | toDistrictOrCountyCourtAtLaw
  | dismissedWithoutPrejudice
  /-- Remand "to the court in which the action was originally filed". -/
  | remanded
  deriving DecidableEq, Repr

/-- (b): "the court shall, at the option of the party filing the action:
(1) transfer the action ...; or (2) dismiss the action without prejudice". -/
def s006b (o : FilerOption) : Disposition :=
  match o with
  | .transfer => .toDistrictOrCountyCourtAtLaw
  | .dismiss => .dismissedWithoutPrejudice

/-- (b) and (d), second sentence: what happens when the business court does not
have jurisdiction.

A choice: (b)'s words reach every such action, but a removed one is remanded, by
the particular words of (d) (`CaseLaw.removedLackingJurisdiction`). An action
transferred under (k) falls under (b). -/
def noJurisdiction : Arrival → FilerOption → Disposition
  | .removed, _ => .remanded
  | .filedThere, o | .transferredByPresidingJudge, o => s006b o

/-- **(b) and (d) give two answers for a removed action**, whichever option the
party who first filed would take. -/
theorem removed_two_answers (o : FilerOption) : s006b o ≠ noJurisdiction .removed o := by
  cases o <;> decide

/-- A county of proper venue for the action. -/
structure ProperCounty where
  inAssignedDivision : Bool
  inOperatingDivision : Bool
  deriving DecidableEq, Repr

/-- (c): after assignment to a division, by the counties of proper venue. There
is no option to dismiss here. -/
def s006c (proper : List ProperCounty) : Disposition :=
  if proper.any (·.inAssignedDivision) then .stays
  else if proper.any (·.inOperatingDivision) then .toDivision
  else .toDistrictOrCountyCourtAtLaw

#guard s006c [⟨true, true⟩] == .stays
#guard s006c [⟨false, true⟩] == .toDivision
#guard s006c [⟨false, false⟩] == .toDistrictOrCountyCourtAtLaw

/-- The court the action was filed in. -/
inductive FromCourt where
  | district | countyCourtAtLaw
  /-- A justice, county, probate or other court. -/
  | other
  deriving DecidableEq, Repr

structure Origin where
  court : FromCourt := .district
  countyOfProperVenue : Bool := true
  countyInOperatingDivision : Bool := true
  deriving DecidableEq, Repr

/-- (e): "A party to an action filed in a district court or county court at law
in a county of proper venue that is not within an operating division of the
business court or the judge of the court in which the action is filed may not
remove or transfer the action to the business court." -/
def s006e_barred (o : Origin) : Bool := o.countyOfProperVenue && !o.countyInOperatingDivision

#guard s006e_barred { countyInOperatingDivision := false }
-- the words reach only a county of proper venue
#guard !s006e_barred { countyInOperatingDivision := false, countyOfProperVenue := false }

/-- (d), first sentence, with (e) and the act's reach: "A party to an action
filed in a district court or county court at law that is within the jurisdiction
of the business court may remove the action". -/
def s006d_mayRemove (commenced : Day) (o : Origin) (withinJurisdiction : Bool) : Bool :=
  reachesAction commenced && (o.court == .district || o.court == .countyCourtAtLaw) &&
    withinJurisdiction && !s006e_barred o

#guard s006d_mayRemove (date 2024 9 1) {} true
#guard !s006d_mayRemove (date 2024 8 31) {} true
#guard !s006d_mayRemove (date 2025 1 1) { court := .other } true
#guard !s006d_mayRemove (date 2025 1 1) { countyInOperatingDivision := false } true

/-- § 25A.021(a): an action "commenced before September 1, 2024" within the
court's jurisdiction "may be transferred to and heard by the business court on
an agreed motion of a party and permission of the business court". In effect
from September 1, 2025; it "expires September 1, 2035" (b). -/
def s021a (today commenced : Day) (withinJurisdiction agreedMotion permission : Bool) : Bool :=
  decide (date 2025 9 1 ≤ today) && decide (today < date 2035 9 1) &&
    !reachesAction commenced && withinJurisdiction && agreedMotion && permission

#guard s021a (date 2026 1 1) (date 2024 8 31) true true true
#guard !s021a (date 2026 1 1) (date 2024 9 1) true true true
#guard !s021a (date 2035 9 1) (date 2024 8 31) true true true
#guard !s021a (date 2025 8 31) (date 2024 8 31) true true true

/-! ### (f): the notice of removal -/

/-- Service of process on the party requesting removal. -/
inductive Service where
  | served (on : Day)
  /-- To be served, and not yet. -/
  | notYetServed
  /-- A party that is not served at all, as a plaintiff is not. -/
  | neverServed
  deriving DecidableEq, Repr

/-- "an application for temporary injunction" -/
structure TempInjunction where
  filed : Day
  /-- The day it was "granted, denied, or denied as a matter of law". -/
  decided : Option Day := none
  deriving DecidableEq, Repr

structure Notice25A where
  agreedByAllParties : Bool := false
  /-- Filed "during the pendency of the action". -/
  duringPendency : Bool := true
  service : Service
  /-- The party "discovered, or reasonably should have discovered, facts
  establishing the business court's jurisdiction". -/
  discovered : Day
  injunction : Option TempInjunction := none
  filed : Day
  deriving DecidableEq, Repr

/-- (f)(1): the last day. `none`: the period has not begun. The 2023 text
counted from discovery alone; H.B. 40 counts from "the later of" service and
discovery.

A choice: for a party that is never served, the later of the two is the date of
discovery (`CaseLaw.plaintiffNeverServed`). -/
def s006f1_lastDay (holiday : Holidays) (n : Notice25A) : Option Day :=
  match textOn n.filed, n.service with
  | .hb19, _ => some (lastDay holiday n.discovered 30)
  | .hb40, .served s => some (lastDay holiday (s.later n.discovered) 30)
  | .hb40, .notYetServed => none
  | .hb40, .neverServed => some (lastDay holiday n.discovered 30)

/-- (f)(2): the application "is pending on the date the party ... discovered"
the facts.

A choice: one decided that very day was still pending on it
(`CaseLaw.decidedOnDiscoveryDay`). -/
def injunctionPending (n : Notice25A) : Bool :=
  n.injunction.any fun t =>
    decide (t.filed ≤ n.discovered) && t.decided.all (fun d => decide (n.discovered ≤ d))

/-- (f)(2): "not later than the 30th day after the date the application is
granted, denied, or denied as a matter of law". Undecided, the period has not
begun. -/
def s006f2_met (holiday : Holidays) (n : Notice25A) : Bool :=
  injunctionPending n && n.injunction.any fun t =>
    t.decided.all fun d => decide (n.filed ≤ lastDay holiday d 30)

def s006f1_met (holiday : Holidays) (n : Notice25A) : Bool :=
  (s006f1_lastDay holiday n).all fun d => decide (n.filed ≤ d)

/-- (f): is the notice timely? "A party may file an agreed notice of removal at
any time during the pendency of the action. If all parties ... have not agreed",
it must be filed within (1) "or" (2).

A choice: "or" lets a party with a pending application meet either
(`CaseLaw.injunctionDisplacesFirstPeriod`). -/
def s006f (holiday : Holidays) (n : Notice25A) : Bool :=
  n.duringPendency && (n.agreedByAllParties || s006f1_met holiday n || s006f2_met holiday n)

/-- Served Monday 5 January 2026, facts known then. The 30th day is Wednesday
4 February. -/
def served : Notice25A :=
  { service := .served (date 2026 1 5), discovered := date 2026 1 5, filed := date 2026 2 4 }

#guard s006f noHolidays served && !s006f noHolidays { served with filed := date 2026 2 5 }
#guard s006f noHolidays { served with filed := date 2026 2 5, agreedByAllParties := true }
-- later discovery moves the day; so does later service
#guard s006f noHolidays { served with discovered := date 2026 1 6, filed := date 2026 2 5 }
#guard s006f noHolidays { served with service := .served (date 2026 1 6), filed := date 2026 2 5 }
-- a 30th day on Saturday 7 February runs to Monday the 9th
#guard s006f noHolidays
  { served with discovered := date 2026 1 8, filed := date 2026 2 9 }
-- an application pending when discovered: 30 days from the ruling
#guard s006f noHolidays
  { served with injunction := some { filed := date 2026 1 2, decided := some (date 2026 3 2) },
                filed := date 2026 4 1 }
#guard !s006f noHolidays
  { served with injunction := some { filed := date 2026 1 2, decided := some (date 2026 3 2) },
                filed := date 2026 4 2 }
-- filed after discovery: (2) does not reach it
#guard !s006f noHolidays
  { served with injunction := some { filed := date 2026 1 6, decided := some (date 2026 3 2) },
                filed := date 2026 4 1 }
-- the 2023 text counted from discovery even if service came later
#guard !s006f noHolidays
  { service := .served (date 2025 3 1), discovered := date 2025 1 6, filed := date 2025 3 3 }
#guard s006f noHolidays
  { service := .served (date 2025 10 1), discovered := date 2025 8 1, filed := date 2025 10 31 }

/-- **An agreed notice is timely at any time while the action is pending.** -/
theorem agreed_any_time (holiday : Holidays) (n : Notice25A) (ha : n.agreedByAllParties = true)
    (hp : n.duringPendency = true) : s006f holiday n = true := by
  simp [s006f, ha, hp]

/-- (g): "filed with the business court and the court in which the action was
originally filed": both. -/
def s006g (withBusinessCourt withOriginalCourt : Bool) : Bool := withBusinessCourt && withOriginalCourt

#guard s006g true true && !s006g true false && !s006g false true

/-- (i): "Removal ... is not subject to the statutes or rules governing the due
order of pleading": what was filed first never bars removal under those rules. -/
def s006i_barredByDueOrder (_otherPleadingFiledFirst : Bool) : Bool := false

inductive Defense where
  | defectInVenue | noPersonalJurisdiction
  deriving DecidableEq, Repr

/-- (j): removal "does not waive a defect in venue or constitute an appearance
to determine personal jurisdiction". -/
def s006j_waivedByRemoval (_ : Defense) : Bool := false

#guard !s006i_barredByDueOrder true && !s006j_waivedByRemoval .defectInVenue

structure JudgeRequest where
  /-- The day the civil action was commenced. -/
  commenced : Day
  origin : Origin := {}
  withinJurisdiction : Bool
  /-- "The judge shall notify all parties of the transfer request" -/
  partiesNotified : Bool := true
  /-- A hearing was requested and held. -/
  hearingHeld : Bool
  /-- "the transfer will facilitate the fair and efficient administration of
  justice" -/
  findsFacilitates : Bool
  deriving DecidableEq, Repr

/-- (k), with (e) and the act's reach (H.B. 19 § 8): may the presiding judge
transfer the action? Notice is the requesting judge's duty; the power is
conditioned on the hearing and finding. An older action comes only by
§ 25A.021(a), on an agreed motion (`s021a`). -/
def s006k_mayTransfer (r : JudgeRequest) : Bool :=
  reachesAction r.commenced && !s006e_barred r.origin && r.withinJurisdiction && r.hearingHeld &&
    r.findsFacilitates

def judgeRequest : JudgeRequest :=
  { commenced := date 2025 1 1, withinJurisdiction := true, hearingHeld := true,
    findsFacilitates := true }

#guard s006k_mayTransfer judgeRequest
#guard !s006k_mayTransfer { judgeRequest with hearingHeld := false }
#guard !s006k_mayTransfer { judgeRequest with origin := { countyInOperatingDivision := false } }
#guard s006k_mayTransfer { judgeRequest with commenced := date 2024 9 1 }
#guard !s006k_mayTransfer { judgeRequest with commenced := date 2024 8 31 }

/-- Facts that fix the county of a jury trial, § 25A.015. -/
structure JuryVenue where
  arrival : Arrival
  /-- The county chosen by the plaintiff among those of Civ. Prac. & Rem. Code
  § 15.002, (b). -/
  plaintiffsChoice : String
  /-- The county the action was originally filed in, (c). -/
  originallyFiledIn : String
  /-- The county a written contract specifies as venue, (d). -/
  contractCounty : Option String := none
  /-- The county the parties and the judge agree on, (e). -/
  agreed : Option String := none
  deriving DecidableEq, Repr

/-- (l): the judge "shall by order declare the county in which any jury trial
for the action will be held as determined under Section 25A.015": the contract's
county (d), else the county of original filing for a removed case (c), else the
plaintiff's choice (b); the parties and judge may agree on another (e).

A choice: an agreement under (e) also displaces the contract county
(`CaseLaw.agreementOverContractCounty`).

A choice: (b) speaks of a case filed initially and (c) of a removed one; a case
transferred under (k) is treated as removed (`CaseLaw.juryCountyAfterTransfer`). -/
def s006l (j : JuryVenue) : String :=
  match j.agreed, j.contractCounty, j.arrival with
  | some c, _, _ => c
  | none, some c, _ => c
  | none, none, .filedThere => j.plaintiffsChoice
  | none, none, _ => j.originallyFiledIn

#guard s006l ⟨.removed, "Travis", "Harris", none, none⟩ == "Harris"
#guard s006l ⟨.filedThere, "Travis", "Travis", none, none⟩ == "Travis"
#guard s006l ⟨.removed, "Travis", "Harris", some "Dallas", none⟩ == "Dallas"

/-! ## § 25.1032: Harris County civil courts at law -/

/-- A matter offered to a county civil court at law in Harris County. -/
structure Matter where
  civil : Bool := true
  /-- "prescribed by law for county courts" -/
  prescribedForCountyCourts : Bool := false
  /-- An appeal of a civil case from a justice court in Harris County. -/
  appealFromHarrisJusticeCourt : Bool := false
  /-- It calls for "the jurisdiction of a probate court". -/
  probate : Bool := false
  deriving DecidableEq, Repr

/-- (a): "jurisdiction over all civil matters and causes, original and
appellate, prescribed by law for county courts, but does not have the
jurisdiction of a probate court", and "in appeals of civil cases from justice
courts in Harris County". -/
def s1032a (m : Matter) : Bool :=
  !m.probate && m.civil && (m.prescribedForCountyCourts || m.appealFromHarrisJusticeCourt)

#guard s1032a { prescribedForCountyCourts := true }
#guard s1032a { appealFromHarrisJusticeCourt := true }
#guard !s1032a { prescribedForCountyCourts := true, probate := true }
#guard !s1032a { civil := false, prescribedForCountyCourts := true }

inductive Condemnation where
  /-- A statutory proceeding, with "the amount of the bona fide offer made by
  the entity with eminent domain authority to acquire the property". -/
  | statutory (offer : Cents)
  /-- An inverse one. -/
  | inverse
  deriving DecidableEq, Repr

structure EminentDomain where
  inHarrisCounty : Bool := true
  kind : Condemnation
  petitionFiled : Day
  deriving DecidableEq, Repr

/-- The upper amount of § 25.0003(c)(1) by the day of filing, from September 1,
2015 on. "exceeds $500 but does not exceed" this. -/
def limit25_0003c (filed : Day) : Cents :=
  if date 2025 12 4 ≤ filed then 325_000_00
  else if date 2020 9 1 ≤ filed then 250_000_00
  else 200_000_00

#guard limit25_0003c (date 2020 8 31) == 200_000_00 && limit25_0003c (date 2020 9 1) == 250_000_00
#guard limit25_0003c (date 2025 12 3) == 250_000_00 && limit25_0003c (date 2025 12 4) == 325_000_00

/-- (c): "exclusive jurisdiction in Harris County of eminent domain proceedings,
both statutory and inverse, if the amount in controversy in a statutory
proceeding does not exceed the amount provided by Section 25.0003(c)". The
condition is on a statutory proceeding only. Before September 1, 2015:
"regardless of the amount in controversy".

A choice: the amount is the one in force when the petition is filed
(`CaseLaw.whichAmount`). -/
def s1032c_exclusive (e : EminentDomain) : Bool :=
  e.inHarrisCounty &&
    if date 2015 9 1 ≤ e.petitionFiled then
      match e.kind with
      | .inverse => true
      | .statutory offer => decide (offer ≤ limit25_0003c e.petitionFiled)
    else true

/-- (c), second sentence: "Notwithstanding Section 21.013, Property Code, a
party ... may file a petition with the district clerk when the amount in
controversy exceeds the amount provided by Section 25.0003(c)." -/
def s1032c_mayFileWithDistrictClerk (e : EminentDomain) : Bool :=
  e.inHarrisCounty && decide (date 2015 9 1 ≤ e.petitionFiled) &&
    match e.kind with
    | .inverse => false
    | .statutory offer => decide (limit25_0003c e.petitionFiled < offer)

inductive HarrisCourt where
  | countyCivilCourtAtLaw | district
  deriving DecidableEq, Repr

/-- The Harris County courts with jurisdiction of an eminent domain proceeding:
the county civil courts alone where (c) makes it exclusive; otherwise Prop. Code
§ 21.001, "District courts and county courts at law have concurrent
jurisdiction".

A choice: over the amount, (c) ends only the exclusivity; it does not take the
county civil court's jurisdiction away (`CaseLaw.overAmountCountyCourt`). -/
def eminentDomainCourts (e : EminentDomain) : List HarrisCourt :=
  if !e.inHarrisCounty then []
  else if s1032c_exclusive e then [.countyCivilCourtAtLaw]
  else [.countyCivilCourtAtLaw, .district]

def taking : EminentDomain := { kind := .statutory 325_000_00, petitionFiled := date 2026 1 15 }

#guard s1032c_exclusive taking && !s1032c_mayFileWithDistrictClerk taking
#guard !s1032c_exclusive { taking with kind := .statutory 325_000_01 }
#guard s1032c_mayFileWithDistrictClerk { taking with kind := .statutory 325_000_01 }
#guard !s1032c_exclusive { taking with petitionFiled := date 2025 12 3 }
#guard s1032c_exclusive { taking with kind := .statutory 900_000_00, petitionFiled := date 2015 8 31 }
#guard eminentDomainCourts { taking with kind := .statutory 400_000_00 } ==
  [.countyCivilCourtAtLaw, .district]

/-- **An inverse condemnation in Harris County is the county civil courts'
alone, whatever the amount.** -/
theorem inverse_exclusive (d : Day) :
    s1032c_exclusive { kind := .inverse, petitionFiled := d } = true := by
  simp [s1032c_exclusive]

/-- The writs of (d)(5). -/
inductive Levy where
  | execution | sequestration | attachment | otherProcess
  deriving DecidableEq, Repr

inductive Suit where
  /-- (1) "the issue of title to real or personal property" -/
  | title
  /-- (2) "slander or defamation of character" -/
  | slanderOrDefamation
  /-- (3) "enforcement of a lien on real property" -/
  | enforceLien (onRealProperty : Bool)
  /-- (4) "forfeiture of a corporate charter" -/
  | charterForfeiture
  /-- (5) "the trial of the right to property" levied on. -/
  | rightToProperty (value : Cents) (levy : Levy)
  /-- (6) "recovery of real property" -/
  | recoveryOfRealProperty
  | otherSuit
  deriving DecidableEq, Repr

/-- (d): "In addition to other jurisdiction provided by law". (5) takes property
"valued at $200 or more".

A choice: (d) states no upper amount and none is read into it
(`CaseLaw.amountLimitOnListedSuits`). -/
def s1032d : Suit → Bool
  | .title | .slanderOrDefamation | .charterForfeiture | .recoveryOfRealProperty => true
  | .enforceLien real => real
  | .rightToProperty v l => decide (200_00 ≤ v) && l != .otherProcess
  | .otherSuit => false

#guard s1032d (.rightToProperty 200_00 .attachment)
#guard !s1032d (.rightToProperty 199_99 .attachment) && !s1032d (.rightToProperty 500_00 .otherProcess)
#guard s1032d (.enforceLien true) && !s1032d (.enforceLien false)
#guard s1032d .title && !s1032d .otherSuit

/-- (f): a salary "not less than the total annual salary received by a judge of
a probate court in the county": each such judge. -/
def s1032f (salary : Cents) (probateSalaries : List Cents) : Bool :=
  probateSalaries.all (· ≤ salary)

#guard s1032f 200_000_00 [200_000_00] && !s1032f 199_999_99 [200_000_00]

/-- (i): the official court reporter gets "the same salary as a reporter of a
district court in the county". -/
def s1032i (reporter districtReporter : Cents) : Bool := reporter == districtReporter

#guard s1032i 90_000_00 90_000_00 && !s1032i 90_000_00 95_000_00

/-- (j): "separate dockets for each of the county civil courts at law", and the
reporter's fee taxed "in the same manner as ... in civil cases in the district
courts". -/
def s1032j (separateDockets taxedAsInDistrictCourts : Bool) : Bool :=
  separateDockets && taxedAsInDistrictCourts

#guard s1032j true true && !s1032j false true

inductive Chapter25Provision where
  /-- § 25.0006(b): removal from office like a county judge. -/
  | s25_0006b
  /-- § 25.0008: fees assessed like a county judge's. -/
  | s25_0008
  | other
  deriving DecidableEq, Repr

/-- (l): "Sections 25.0006(b) and 25.0008 do not apply to a county civil court at
law in Harris County." -/
def s1032l_applies : Chapter25Provision → Bool
  | .s25_0006b | .s25_0008 => false
  | .other => true

#guard !s1032l_applies .s25_0006b && !s1032l_applies .s25_0008 && s1032l_applies .other

/-! ## § 30.00014: appeal from a municipal court of record -/

/-- The side appealing. -/
inductive Side where
  | defendant | state
  deriving DecidableEq, Repr

/-- (a): "A defendant has the right of appeal from a judgment or conviction ...
The state has the right to appeal as provided by Article 44.01". `covered`: for a
defendant, there is a judgment or conviction; for the State, art. 44.01 reaches
the order. -/
def s14a_right (_ : Side) (covered : Bool) : Bool := covered

#guard s14a_right .defendant true && !s14a_right .state false

/-- The courts the county has. -/
structure CountyCourts where
  countyCriminalCourt : Bool := false
  countyCriminalCourtOfAppeals : Bool := false
  municipalCourtOfAppeals : Bool := false
  /-- "a county court at law under Chapter 25" -/
  countyCourtAtLaw : Bool := false
  deriving DecidableEq, Repr

inductive AppellateCourt where
  | countyCriminalCourt | countyCriminalCourtOfAppeals | municipalCourtOfAppeals
  | countyCourtAtLaw | countyCourt
  deriving DecidableEq, Repr

/-- (a), third sentence: the first tier. -/
def firstTier (c : CountyCourts) : List AppellateCourt :=
  (if c.countyCriminalCourt then [.countyCriminalCourt] else []) ++
  (if c.countyCriminalCourtOfAppeals then [.countyCriminalCourtOfAppeals] else []) ++
  (if c.municipalCourtOfAppeals then [.municipalCourtOfAppeals] else [])

/-- (a), with § 30.00002(1): the first tier; "If there is no" such court, the
county courts at law; with no county court at law either, the county court.

A choice: the last sentence ("If a county does not have a county court at law
... the county court has jurisdiction of any appeal") continues the chain, and
does not give the county court a share where a county criminal court sits
(`CaseLaw.countyCourtBesideCriminalCourt`). -/
def s14a_courts (c : CountyCourts) : List AppellateCourt :=
  if (firstTier c).isEmpty then
    if c.countyCourtAtLaw then [.countyCourtAtLaw] else [.countyCourt]
  else firstTier c

/-- The last sentence read by itself. -/
def s14a_lastSentence (c : CountyCourts) : Bool := !c.countyCourtAtLaw

#guard s14a_courts {} == [.countyCourt]
#guard s14a_courts { countyCourtAtLaw := true } == [.countyCourtAtLaw]
#guard s14a_courts { countyCourtAtLaw := true, countyCriminalCourt := true } == [.countyCriminalCourt]

/-- **Every county has an appellate court.** -/
theorem courts_nonempty (c : CountyCourts) : s14a_courts c ≠ [] := by
  unfold s14a_courts
  split
  · split <;> simp
  · intro h; simp_all

/-- **The third and last sentences give two answers** for a county with a county
criminal court and no county court at law. -/
theorem last_sentence_two_answers :
    let c : CountyCourts := { countyCriminalCourt := true }
    s14a_lastSentence c = true ∧ (s14a_courts c).contains .countyCourt = false := by decide

/-- A complaint on appeal. -/
structure Point where
  /-- "set forth in the appellant's motion for new trial" -/
  inMotionForNewTrial : Bool
  /-- "presented in the clerk's record and reporter's record" -/
  inRecord : Bool
  deriving DecidableEq, Repr

/-- (b): is the point one the appellate court determines the appeal on? For a
defendant's appeal, both.

A choice: the State has no motion for new trial to set errors out in, so its
appeal is determined on the record (`CaseLaw.stateAppealBasis`). -/
def s14b : Side → Point → Bool
  | .defendant, p => p.inMotionForNewTrial && p.inRecord
  | .state, p => p.inRecord

/-- (b), last sentence: "may not be by trial de novo". -/
def s14b_trialDeNovo : Bool := false

#guard s14b .defendant ⟨true, true⟩ && !s14b .defendant ⟨false, true⟩ && !s14b .defendant ⟨true, false⟩
#guard s14b .state ⟨false, true⟩ && !s14b_trialDeNovo

/-! ### (c): the motion for new trial -/

/-- "The court may for good cause extend the time ..., but the extension may not
exceed 90 days from the original filing deadline." `granted`: the day the court,
for good cause, extended to. -/
def extendTo (holiday : Holidays) (base originalDeadline : Day) : Option Day → Day
  | none => base
  | some g => base.later ((g.earlier (originalDeadline.plus 90)).rollPast (closed holiday))

/-- "not later than the 10th day after the date on which judgment is rendered" -/
def s14c_filingDeadline (holiday : Holidays) (judgment : Day) : Day := lastDay holiday judgment 10

def s14c_motionTimely (holiday : Holidays) (judgment filed : Day) (granted : Option Day) : Bool :=
  let d := s14c_filingDeadline holiday judgment
  decide (filed ≤ extendTo holiday d d granted)

/-- Amending a motion: "by leave of court at any time before action on the motion
is taken, but not later than the 20th day after the date on which the original or
amended motion is filed", as extended.

A choice: the 20 days run from the filing of the motion being amended, so each
amendment starts them again (`CaseLaw.amendmentClock`). "Before" action is an
earlier day. `actionTaken`: the day the motion was acted on, or was overruled by
operation of law. -/
def s14c_amendTimely (holiday : Holidays) (judgment priorFiled amendedFiled : Day)
    (leave : Bool) (actionTaken granted : Option Day) : Bool :=
  leave && actionTaken.all (fun a => decide (amendedFiled < a)) &&
    decide (amendedFiled ≤ extendTo holiday (lastDay holiday priorFiled 20)
      (s14c_filingDeadline holiday judgment) granted)

/-- A ruling on the motion. -/
structure MotionAction where
  day : Day
  granted : Bool
  deriving DecidableEq, Repr

/-- The end of "the 30 days allowed for determination of the motion".

A choice: the section does not say from when; they run from the filing of the
original or last amended motion (`CaseLaw.determinationClock`). -/
def s14c_determinationEnd (holiday : Holidays) (lastFiled : Day) : Day := lastDay holiday lastFiled 30

/-- The day the motion is overruled; `none` if it is granted in time. With no
action before the 30 days expire, it "is overruled by operation of law". -/
def s14c_overruledOn (holiday : Holidays) (lastFiled : Day) : Option MotionAction → Option Day
  | none => some (s14c_determinationEnd holiday lastFiled)
  | some a =>
    if a.day ≤ s14c_determinationEnd holiday lastFiled then
      if a.granted then none else some a.day
    else some (s14c_determinationEnd holiday lastFiled)

-- judgment Monday 2 March 2026; the 10th day is Thursday the 12th
#guard s14c_motionTimely noHolidays (date 2026 3 2) (date 2026 3 12) none
#guard !s14c_motionTimely noHolidays (date 2026 3 2) (date 2026 3 13) none
#guard s14c_motionTimely noHolidays (date 2026 3 2) (date 2026 3 13) (some (date 2026 3 20))
-- an extension stops at the 90th day after 12 March, which is Wednesday 10 June
#guard s14c_motionTimely noHolidays (date 2026 3 2) (date 2026 6 10) (some (date 2026 12 1))
#guard !s14c_motionTimely noHolidays (date 2026 3 2) (date 2026 6 11) (some (date 2026 12 1))
#guard s14c_amendTimely noHolidays (date 2026 3 2) (date 2026 3 12) (date 2026 4 1) true none none
#guard !s14c_amendTimely noHolidays (date 2026 3 2) (date 2026 3 12) (date 2026 4 2) true none none
#guard !s14c_amendTimely noHolidays (date 2026 3 2) (date 2026 3 12) (date 2026 3 20) false none none
#guard !s14c_amendTimely noHolidays (date 2026 3 2) (date 2026 3 12) (date 2026 3 20) true
  (some (date 2026 3 20)) none
-- 30 days from 12 March is Saturday 11 April: Monday the 13th
#guard s14c_overruledOn noHolidays (date 2026 3 12) none == some (date 2026 4 13)
#guard s14c_overruledOn noHolidays (date 2026 3 12) (some ⟨date 2026 4 13, true⟩) == none
#guard s14c_overruledOn noHolidays (date 2026 3 12) (some ⟨date 2026 4 14, true⟩)
  == some (date 2026 4 13)
#guard s14c_overruledOn noHolidays (date 2026 3 12) (some ⟨date 2026 3 20, false⟩)
  == some (date 2026 3 20)

/-! ### (d): the notice of appeal -/

inductive NoticeOfAppeal where
  /-- "orally in open court" -/
  | oral (on : Day)
  /-- Written, and filed with the court. -/
  | written (filed : Day)
  deriving DecidableEq, Repr

/-- The last day for written notice: the 10th day after the motion is overruled,
extended for good cause by no more than 90 days from that deadline. -/
def s14d_writtenDeadline (holiday : Holidays) (overruled : Day) (granted : Option Day) : Day :=
  let d := lastDay holiday overruled 10
  extendTo holiday d d granted

/-- (d): is this notice good? Oral notice needs a hearing the appellant asked
for, and is given "on the overruling of the motion".

A choice: written notice is also good when there was a hearing, though the text
requires it only "If there is no hearing" (`CaseLaw.writtenNoticeAfterHearing`). -/
def s14d (holiday : Holidays) (hearingRequested hearingHeld : Bool) (overruled : Day)
    (granted : Option Day) : NoticeOfAppeal → Bool
  | .oral d => hearingRequested && hearingHeld && d == overruled
  | .written d => decide (d ≤ s14d_writtenDeadline holiday overruled granted)

#guard s14d noHolidays true true (date 2026 3 20) none (.oral (date 2026 3 20))
#guard !s14d noHolidays false false (date 2026 3 20) none (.oral (date 2026 3 20))
#guard !s14d noHolidays true false (date 2026 3 20) none (.oral (date 2026 3 20))
#guard s14d noHolidays false false (date 2026 3 20) none (.written (date 2026 3 30))
#guard !s14d noHolidays false false (date 2026 3 20) none (.written (date 2026 3 31))
#guard s14d noHolidays false false (date 2026 3 20) (some (date 2026 5 1)) (.written (date 2026 3 31))

/-! ### § 30.00015: the appeal bond -/

/-- (b): "$100 or double the amount of the fines and costs adjudged against the
defendant, whichever is greater". -/
def s15b (finesAndCosts : Cents) : Cents := max 100_00 (2 * finesAndCosts)

#guard s15b 40_00 == 100_00 && s15b 200_00 == 400_00

structure Bond where
  amount : Cents
  filed : Day
  approved : Bool := true
  /-- (c)(1) states "that the defendant was convicted in the case and has
  appealed" -/
  statesConvictionAndAppeal : Bool := true
  /-- (c)(2) conditioned on "immediate and daily personal appearance" -/
  conditionedOnAppearance : Bool := true
  deriving DecidableEq, Repr

/-- § 30.00015(a)–(c): a good bond, filed "not later than the 10th day after the
date on which the motion for new trial is overruled".

A choice: a bond for more than the amount of (b) is good (`CaseLaw.largerBond`). -/
def s15 (holiday : Holidays) (overruled : Day) (finesAndCosts : Cents) (b : Bond) : Bool :=
  b.approved && decide (s15b finesAndCosts ≤ b.amount) &&
    decide (b.filed ≤ lastDay holiday overruled 10) &&
    b.statesConvictionAndAppeal && b.conditionedOnAppearance

/-- (a), last sentence: a defendant in custody "shall be committed to jail
unless the defendant posts the appeal bond". -/
def s15a_committed (inCustody bondPosted : Bool) : Bool := inCustody && !bondPosted

#guard s15a_committed true false && !s15a_committed true true

/-- An amendment of the motion for new trial. -/
structure Amendment where
  filed : Day
  /-- "by leave of court" -/
  leave : Bool
  /-- The day the court, for good cause, extended the time for amending to. -/
  extendedTo : Option Day := none
  deriving DecidableEq, Repr

/-- A defendant's appeal from a municipal court of record. -/
structure MunicipalAppeal where
  judgment : Day
  motionFiled : Day
  motionExtendedTo : Option Day := none
  /-- The amendments offered, in the order filed. -/
  amendments : List Amendment := []
  /-- "The motion must set forth the points of error" -/
  setsForthPoints : Bool := true
  action : Option MotionAction := none
  hearingRequested : Bool := false
  hearingHeld : Bool := false
  notice : Option NoticeOfAppeal := none
  noticeExtendedTo : Option Day := none
  inCustody : Bool := false
  finesAndCosts : Cents := 0
  bond : Option Bond := none
  deriving DecidableEq, Repr

/-- The day the original or last good amended motion was filed, which is the day
the 30 days for determination run from. An amendment that
`s14c_amendTimely` rejects (without leave, late, or after action on the motion as
it then stood) changes nothing. -/
def s14c_lastFiled (holiday : Holidays) (a : MunicipalAppeal) : Day :=
  a.amendments.foldl (fun last m =>
    let actedOn := a.action.elim (s14c_determinationEnd holiday last)
      (fun x => x.day.earlier (s14c_determinationEnd holiday last))
    if s14c_amendTimely holiday a.judgment last m.filed m.leave (some actedOn) m.extendedTo
    then m.filed else last) a.motionFiled

/-- (c)–(e) with § 30.00015: is the appeal perfected? A timely motion with
points of error, a good notice after it is overruled, and either custody (e) or
a bond.

A choice: (e) says when a defendant in custody's appeal is perfected, and does
not excuse the motion that (c) requires "To perfect an appeal"
(`CaseLaw.custodyStillNeedsMotion`). -/
def s14_perfected (holiday : Holidays) (a : MunicipalAppeal) : Bool :=
  s14c_motionTimely holiday a.judgment a.motionFiled a.motionExtendedTo && a.setsForthPoints &&
    (s14c_overruledOn holiday (s14c_lastFiled holiday a) a.action).any fun o =>
      a.notice.any (s14d holiday a.hearingRequested a.hearingHeld o a.noticeExtendedTo) &&
        (a.inCustody || a.bond.any (s15 holiday o a.finesAndCosts))

def appeal : MunicipalAppeal :=
  { judgment := date 2026 3 2, motionFiled := date 2026 3 12,
    notice := some (.written (date 2026 4 20)), finesAndCosts := 250_00,
    bond := some { amount := 500_00, filed := date 2026 4 23 } }

#guard s14_perfected noHolidays appeal
#guard !s14_perfected noHolidays { appeal with bond := none }
#guard s14_perfected noHolidays { appeal with bond := none, inCustody := true }
#guard !s14_perfected noHolidays { appeal with bond := some { amount := 499_99, filed := date 2026 4 23 } }
#guard !s14_perfected noHolidays { appeal with bond := some { amount := 500_00, filed := date 2026 4 24 } }
#guard !s14_perfected noHolidays { appeal with motionFiled := date 2026 3 13 }
#guard !s14_perfected noHolidays { appeal with notice := none, inCustody := true }
#guard !s14_perfected noHolidays { appeal with action := some ⟨date 2026 3 20, true⟩ }

/-- Notice and bond on 5 May: late unless an amendment moved the overruling from
13 April to 1 May. -/
def lateSteps : MunicipalAppeal :=
  { appeal with notice := some (.written (date 2026 5 5)),
                bond := some { amount := 500_00, filed := date 2026 5 5 } }

#guard !s14_perfected noHolidays lateSteps
#guard s14_perfected noHolidays { lateSteps with amendments := [⟨date 2026 4 1, true, none⟩] }
-- without leave, on the 21st day, or after a ruling, the amendment changes nothing
#guard !s14_perfected noHolidays { lateSteps with amendments := [⟨date 2026 4 1, false, none⟩] }
#guard !s14_perfected noHolidays { lateSteps with amendments := [⟨date 2026 4 2, true, none⟩] }
#guard s14c_lastFiled noHolidays
  { appeal with action := some ⟨date 2026 3 20, false⟩,
                amendments := [⟨date 2026 3 25, true, none⟩] } == date 2026 3 12
-- an amendment long after the motion was overruled does not revive the appeal
#guard !s14_perfected noHolidays
  { appeal with amendments := [⟨date 2026 6 1, true, none⟩],
                notice := some (.written (date 2026 7 10)),
                bond := some { amount := 500_00, filed := date 2026 7 10 } }

/-! ### (g): fees -/

inductive RecordFee where
  | clerksRecord
  /-- "an actual transcription of the proceedings" -/
  | transcription
  deriving DecidableEq, Repr

/-- (g): "The defendant shall pay the fee for an actual transcription". For an
offense begun before January 1, 2020, the clerk's record too. -/
def s14g_defendantPays (offenseBegan : Day) : RecordFee → Bool
  | .transcription => true
  | .clerksRecord => decide (offenseBegan < date 2020 1 1)

#guard s14g_defendantPays (date 2019 12 31) .clerksRecord
#guard !s14g_defendantPays (date 2020 1 1) .clerksRecord

/-- Who pays for the transcription on an appeal.

A choice: on the State's appeal under art. 44.01(a) or (b), art. 44.01(f)'s "The
state shall pay all costs of appeal" governs over (g)
(`CaseLaw.stateAppealTranscript`). -/
def transcriptionPayer (appellant : Side) (under4401aOrB : Bool) : Side :=
  if appellant == .state && under4401aOrB then .state else .defendant

#guard transcriptionPayer .defendant false == .defendant && transcriptionPayer .state true == .state

/-! ## § 30.00027: appeal to the court of appeals -/

/-- What the appellate court did, § 30.00024(a)(1)–(4). -/
inductive Outcome where
  | affirmed | reversedAndRemanded | reversedAndDismissed | reformed
  deriving DecidableEq, Repr

structure FurtherAppeal where
  side : Side := .defendant
  /-- "the fine assessed against the defendant": the fine, not the costs. -/
  fine : Cents
  outcome : Outcome
  /-- "the sole issue is the constitutionality of the statute or ordinance" -/
  soleIssueConstitutionality : Bool := false
  /-- A day on which the appeal was filed or still pending. -/
  pending : Day := date 2026 1 1
  /-- For the State: art. 44.01 lets it appeal the order, as one that "grants a
  new trial" does. -/
  art4401Order : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1): "the fine assessed against the defendant exceeds $100 and the
judgment is affirmed by the appellate court".

A choice: a judgment reformed under § 30.00024(a)(4) is not "affirmed"
(`CaseLaw.reformedJudgment`). -/
def s27a1 (x : FurtherAppeal) : Bool := decide (100_00 < x.fine) && x.outcome == .affirmed

/-- (a)(2), for an appeal pending or filed on or after June 17, 2011. No fine
and no affirmance is required. -/
def s27a2 (x : FurtherAppeal) : Bool :=
  decide (date 2011 6 17 ≤ x.pending) && x.soleIssueConstitutionality

/-- The right of appeal to the court of appeals.

A choice: "The appellant" in (a) is a defendant; the State's appeal comes
through (b), which brings in art. 44.01. So held *State v. Villa* (Tex. Crim.
App. 2024) (`CaseLaw.whoIsAppellant`). -/
def s27a (x : FurtherAppeal) : Bool :=
  match x.side with
  | .defendant => s27a1 x || s27a2 x
  | .state => x.art4401Order

def over : FurtherAppeal := { fine := 100_01, outcome := .affirmed }

#guard s27a over && !s27a { over with fine := 100_00 }
#guard !s27a { over with outcome := .reformed } && !s27a { over with outcome := .reversedAndRemanded }
#guard s27a { over with fine := 1_00, outcome := .reformed, soleIssueConstitutionality := true }
#guard !s27a { over with fine := 1_00, soleIssueConstitutionality := true, pending := date 2011 6 16 }
#guard s27a { over with side := .state, fine := 50_00, outcome := .reversedAndRemanded,
                        art4401Order := true }
#guard !s27a { over with side := .state }

/-- (b)(1): the record and briefs below are the record and briefs to the court of
appeals "unless the rules of the court of criminal appeals provide otherwise". -/
def s27b1_sameRecordAndBriefs (ccaRuleProvidesOtherwise : Bool) : Bool := !ccaRuleProvidesOtherwise

inductive FiledWith where
  | courtOfAppeals | appellateCourtBelow
  deriving DecidableEq, Repr

/-- (b)(2): "the record and briefs shall be filed directly with the court of
appeals". The "unless" of (1) is not said of (2). -/
def s27b2 : FiledWith := .courtOfAppeals

/-- (b): is an issue before the court of appeals? With the same briefs, it is one
those briefs raise. Where a rule of the Court of Criminal Appeals provides
otherwise, (1) does not say what is before the court: `none`. -/
def s27b_issueBefore (briefedBelow ccaRuleProvidesOtherwise : Bool) : Option Bool :=
  if s27b1_sameRecordAndBriefs ccaRuleProvidesOtherwise then some briefedBelow else none

#guard s27b1_sameRecordAndBriefs false && s27b2 == .courtOfAppeals
#guard s27b_issueBefore true false == some true && s27b_issueBefore false false == some false
#guard s27b_issueBefore false true == none && s27b_issueBefore true true == none

/-- **A defendant with a fine of $100 or less has no further appeal unless the
sole issue is constitutionality.** -/
theorem small_fine (x : FurtherAppeal) (hs : x.side = .defendant) (hf : x.fine ≤ 100_00)
    (hc : x.soleIssueConstitutionality = false) : s27a x = false := by
  have : ¬ 100_00 < x.fine := Nat.not_lt.mpr hf
  simp [s27a, s27a1, s27a2, hs, hc, this]

/-- **Every defendant's appeal that § 30.00027(a) gives lies within the courts of
appeals' jurisdiction under Code Crim. Proc. art. 4.03.** -/
theorem within_art4_03 (x : FurtherAppeal) (hs : x.side = .defendant) (h : s27a x = true) :
    CR.ChargingLanguageAndAppealJudgments.a403_jurisdiction
      { countyCourtAppealFine := some x.fine,
        soleIssueConstitutionality := x.soleIssueConstitutionality } = true := by
  simp only [s27a, hs, s27a1, s27a2, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨hf, _⟩ | ⟨_, hc⟩
  · have : ¬ x.fine ≤ 100_00 := Nat.not_le.mpr hf
    simp [CR.ChargingLanguageAndAppealJudgments.a403_jurisdiction, this]
  · simp [CR.ChargingLanguageAndAppealJudgments.a403_jurisdiction, hc]

/-- **Art. 4.03 and § 30.00027(a) part ways** on a reformed judgment with a $200
fine: art. 4.03 excludes only fines of $100 or less, and (a) gives no right. -/
theorem art4_03_wider :
    let x : FurtherAppeal := { fine := 200_00, outcome := .reformed }
    s27a x = false ∧
      CR.ChargingLanguageAndAppealJudgments.a403_jurisdiction
        { countyCourtAppealFine := some x.fine } = true := by decide

/-! ## Questions the words leave open -/

namespace CaseLaw

/-- `s22108b_inEffect`. -/
def dayOfRuleChange : OpenQuestion where
  sections := [(.GV, "22.108")]
  question := "§ 22.108(b) keeps a rule in effect \"unless and until\" it is disapproved, modified \
    or changed. Is the old rule still in effect on the day of the change?"
  assumed := "No: it is gone on that day (`s22108b_inEffect`)."

theorem dayOfRuleChange_settled : Settled dayOfRuleChange := sorry

/-- `injunctionPending`. -/
def decidedOnDiscoveryDay : OpenQuestion where
  sections := [(.GV, "25A.006")]
  question := "Is a temporary injunction application decided on the day a party discovers the \
    jurisdictional facts \"pending on the date\" of discovery under § 25A.006(f)(2)?"
  assumed := "Yes (`injunctionPending`)."

theorem decidedOnDiscoveryDay_settled : Settled decidedOnDiscoveryDay := sorry

/-- `s006l`. -/
def agreementOverContractCounty : OpenQuestion where
  sections := [(.GV, "25A.015")]
  question := "§ 25A.015(d) says a jury trial \"shall be held\" in the county a written contract \
    specifies; (e) lets the parties and judge agree on \"any other county\". Does an agreement \
    displace the contract county?"
  assumed := "Yes (`s006l`)."

theorem agreementOverContractCounty_settled : Settled agreementOverContractCounty := sorry

/-- `s006l`. -/
def juryCountyAfterTransfer : OpenQuestion where
  sections := [(.GV, "25A.015"), (.GV, "25A.006")]
  question := "§ 25A.015(b) fixes the county for a case filed initially in the business court and \
    (c) for a case removed to it. Which governs a case transferred under § 25A.006(k)?"
  assumed := "(c): it is treated as removed, and tried where originally filed (`s006l`)."

theorem juryCountyAfterTransfer_settled : Settled juryCountyAfterTransfer := sorry

/-- `s006f`. -/
def injunctionDisplacesFirstPeriod : OpenQuestion where
  sections := [(.GV, "25A.006")]
  question := "When a temporary injunction application is pending on discovery, does § 25A.006(f)(2) \
    replace the period of (f)(1), or may the party meet either?"
  assumed := "Either: the subsection joins them with \"or\" (`s006f`)."

theorem injunctionDisplacesFirstPeriod_settled : Settled injunctionDisplacesFirstPeriod := sorry

/-- `s006f1_lastDay`. -/
def plaintiffNeverServed : OpenQuestion where
  sections := [(.GV, "25A.006")]
  question := "From when does § 25A.006(f)(1) count for a party that is never served with process, \
    such as a plaintiff?"
  assumed := "From discovery of the jurisdictional facts, the only one of the two dates it has."

theorem plaintiffNeverServed_settled : Settled plaintiffNeverServed := sorry

/-- `textOn`. -/
def whichRemovalText : OpenQuestion where
  sections := [(.GV, "25A.006")]
  question := "For an action commenced on or after September 1, 2024, which text of § 25A.006(a) and \
    (f) governs a filing made before H.B. 40 took effect on September 1, 2025?"
  assumed := "The text in force on the day of the filing (`textOn`)."

theorem whichRemovalText_settled : Settled whichRemovalText := sorry

/-- `removed_two_answers`. -/
def removedLackingJurisdiction : OpenQuestion where
  sections := [(.GV, "25A.006")]
  question := "§ 25A.006(b) offers transfer or dismissal whenever the business court lacks \
    jurisdiction, and (d) requires remand of a removed action. Does (b) reach a removed action?"
  assumed := "No: a removed action is remanded (`noJurisdiction`)."

theorem removedLackingJurisdiction_settled : Settled removedLackingJurisdiction := sorry

/-- `limit25_0003c`. -/
def whichAmount : OpenQuestion where
  sections := [(.GV, "25.1032"), (.GV, "25.0003")]
  question := "Which amount of § 25.0003(c) measures a condemnation under § 25.1032(c) after § 25.0003(c) \
    has been raised, when its transition clauses speak of cases filed in a statutory county court?"
  assumed := "The amount in force on the day the petition is filed."

theorem whichAmount_settled : Settled whichAmount := sorry

/-- `eminentDomainCourts`. The Supreme Court of Texas, in a footnote that leaves
the point to remand, calls § 25.1032(c) a "jurisdictional limit" (*State v. JRJ
Pusok Holdings*, No. 24-0447 (Tex. June 12, 2026)). -/
def overAmountCountyCourt : OpenQuestion where
  sections := [(.GV, "25.1032"), (.PR, "21.001")]
  question := "Does a Harris County civil court at law keep jurisdiction of a statutory condemnation \
    whose amount exceeds that of § 25.0003(c)?"
  assumed := "Yes, concurrently with the district courts: § 25.1032(c) conditions only its exclusive \
    jurisdiction (`eminentDomainCourts`)."

theorem overAmountCountyCourt_settled : Settled overAmountCountyCourt := sorry

/-- `s1032d`. -/
def amountLimitOnListedSuits : OpenQuestion where
  sections := [(.GV, "25.1032"), (.GV, "25.0003")]
  question := "Are the suits of § 25.1032(d) subject to the upper amount of § 25.0003(c)?"
  assumed := "No: (d) states no upper amount."

theorem amountLimitOnListedSuits_settled : Settled amountLimitOnListedSuits := sorry

/-- `last_sentence_two_answers`. -/
def countyCourtBesideCriminalCourt : OpenQuestion where
  sections := [(.GV, "30.00014"), (.GV, "30.00002")]
  question := "In a county with a county criminal court and no county court at law, does the county \
    court also have jurisdiction of appeals from a municipal court of record?"
  assumed := "No: the county court takes appeals only when no other listed court exists (`s14a_courts`)."

theorem countyCourtBesideCriminalCourt_settled : Settled countyCourtBesideCriminalCourt := sorry

/-- `s14b`. -/
def stateAppealBasis : OpenQuestion where
  sections := [(.GV, "30.00014"), (.CR, "44.01")]
  question := "§ 30.00014(b) decides the State's appeal on errors set forth in \"the appellant's motion \
    for new trial\". On what is it decided when the State cannot move for a new trial?"
  assumed := "On the errors presented in the record (`s14b`)."

theorem stateAppealBasis_settled : Settled stateAppealBasis := sorry

/-- `s14c_determinationEnd`. -/
def determinationClock : OpenQuestion where
  sections := [(.GV, "30.00014")]
  question := "From what day do \"the 30 days allowed for determination of the motion\" of \
    § 30.00014(c) run?"
  assumed := "From the filing of the original or last amended motion."

theorem determinationClock_settled : Settled determinationClock := sorry

/-- `s14c_amendTimely`. -/
def amendmentClock : OpenQuestion where
  sections := [(.GV, "30.00014")]
  question := "Does each amended motion for new trial start § 30.00014(c)'s 20 days again, and is the \
    90-day cap on extending them measured from the deadline for the original motion?"
  assumed := "Yes to both (`s14c_amendTimely`)."

theorem amendmentClock_settled : Settled amendmentClock := sorry

/-- `s14d`. -/
def writtenNoticeAfterHearing : OpenQuestion where
  sections := [(.GV, "30.00014")]
  question := "When a hearing on the motion is held and no oral notice is given, may the appellant \
    perfect the appeal by written notice within the 10 days of § 30.00014(d)?"
  assumed := "Yes (`s14d`)."

theorem writtenNoticeAfterHearing_settled : Settled writtenNoticeAfterHearing := sorry

/-- `s14_perfected`. -/
def custodyStillNeedsMotion : OpenQuestion where
  sections := [(.GV, "30.00014")]
  question := "Must a defendant in custody file the motion for new trial of § 30.00014(c), when (e) \
    says the appeal is perfected when notice of appeal is given?"
  assumed := "Yes."

theorem custodyStillNeedsMotion_settled : Settled custodyStillNeedsMotion := sorry

/-- `s15`. -/
def largerBond : OpenQuestion where
  sections := [(.GV, "30.00015")]
  question := "§ 30.00015(b) says the appeal bond \"must be in the amount of\" $100 or double the fines \
    and costs. Is a bond for more than that good?"
  assumed := "Yes: the amount is a minimum."

theorem largerBond_settled : Settled largerBond := sorry

/-- `transcriptionPayer`. -/
def stateAppealTranscript : OpenQuestion where
  sections := [(.GV, "30.00014"), (.CR, "44.01")]
  question := "On the State's appeal from a municipal court of record, who pays for the transcription: \
    the defendant (§ 30.00014(g)) or the State (art. 44.01(f))?"
  assumed := "The State, on an appeal under art. 44.01(a) or (b)."

theorem stateAppealTranscript_settled : Settled stateAppealTranscript := sorry

/-- `s27a1`. -/
def reformedJudgment : OpenQuestion where
  sections := [(.GV, "30.00027"), (.GV, "30.00024")]
  question := "Is a judgment the appellate court reforms \"affirmed by the appellate court\" under \
    § 30.00027(a)(1)?"
  assumed := "No (`s27a1`)."

theorem reformedJudgment_settled : Settled reformedJudgment := sorry

/-- `s27a`. *State v. Villa*, No. PD-0756-23 (Tex. Crim. App. Nov. 13, 2024),
answers it as assumed; its text is not among the candidate opinions on disk, so
the stub stays. -/
def whoIsAppellant : OpenQuestion where
  sections := [(.GV, "30.00027"), (.CR, "44.01")]
  question := "Is the State an \"appellant\" under § 30.00027(a), so that it may appeal to a court of \
    appeals only on the two grounds listed?"
  assumed := "No: \"appellant\" is a defendant, and the State appeals under (b) and art. 44.01 \
    (`s27a`)."

theorem whoIsAppellant_settled : Settled whoIsAppellant := sorry

/-- `s27b_issueBefore`. -/
def briefsBelowFixTheIssues : OpenQuestion where
  sections := [(.GV, "30.00027")]
  question := "On a further appeal under § 30.00027, are the issues before the court of appeals those \
    briefed in the appellate court below?"
  assumed := "Yes, unless a rule of the Court of Criminal Appeals provides otherwise: those \
    briefs are the briefs to the court of appeals (`s27b_issueBefore`)."

def briefsBelowFixTheIssues_ruling : Ruling briefsBelowFixTheIssues where
  citation := "Garrett v. State, 424 S.W.3d 624 (Tex. App.—Houston [1st Dist.] 2013)"
  opinion := 3111414
  court := .appeals
  words := "constitute the record and briefs in this appeal. See TEX. GOV’T CODE ANN. § 30.00027(b) \
    (Vernon Supp. 2013). Thus, we review the same two issues raised in the briefs submitted to the \
    county criminal court at law."
  holding := "On a further appeal from a municipal court of record, the briefs filed in the county \
    criminal court are the briefs in the court of appeals, which reviews the issues raised in them."
  changed := false
  currency := "§ 30.00027(b) reads as it did in the 2013 supplement the opinion cites; the 2011 \
    amendment changed only (a)."

end CaseLaw

end TxLaw.Rules.GV.CourtJurisdictionAndProceedings
