import TxLaw.Rules.Core

/-!
# Government Code §§ 74.003, 74.053 and 75.002: assigned judges

Who may be sent to sit on another court, who may object, and what a former or
retired judge must show first. Written from the official text as downloaded
(current through the 89th Legislature, 2nd Called Session, 2025; § 74.003 was
amended by three 2025 acts, and (b)(1) as read here lists the business court).

**Modelled.**
* § 74.003(a), (b) and (b)(1)–(6), (c)–(h): assignment to appellate courts,
  eligibility of a former or retired justice or judge, and what they are paid
  (with the $25 per diem of § 74.061(f), which (c) borrows).
* § 74.053(a)–(g): the assignment order, notice, the objection, its deadline,
  the one-objection limit, the defeated judge and the active judge.
* § 75.002(a)–(c): assignment of a retiree.
* The cross-references those turn on: the definitions of § 74.041 ("active",
  "former", "retired" and "senior" judge), the list requirements of § 74.055
  (to which a reassignment under § 75.002(b) is subject) and the certification
  period of § 74.0551.

**Not modelled.** Objections to a judge assigned to an appellate court
(§ 75.551: submission replaces the first hearing there); which judges a
presiding judge may assign (§ 74.054); §§ 74.056–74.059 and § 74.060's limits on
assigning active judges; assignment of a former appellate judge (§ 75.003);
recusal and disqualification; older versions of these sections. § 74.061 beyond
the per diem, and § 659.012(b)'s salary table, are inputs. Findings: what is a
"hearing" that has commenced, "actual notice", "good cause", "reasonable and
practicable", "the same or lesser dignity", "substantial experience",
"immediately", and which parties the presiding judge aligned.

The Court of Criminal Appeals has held that § 74.053(d) gives no objection in a
criminal case (*In re Green*, 713 S.W.3d 843 (Tex. Crim. App. 2025), reaffirming
*Lanford v. Fourteenth Court of Appeals*, 847 S.W.2d 581 (Tex. Crim. App.
1993)). The file follows that (`CaseLaw.defeatedJudgeInCriminalCase`).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.AssignedJudges

/-! ## 1. Courts, service and judges -/

/-- The courts these sections name, and the local courts they leave out. -/
inductive CourtKind where
  | supremeCourt | criminalAppeals | courtOfAppeals | business | district
  | statutoryProbate | statutoryCounty | constitutionalCounty | justice | municipal
  deriving DecidableEq, Repr

/-- "An appellate court". -/
def CourtKind.isAppellate : CourtKind → Bool
  | .supremeCourt | .criminalAppeals | .courtOfAppeals => true
  | _ => false

/-- "A district court, a statutory probate court, a statutory county court, an
appellate court, or the business court". §§ 74.003(b)(1), 74.041(5),
74.055(c)(1). -/
def CourtKind.counts : CourtKind → Bool
  | .constitutionalCounty | .justice | .municipal => false
  | _ => true

/-- A stretch in which a judge "was authorized by election or appointment to
preside" in one court, both days included. -/
structure Stretch where
  court : CourtKind
  first : Day
  last : Day
  deriving DecidableEq, Repr

/-- The calendar months a stretch touches, by month number. -/
def Stretch.months (s : Stretch) : List Nat :=
  if s.last < s.first then []
  else
    let a := (Date.ofDay s.first).monthIndex
    List.range' a ((Date.ofDay s.last).monthIndex - a + 1)

/-- §§ 74.003(f) and 74.055(e): "a month of service is calculated as a calendar
month or a portion of a calendar month in which a justice or judge was
authorized by election or appointment to preside." Months in courts that satisfy
`p`; a month reached by two stretches is one month. -/
def serviceMonths (service : List Stretch) (p : CourtKind → Bool) : Nat :=
  ((service.filter fun s => p s.court).flatMap Stretch.months).eraseDups.length

-- One day in January and one in February are two months; two courts in one month, one.
#guard serviceMonths [⟨.district, date 2020 1 31, date 2020 2 1⟩] CourtKind.counts == 2
#guard serviceMonths [⟨.district, date 2020 1 1, date 2020 1 15⟩,
  ⟨.courtOfAppeals, date 2020 1 16, date 2020 2 1⟩] CourtKind.counts == 2
#guard serviceMonths [⟨.justice, date 2020 1 1, date 2020 12 31⟩] CourtKind.counts == 0

/-- A public sanction by the State Commission on Judicial Conduct. -/
inductive SanctionKind where
  | reprimandOrCensure | other
  deriving DecidableEq, Repr

structure Sanction where
  kind : SanctionKind
  /-- "reviewed and rescinded by a special court of review under Section
  33.034" -/
  rescinded : Bool := false
  /-- It resulted from the investigation pending when the judge left office. -/
  fromPendingInvestigation : Bool := false
  deriving DecidableEq, Repr

/-- How the judge left the last office. -/
inductive Departure where
  | resigned | retired
  /-- A term ended, an election was lost, or the judge still serves. -/
  | otherwise
  deriving DecidableEq, Repr

/-- The kinds of election a judge may have run in. -/
inductive ElectionKind where
  | primary | primaryRunoff | general | special
  deriving DecidableEq, Repr

/-- One race the judge ran in. -/
structure Candidacy where
  day : Day
  kind : ElectionKind
  /-- "for the judicial office held by the judge or justice" -/
  forOfficeHeld : Bool := true
  defeated : Bool
  deriving DecidableEq, Repr

/-- The history of one judge: facts the three sections ask about. -/
structure Judge where
  service : List Stretch := []
  /-- The court of the last judicial office. -/
  lastOffice : CourtKind := .district
  /-- "a current judicial officeholder" -/
  holdsOffice : Bool := false
  /-- Retired under the Judicial Retirement System of Texas, Plan One or Plan
  Two. § 74.041(3) -/
  retiree : Bool := false
  /-- Retired under the Texas County and District Retirement System. -/
  countyDistrictRetiree : Bool := false
  /-- Elected to be a judicial officer under § 75.001. -/
  electedSenior : Bool := false
  removedFromOffice : Bool := false
  sanctions : List Sanction := []
  departure : Departure := .otherwise
  leftOffice : Option Day := none
  /-- The day the commission "notified the judge of the commencement of a full
  investigation into an allegation or appearance of misconduct or disability". -/
  investigationNotice : Option Day := none
  /-- The day of "the final disposition of that investigation"; `none` while it
  is pending. -/
  investigationDisposed : Option Day := none
  races : List Candidacy := []
  deriving Repr

/-! ### § 74.041: which kind of judge -/

/-- § 74.041(4): "'Active judge' means a person who is a current judicial
officeholder." -/
def Judge.isActive (j : Judge) : Bool := j.holdsOffice

/-- § 74.041(6): "(A) a retiree; or (B) a person who served as an active judge
for at least 72 months in a statutory probate or statutory county court and has
retired under the Texas County and District Retirement System."

**A choice:** (B) does not say how months are counted; they are counted as
§§ 74.003(f) and 74.055(e) count them (`CaseLaw.retiredJudgeMonths`). -/
def Judge.isRetired (j : Judge) : Bool :=
  j.retiree || (j.countyDistrictRetiree &&
    72 ≤ serviceMonths j.service fun c => c == .statutoryProbate || c == .statutoryCounty)

/-- § 74.041(5): "'Former judge' means a person who has served as an active
judge in [a listed court], but who is not a retired judge."

**A choice:** a person still in office has also "served as an active judge";
one who holds office is not counted as former
(`CaseLaw.sittingJudgeAsFormer`). -/
def Judge.isFormer (j : Judge) : Bool :=
  !j.isActive && !j.isRetired && j.service.any fun s => s.court.counts

/-- § 74.041(7): "'Senior judge' means a retiree who has elected to be a
judicial officer under Section 75.001." -/
def Judge.isSenior (j : Judge) : Bool := j.retiree && j.electedSenior

/-- "an active, former, retired, or senior judge" -/
inductive Status where
  | active | former | retired | senior
  deriving DecidableEq, Repr

def Judge.has (j : Judge) : Status → Bool
  | .active => j.isActive
  | .former => j.isFormer
  | .retired => j.isRetired
  | .senior => j.isSenior

/-! ## 2. § 74.053: objection to a judge assigned to a trial court -/

namespace Objection

/-- (a)(1): "the order of assignment must state whether the judge is an active,
former, retired, or senior judge". Met when the status the order states is one
the judge has. -/
def a1 (stated : Option Status) (j : Judge) : Bool := stated.any j.has

/-- (a)(2): "the presiding judge shall, if it is reasonable and practicable and
if time permits, give notice of the assignment to each attorney representing a
party to the case that is to be heard in whole or part by the assigned judge."
Is this attorney owed notice? -/
def a2 (reasonable practicable timePermits representsParty : Bool) : Bool :=
  reasonable && practicable && timePermits && representsParty

#guard a1 (some .retired) { retiree := true, electedSenior := true }
#guard a1 (some .senior) { retiree := true, electedSenior := true }
#guard !a1 (some .senior) { retiree := true } && !a1 none { retiree := true }
#guard a2 true true true true && !a2 true true false true && !a2 true true true false

/-- The seventh day after the day of actual notice, moved past a Saturday,
Sunday or legal holiday (§ 311.014(b)). -/
def seventhDay (holiday : Holidays) (notice : Day) : Day :=
  (notice.plus 7).rollPast fun d => isWeekend d || holiday d

/-- (c), second sentence: "The presiding judge may extend the time to file an
objection under this section on written motion by a party who demonstrates good
cause." -/
structure Extension where
  /-- The last day the presiding judge allowed. "May": whether to allow any is
  the judge's. -/
  through : Day
  writtenMotion : Bool
  goodCause : Bool
  deriving DecidableEq, Repr

/-- One party's objection. -/
structure Filing where
  /-- (g): "'party' includes multiple parties aligned in a case as determined by
  the presiding judge." The group the objector was put in. -/
  side : Nat
  filed : Day
  /-- "the date the party receives actual notice of the assignment"; `none` if
  it has not. -/
  actualNotice : Option Day
  /-- (f): "an objection to an assignment may be filed by electronic mail." -/
  byEmail : Bool := false
  extension : Option Extension := none
  deriving DecidableEq, Repr

/-- (c), first sentence: "not later than the seventh day after the date the
party receives actual notice of the assignment or before the date the first
hearing or trial, including pretrial hearings, commences, whichever date occurs
earlier." `firstHearing` is the day the first one over which the assigned judge
presides commences.

Both limits must be met, which is what "whichever date occurs earlier" comes
to: on the seventh day or before it, and strictly before the hearing's day. -/
def cOnTime (holiday : Holidays) (firstHearing : Option Day) (f : Filing) : Bool :=
  (f.actualNotice.all fun n => decide (f.filed ≤ seventhDay holiday n)) &&
  (firstHearing.all fun h => decide (f.filed < h))

/-- (c), second sentence. **A choice:** "the time to file" is both limits, so an
extension can carry past the first hearing
(`CaseLaw.extensionPastFirstHearing`). -/
def cExtended (f : Filing) : Bool :=
  f.extension.any fun x => x.writtenMotion && x.goodCause && decide (f.filed ≤ x.through)

/-- (c): is the objection timely? -/
def c (holiday : Holidays) (firstHearing : Option Day) (f : Filing) : Bool :=
  cOnTime holiday firstHearing f || cExtended f

-- Notice Monday 2 March 2026: the seventh day is Monday the 9th.
#guard c noHolidays none { side := 1, filed := date 2026 3 9, actualNotice := some (date 2026 3 2) }
#guard !c noHolidays none { side := 1, filed := date 2026 3 10, actualNotice := some (date 2026 3 2) }
-- Notice Saturday the 7th: the 14th is a Saturday, so Monday the 16th.
#guard seventhDay noHolidays (date 2026 3 7) == date 2026 3 16
-- A hearing on Thursday the 5th: Wednesday is the last day.
#guard c noHolidays (some (date 2026 3 5))
  { side := 1, filed := date 2026 3 4, actualNotice := some (date 2026 3 2) }
#guard !c noHolidays (some (date 2026 3 5))
  { side := 1, filed := date 2026 3 5, actualNotice := some (date 2026 3 2) }
#guard c noHolidays (some (date 2026 3 5))
  { side := 1, filed := date 2026 3 5, actualNotice := some (date 2026 3 2),
    extension := some { through := date 2026 3 12, writtenMotion := true, goodCause := true } }

/-- (d): "An assigned judge or justice who was defeated in the last primary or
general election for which the judge or justice was a candidate for the judicial
office held by the judge or justice". The last such race is one no other such
race is later than.

**A choice:** a primary runoff is a primary election
(`CaseLaw.runoffIsPrimary`). -/
def dDefeated (races : List Candidacy) : Bool :=
  let counted := races.filter fun r => r.forOfficeHeld && r.kind != .special
  counted.any fun r => r.defeated && counted.all fun r' => decide (r'.day ≤ r.day)

-- Won the primary, lost the general.
#guard dDefeated [⟨date 2022 3 1, .primary, true, false⟩, ⟨date 2022 11 8, .general, true, true⟩]
-- Lost in 2018, won the same office in 2022.
#guard !dDefeated [⟨date 2018 11 6, .general, true, true⟩, ⟨date 2022 11 8, .general, true, false⟩]
-- Lost a race for a different office.
#guard !dDefeated [⟨date 2022 11 8, .general, false, true⟩]

/-- (e): "An active judge assigned under this chapter is not subject to an
objection." -/
def e (j : Judge) : Bool := j.isActive

inductive CaseKind where
  | civil | criminal
  deriving DecidableEq, Repr

/-- An assignment to a trial court. -/
structure Assignment where
  judge : Judge
  /-- (a): "assigned to a trial court under this chapter", that is, chapter 74.
  **A choice:** a retiree assigned only under chapter 75 is outside the section
  (`CaseLaw.objectionToChapter75Assignment`). -/
  underChapter74 : Bool := true
  deriving Repr

/-- An objection already made in the same case. -/
structure Prior where
  side : Nat
  /-- It was to a judge (d) describes. -/
  toDefeatedJudge : Bool := false
  /-- It was timely and to a judge subject to it. -/
  effective : Bool := true
  deriving DecidableEq, Repr

/-- (b), second sentence: "Except as provided by Subsection (d), each party to
the case is only entitled to one objection under this section for that case."
Has this side used its one?

**A choice:** an objection under (d) does not use it up, and neither does one
that had no effect (`CaseLaw.defeatedObjectionUsesTheOne`,
`CaseLaw.ineffectiveObjectionUsesTheOne`). -/
def bUsed (priors : List Prior) (side : Nat) : Bool :=
  priors.any fun p => p.side == side && p.effective && !p.toDefeatedJudge

/-- (b) with (c), (d) and (e): does this filing keep the judge from hearing the
case? "If a party to a civil case files a timely objection to the assignment,
the judge shall not hear the case"; (d): a defeated judge "may not sit in a case
if either party objects".

**Choices.** (e) governs a sitting judge whom (d) also describes
(`CaseLaw.sittingDefeatedJudge`). An objection under (d) is "an objection under
this section", so (c)'s deadline applies to it
(`CaseLaw.defeatedObjectionDeadline`). (d) reaches civil cases only, as
*In re Green* holds (`CaseLaw.defeatedJudgeInCriminalCase`). -/
def b (holiday : Holidays) (kind : CaseKind) (x : Assignment) (firstHearing : Option Day)
    (priors : List Prior) (f : Filing) : Bool :=
  x.underChapter74 && kind == .civil && c holiday firstHearing f && !e x.judge &&
    (dDefeated x.judge.races || !bUsed priors f.side)

/-- A former judge who lost the 2022 general election. -/
def beaten : Judge :=
  { service := [⟨.district, date 2019 1 1, date 2022 12 31⟩],
    races := [⟨date 2022 11 8, .general, true, true⟩] }

def onDay3 : Filing := { side := 1, filed := date 2026 3 4, actualNotice := some (date 2026 3 2) }

#guard b noHolidays .civil { judge := { retiree := true } } none [] onDay3
#guard !b noHolidays .criminal { judge := { retiree := true } } none [] onDay3
#guard !b noHolidays .civil { judge := { retiree := true } } none [{ side := 1 }] onDay3
#guard b noHolidays .civil { judge := { retiree := true } } none [{ side := 2 }] onDay3
#guard b noHolidays .civil { judge := beaten } none [{ side := 1 }] onDay3
#guard !b noHolidays .civil { judge := { holdsOffice := true } } none [] onDay3

end Objection

/-! ## 3. § 74.003: assignment to appellate courts -/

namespace Appellate

/-- The certifications (b)(3)–(6) ask a former or retired judge to make. -/
structure Certifications where
  /-- (b)(3): "certify under oath to the chief justice of the supreme court, on
  a form prescribed by the chief justice" -/
  underOath : Bool := true
  /-- (b)(4): "annually demonstrate that the justice or judge has completed in
  the past state fiscal year the educational requirements for active appellate
  court justices or judges" -/
  education : Bool := true
  /-- (b)(5): "a willingness not to appear and plead as an attorney in any court
  of appeals in this state or district, statutory probate, or statutory county
  court in a county under the jurisdiction of the appellate court to which the
  justice or judge is assigned for a period of two years" -/
  notAppear : Bool := true
  /-- (b)(6): "a willingness not to hear any matter involving a party who is a
  current or former client of the justice or judge for the duration of the
  assignment" -/
  notHearClients : Bool := true
  deriving DecidableEq, Repr

/-- (g): "Subsection (b)(1) does not apply to a retired justice of the supreme
court."

**A choice:** a retired justice of the supreme court is a retired judge whose
last judicial office was on that court (`CaseLaw.retiredSupremeCourtJustice`). -/
def g (j : Judge) : Bool := j.isRetired && j.lastOffice == .supremeCourt

/-- (b)(1): "have served as an active justice or judge for at least 72 months in
[a listed court], with at least 48 of those months in an appellate court"; with
(g). -/
def b1 (j : Judge) : Bool :=
  g j || (72 ≤ serviceMonths j.service CourtKind.counts &&
    48 ≤ serviceMonths j.service CourtKind.isAppellate)

/-- (b)(2): "not have been removed from office". -/
def b2 (j : Judge) : Bool := !j.removedFromOffice

/-- (b)(3)(A): "has never been publicly reprimanded or censured by the State
Commission on Judicial Conduct".

**A choice:** unlike § 74.055(c)(4)(A), this says nothing of a reprimand a
special court of review rescinded, so a rescinded one still counts
(`CaseLaw.rescindedReprimand`). -/
def b3A (j : Judge) : Bool := j.sanctions.all fun s => s.kind != .reprimandOrCensure

/-- The judge left office "after the State Commission on Judicial Conduct
notified the justice or judge of the commencement of a full investigation ...
and before the final disposition of that investigation". -/
def leftDuringInvestigation (j : Judge) : Bool :=
  match j.investigationNotice, j.leftOffice with
  | some n, some l => decide (n < l) && j.investigationDisposed.all fun d => decide (l < d)
  | _, _ => false

/-- (b)(3)(B)(i): "did not resign or retire from office" in those
circumstances. -/
def b3Bi (j : Judge) : Bool := !(j.departure != .otherwise && leftDuringInvestigation j)

/-- (b)(3)(B)(ii): "if the justice or judge did resign from office under
circumstances described by Subparagraph (i), the justice or judge was not
publicly reprimanded or censured as a result of the investigation".

**A choice:** (ii) is an alternative to (i) open only to one who resigned. (i)
names resigning and retiring; (ii) names resigning alone
(`CaseLaw.retiredUnderInvestigation`). -/
def b3Bii (j : Judge) : Bool :=
  j.departure == .resigned && leftDuringInvestigation j &&
    j.sanctions.all fun s => !(s.kind == .reprimandOrCensure && s.fromPendingInvestigation)

def b3 (j : Judge) (t : Certifications) : Bool := t.underOath && b3A j && (b3Bi j || b3Bii j)

/-- (b): may the chief justice assign this "qualified former or retired justice
or judge of the supreme court, of the court of criminal appeals, or of a court
of appeals" to a court of appeals? -/
def b (j : Judge) (t : Certifications) : Bool :=
  (j.isFormer || j.isRetired) && j.service.any (fun s => s.court.isAppellate) &&
    b1 j && b2 j && b3 j t && t.education && t.notAppear && t.notHearClients

/-- Who is proposed for the assignment. -/
inductive Assignee where
  /-- A sitting justice of a court of appeals, and which. -/
  | appealsJustice (court : Nat)
  | formerOrRetired (j : Judge) (t : Certifications)
  | activeDistrictJudge
  deriving Repr

/-- The appellate court proposed. -/
inductive Target where
  | supremeCourt | criminalAppeals | courtOfAppeals (court : Nat)
  deriving DecidableEq, Repr

/-- (a), (b) and (h): does § 74.003 allow the assignment? (a): "may temporarily
assign a justice of a court of appeals to another court of appeals". (h):
"Notwithstanding any other provision of law, an active district court judge may
be assigned to hear a matter pending in an appellate court." Both (a) and (b)
apply "regardless of whether a vacancy exists", so no vacancy is asked about. -/
def a (who : Assignee) (target : Target) : Bool :=
  match who, target with
  | .appealsJustice own, .courtOfAppeals n => own != n
  | .formerOrRetired j t, .courtOfAppeals _ => b j t
  | .activeDistrictJudge, _ => true
  | _, _ => false

/-- A retired court of appeals justice: four years there after two on a
district court. -/
def retiredJustice : Judge :=
  { service := [⟨.district, date 2013 1 1, date 2014 12 31⟩,
      ⟨.courtOfAppeals, date 2015 1 1, date 2018 12 31⟩],
    lastOffice := .courtOfAppeals, retiree := true, departure := .retired,
    leftOffice := some (date 2018 12 31) }

#guard b1 retiredJustice && b2 retiredJustice && b3 retiredJustice {}
#guard b retiredJustice {}
#guard !b retiredJustice { education := false }
#guard !b1 { retiredJustice with service := [⟨.courtOfAppeals, date 2015 1 1, date 2018 12 31⟩] }
-- 47 appellate months are not enough, however long the service in all.
#guard !b1 { retiredJustice with service := [⟨.district, date 2011 1 1, date 2014 12 31⟩,
  ⟨.courtOfAppeals, date 2015 2 1, date 2018 12 31⟩] }
#guard g { lastOffice := .supremeCourt, retiree := true } &&
  b1 { lastOffice := .supremeCourt, retiree := true }
#guard !b3A { sanctions := [{ kind := .reprimandOrCensure, rescinded := true }] }
-- Left while under investigation: resigning is curable, retiring is not.
def underInquiry (d : Departure) : Judge :=
  { departure := d, leftOffice := some (date 2020 6 1), investigationNotice := some (date 2020 1 1) }

#guard b3 (underInquiry .resigned) {}
#guard !b3 (underInquiry .retired) {}
#guard a (.appealsJustice 3) (.courtOfAppeals 14) && !a (.appealsJustice 3) (.courtOfAppeals 3)
#guard a .activeDistrictJudge .supremeCourt && !a (.appealsJustice 3) .supremeCourt

/-- (c): "An active, former, or retired justice or judge assigned as provided by
this section out of the county of the justice's or judge's residence is entitled
to receive the same expenses and per diem as those allowed a district judge
assigned as provided by Subchapter C." For a district judge these are actual
expenses (§ 74.061(e)) and "a per diem of $25 for each day or fraction of a day"
(§ 74.061(f)). The state pays them. -/
def c (outOfCounty : Bool) (actualExpenses : Cents) (daysOrFractions : Nat) : Cents :=
  if outOfCounty then actualExpenses + 25_00 * daysOrFractions else 0

/-- (d): "An active justice assigned out of the county of his residence ... is
entitled to receive, pro rata for the time serving on assignment, supplemental
compensation from the county or counties paying supplemental compensation under
Chapter 31 to an associate justice of the court of appeals to which the justice
is assigned." The text does not say how a salary is divided into units of time,
so the rate for one unit is the input here and in (e). -/
def d (outOfCounty : Bool) (supplementPerUnit : Cents) (units : Nat) : Cents :=
  if outOfCounty then supplementPerUnit * units else 0

/-- Who pays what under (e). -/
structure Pay where
  generalRevenue : Cents
  county : Cents
  deriving DecidableEq, Repr

/-- The two kinds of judge (e) pays. -/
inductive Paid where
  | retired | former
  deriving DecidableEq, Repr

/-- (e): a retired judge gets, "from money appropriated from the general revenue
fund", an amount equal to the compensation from "state and county sources" of a
justice of the court; a former judge gets the state part from general revenue
and the county part "from county sources". The state part is the salary under
§ 659.012(b) of a justice of that court "with comparable years of service".

**A choice:** that last sentence speaks of comparison with the "retired" judge's
years of service although it opens with "a former or retired justice or judge";
the same measure is used for both, so `statePerUnit` is the salary of a justice
with years of service comparable to the assignee's, former or retired
(`CaseLaw.formerJudgeStateSalary`). -/
def e (who : Paid) (statePerUnit countyPerUnit : Cents) (units : Nat) : Pay :=
  match who with
  | .retired => ⟨(statePerUnit + countyPerUnit) * units, 0⟩
  | .former => ⟨statePerUnit * units, countyPerUnit * units⟩

#guard c true 120_00 3 == 195_00 && c false 120_00 3 == 0
#guard d true 40_00 10 == 400_00 && d false 40_00 10 == 0
#guard e .retired 700_00 50_00 2 == ⟨1500_00, 0⟩ && e .former 700_00 50_00 2 == ⟨1400_00, 100_00⟩

end Appellate

/-! ## 4. §§ 74.055 and 74.0551: the list of former and retired judges -/

namespace TrialList

/-- § 74.055(b): "area specialties of criminal, civil, or domestic relations
cases". -/
inductive Specialty where
  | criminal | civil | domesticRelations
  deriving DecidableEq, Repr

/-- § 74.055(c)(2), (4)–(7), (f), (g). -/
structure Showing where
  /-- (c)(2): the areas in which the judge has developed "substantial
  experience". -/
  specialties : List Specialty := [.civil]
  /-- (c)(4): certified "under oath to the presiding judge" -/
  underOath : Bool := true
  /-- (c)(5): annual education demonstrated. -/
  education : Bool := true
  /-- (c)(6): willing "not to appear and plead as an attorney in any court in the
  administrative judicial region in which the judge is assigned for a period of
  two years" -/
  notAppear : Bool := true
  /-- (c)(7): willing not to hear a matter of a current or former client. -/
  notHearClients : Bool := true
  /-- (f): "identified in a public statement issued by the State Commission on
  Judicial Conduct as having resigned or retired from office in lieu of
  discipline" -/
  leftInLieuOfDiscipline : Bool := false
  /-- (g): a listed judge who did not "immediately notify the presiding judge of
  a full investigation" -/
  failedToNotify : Bool := false
  deriving Repr

/-- § 74.055(c)(4): (A) never publicly reprimanded or censured, and (B) "not
received more than one of any other type of public sanction", each "excluding"
what a special court of review rescinded; (C) as § 74.003(b)(3)(B).

**A choice:** (B) counts all other public sanctions together
(`CaseLaw.otherSanctionsByType`). -/
def c4 (j : Judge) : Bool :=
  (j.sanctions.all fun s => s.kind != .reprimandOrCensure || s.rescinded) &&
  (j.sanctions.filter fun s => s.kind == .other && !s.rescinded).length ≤ 1 &&
  (Appellate.b3Bi j || Appellate.b3Bii j)

/-- § 74.055(c), (f), (g): "To be eligible to be named on the list, a retired or
former judge must" meet (c); (f) and (g) make others ineligible. -/
def c (j : Judge) (t : Showing) : Bool :=
  (j.isRetired || j.isFormer) && 72 ≤ serviceMonths j.service CourtKind.counts &&
    !t.specialties.isEmpty && !j.removedFromOffice && t.underOath && c4 j && t.education &&
    t.notAppear && t.notHearClients && !t.leftInLieuOfDiscipline && !t.failedToNotify

/-- § 74.055(b): "A retired or former judge may only be assigned to a case in
the judge's area of specialty." -/
def b (j : Judge) (t : Showing) (case : Specialty) : Bool := c j t && t.specialties.contains case

#guard c Appellate.retiredJustice {}
#guard b Appellate.retiredJustice {} .civil && !b Appellate.retiredJustice {} .criminal
#guard !c Appellate.retiredJustice { leftInLieuOfDiscipline := true }
#guard c4 { sanctions := [{ kind := .reprimandOrCensure, rescinded := true }, { kind := .other }] }
#guard !c4 { sanctions := [{ kind := .other }, { kind := .other }] }

/-- § 74.0551(c): "a written revocation is filed with the presiding judge not
later than the 30th day before the date the revocation takes effect"; (e): it
may be rescinded "on written request to the presiding judge and with the consent
of the presiding judge". -/
structure Revocation where
  filed : Day
  takesEffect : Day
  /-- The day the certification was reinstated under (e), if it was. -/
  reinstated : Option Day := none
  deriving DecidableEq, Repr

structure Certification where
  /-- The day the initial certification was made. -/
  made : Day
  /-- The day the judge leaves, or left, active service. -/
  leftService : Day
  revocation : Option Revocation := none
  deriving DecidableEq, Repr

/-- § 74.0551(b): made before leaving active service, it "extends through
December 31 of the year following the year in which the judge leaves active
service"; made after, through December 31 of the year following the year it is
made. Either way, the later of the two years. -/
def initialEnd (x : Certification) : Day :=
  date ((Date.ofDay (x.made.later x.leftService)).year + 1) 12 31

/-- § 74.0551(c): is the revocation good? Filed in time, and "A revocation may
not take effect until the completion of the initial certification period".

**A choice:** when the 30th day before it takes effect is a Saturday, Sunday or
legal holiday, that day is not moved. § 311.014(b) extends a period "to include
the next day" that is none of these, and for a day counted back it does not say
which way that is (`CaseLaw.revocationDayOnWeekend`). -/
def revocationGood (x : Certification) (r : Revocation) : Bool :=
  decide (r.filed.plus 30 ≤ r.takesEffect) && decide (initialEnd x < r.takesEffect)

/-- § 74.0551(b)–(e): is the judge certified on day `on_`? Later two-year periods
follow "by operation of law" unless revoked.

**A choice:** after the initial period a good revocation takes effect on the day
it names, not only at the end of a two-year period
(`CaseLaw.revocationWithinAPeriod`). -/
def certified (x : Certification) (on_ : Day) : Bool :=
  decide (x.made ≤ on_) && !x.revocation.any fun r =>
    revocationGood x r && decide (r.takesEffect ≤ on_) &&
      !r.reinstated.any fun d => decide (d ≤ on_)

def cert2026 : Certification := { made := date 2026 5 1, leftService := date 2026 6 30 }

#guard initialEnd cert2026 == date 2027 12 31
#guard initialEnd { made := date 2028 3 1, leftService := date 2026 6 30 } == date 2029 12 31
#guard certified cert2026 (date 2035 1 1)
#guard !certified { cert2026 with
  revocation := some { filed := date 2027 11 1, takesEffect := date 2028 1 1 } } (date 2028 1 1)
-- Too early to take effect, and filed too late.
#guard certified { cert2026 with
  revocation := some { filed := date 2027 1 1, takesEffect := date 2027 6 1 } } (date 2027 7 1)
#guard certified { cert2026 with
  revocation := some { filed := date 2027 12 15, takesEffect := date 2028 1 1 } } (date 2028 2 1)
-- The 30th day before Monday 3 January 2028 is Saturday 4 December 2027.
#guard revocationGood cert2026 { filed := date 2027 12 4, takesEffect := date 2028 1 3 }
#guard !revocationGood cert2026 { filed := date 2027 12 6, takesEffect := date 2028 1 3 }

end TrialList

/-! ## 5. § 75.002: assignment of a retiree -/

namespace Retiree

/-- (a)(1): a retiree who elected under § 75.001, "with the retiree's consent to
each assignment", may be assigned "by the chief justice of the supreme court to
sit on any court of the state of the same or lesser dignity as that on which the
person sat before retirement". The text does not rank the courts, so dignity is
a finding. -/
def a1 (j : Judge) (consents sameOrLesserDignity : Bool) : Bool :=
  j.isSenior && consents && sameOrLesserDignity

/-- (a)(2): "by the presiding judge of the court of criminal appeals to sit as a
commissioner of that court". -/
def a2 (j : Judge) (consents : Bool) : Bool := j.isSenior && consents

/-- (a)(3): "if the retiree's last judicial office before retirement was judge
of a district or statutory county court, by the presiding judge of an
administrative judicial region to sit on a district or statutory county court in
that administrative region or, on request of the presiding judge of another
administrative judicial region, to that administrative region." `own` is the
assigning judge's region, `to_` the one the retiree is sent to. -/
def a3 (j : Judge) (consents : Bool) (court : CourtKind) (own to_ : Nat) (requested : Bool) : Bool :=
  j.isSenior && consents &&
    (j.lastOffice == .district || j.lastOffice == .statutoryCounty) &&
    (court == .district || court == .statutoryCounty) && (to_ == own || requested)

/-- (b), first sentence: "the chief justice of the supreme court may assign a
retiree whose last judicial office before retirement was justice or judge of the
supreme court, the court of criminal appeals, or a court of appeals to the
administrative judicial region in which the retiree resides".

**A choice:** (b) does not repeat (a)'s election and consent, so neither is
asked for (`CaseLaw.electionAndConsentUnderB`). -/
def b (j : Judge) (residence to_ : Nat) : Bool :=
  j.retiree && j.lastOffice.isAppellate && to_ == residence

/-- (b), second and third sentences: the presiding judge of that region may
reassign "to a district or statutory county court in the region", "subject to
the requirements of Section 74.055", and the assignment "continues only during
the period for which the retiree has certified a willingness to serve under
Section 74.0551". -/
def bReassign (j : Judge) (residence to_ : Nat) (court : CourtKind)
    (t : TrialList.Showing) (case : TrialList.Specialty)
    (x : TrialList.Certification) (on_ : Day) : Bool :=
  b j residence to_ && (court == .district || court == .statutoryCounty) &&
    TrialList.b j t case && TrialList.certified x on_

/-- (c): "A retiree assigned under this subchapter has all the powers of a judge
of the court to which the retiree has been assigned." `has k` says whether a
judge of a court of kind `k` has the power in question. -/
def c (has : CourtKind → Bool) (assignedTo : CourtKind) : Bool := has assignedTo

def seniorDistrict : Judge := { retiree := true, electedSenior := true, lastOffice := .district }

#guard a1 seniorDistrict true true && !a1 seniorDistrict false true && !a1 seniorDistrict true false
#guard a2 seniorDistrict true && !a2 { retiree := true } true
#guard a3 seniorDistrict true .district 1 1 false && a3 seniorDistrict true .statutoryCounty 1 2 true
#guard !a3 seniorDistrict true .district 1 2 false && !a3 seniorDistrict true .statutoryProbate 1 1 false
#guard b Appellate.retiredJustice 3 3 && !b Appellate.retiredJustice 3 4 && !b seniorDistrict 3 3
#guard bReassign Appellate.retiredJustice 3 3 .district {} .civil TrialList.cert2026 (date 2027 1 1)
#guard !bReassign Appellate.retiredJustice 3 3 .district {} .civil TrialList.cert2026 (date 2026 1 1)
#guard c (· == .district) .district && !c (· == .district) .statutoryCounty

end Retiree

/-! ## 6. Statements and proofs -/

def cites : List (Code × String) :=
  [(.GV, "74.003"), (.GV, "74.041"), (.GV, "74.053"), (.GV, "74.054"), (.GV, "74.055"),
   (.GV, "74.0551"), (.GV, "74.056"), (.GV, "74.060"), (.GV, "74.061"), (.GV, "75.001"),
   (.GV, "75.002"), (.GV, "75.003"), (.GV, "75.551"), (.GV, "311.014")]

#guard citesExist cites

/-! ### The objection -/

section
open Objection

/-- **(c) is two limits at once**: on or before the seventh day after notice,
and before the day of the first hearing. -/
theorem onTime_iff (holiday : Holidays) (h : Option Day) (f : Filing) :
    cOnTime holiday h f = true ↔
      (∀ n, f.actualNotice = some n → f.filed ≤ seventhDay holiday n) ∧
      (∀ x, h = some x → f.filed < x) := by
  unfold cOnTime
  cases f.actualNotice <;> cases h <;> simp

/-- **The day of the first hearing is too late**, whatever the hour, unless the
time was extended. -/
theorem day_of_hearing_too_late (holiday : Holidays) (x : Day) (f : Filing) (h : f.filed = x)
    (hx : f.extension = none) : c holiday (some x) f = false := by
  subst h
  simp [c, cOnTime, cExtended, hx, Day.lt_def]

/-- **Notice that comes with the hearing leaves no time** (`CaseLaw.noticeWithTheHearing`):
a party who first has actual notice on or after the day of the first hearing can
file in time only on an extension. -/
theorem notice_with_hearing (holiday : Holidays) (n x : Day) (f : Filing)
    (hx : f.extension = none) (hn : x ≤ n) (hf : n ≤ f.filed) :
    c holiday (some x) f = false := by
  have : ¬ f.filed < x := by simp only [Day.le_def, Day.lt_def] at *; omega
  simp [c, cOnTime, cExtended, hx, this]

/-- **No extension without a written motion and good cause.** -/
theorem extension_needs_both (holiday : Holidays) (h : Option Day) (f : Filing) (x : Extension)
    (hx : f.extension = some x) (hb : x.writtenMotion = false ∨ x.goodCause = false) :
    c holiday h f = cOnTime holiday h f := by
  rcases hb with hb | hb <;> simp [c, cExtended, hx, hb]

/-- **(f): filing by electronic mail changes nothing.** -/
theorem email_same (holiday : Holidays) (h : Option Day) (f : Filing) (m : Bool) :
    c holiday h { f with byEmail := m } = c holiday h f := rfl

/-- **No objection in a criminal case** removes the judge, defeated or not. -/
theorem criminal_no_objection (holiday : Holidays) (x : Assignment) (h : Option Day)
    (ps : List Prior) (f : Filing) : b holiday .criminal x h ps f = false := by
  simp [b]

/-- **A sitting judge is never removed by an objection.** -/
theorem sitting_judge_stays (holiday : Holidays) (k : CaseKind) (x : Assignment) (h : Option Day)
    (ps : List Prior) (f : Filing) (ha : x.judge.holdsOffice = true) :
    b holiday k x h ps f = false := by
  simp [b, e, Judge.isActive, ha]

/-- **(d) and (e) give two answers** for a judge who lost a primary and is still
in office: "may not sit in a case if either party objects", and "is not subject
to an objection" (`CaseLaw.sittingDefeatedJudge`). -/
theorem d_and_e_two_answers : ∃ j : Judge, dDefeated j.races = true ∧ e j = true :=
  ⟨{ holdsOffice := true, races := [⟨date 2026 3 3, .primary, true, true⟩] }, by decide, rfl⟩

/-- **One objection to a side**: after it, another is of no effect unless the
judge is a defeated one. -/
theorem one_to_a_side (holiday : Holidays) (k : CaseKind) (x : Assignment) (h : Option Day)
    (ps : List Prior) (f : Filing) (hu : bUsed ps f.side = true)
    (hd : dDefeated x.judge.races = false) : b holiday k x h ps f = false := by
  simp [b, hu, hd]

/-- **The limit does not reach (d)**: earlier objections are irrelevant against a
defeated judge. -/
theorem defeated_unlimited (holiday : Holidays) (k : CaseKind) (x : Assignment) (h : Option Day)
    (ps : List Prior) (f : Filing) (hd : dDefeated x.judge.races = true) :
    b holiday k x h ps f = b holiday k x h [] f := by
  simp [b, hd]

/-- **(g): aligned parties share the one objection.** A second member of the same
side has none left. -/
theorem aligned_share (ps : List Prior) (s : Nat) : bUsed ({ side := s } :: ps) s = true := by
  simp [bUsed]

/-- **A later win cures a defeat**: the last race for the office decides. -/
theorem last_race_decides (rs : List Candidacy) (r : Candidacy) (ho : r.forOfficeHeld = true)
    (hk : r.kind ≠ .special) (hlast : ∀ y ∈ rs, y.day < r.day) :
    dDefeated (rs ++ [r]) = r.defeated := by
  have hf : [r].filter (fun r => r.forOfficeHeld && r.kind != .special) = [r] := by simp [ho, hk]
  unfold dDefeated
  simp only [List.filter_append, hf]
  rw [Bool.eq_iff_iff]
  simp only [List.any_eq_true, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨y, hy, hlost, hmax⟩
    rcases List.mem_append.1 hy with hy | hy
    · have h1 := hlast y (List.mem_filter.1 hy).1
      have h2 := hmax r (List.mem_append_right _ (List.mem_singleton_self r))
      simp only [Day.le_def, Day.lt_def] at h1 h2; omega
    · rw [List.mem_singleton] at hy; exact hy ▸ hlost
  · intro hlost
    refine ⟨r, List.mem_append_right _ (List.mem_singleton_self r), hlost, fun y hy => ?_⟩
    rcases List.mem_append.1 hy with hy | hy
    · have h1 := hlast y (List.mem_filter.1 hy).1
      simp only [Day.le_def, Day.lt_def] at h1 ⊢; omega
    · rw [List.mem_singleton] at hy; subst hy; exact Nat.le_refl _

end

/-- **A senior judge is also a retired judge**, so (a)(1)'s four words overlap. -/
theorem senior_is_retired (j : Judge) (h : j.isSenior = true) : j.isRetired = true := by
  simp only [Judge.isSenior, Bool.and_eq_true] at h
  simp [Judge.isRetired, h.1]

/-- **No one is both former and retired.** -/
theorem former_not_retired (j : Judge) (h : j.isFormer = true) : j.isRetired = false := by
  simp only [Judge.isFormer, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.1.2

/-! ### Appellate assignment -/

section
open Appellate

/-- **A retired supreme court justice needs no months of service** under
(b)(1). -/
theorem retired_supreme_justice_b1 (j : Judge) (hr : j.isRetired = true)
    (hs : j.lastOffice = .supremeCourt) : b1 j = true := by
  simp [b1, g, hr, hs]

/-- **(b)(3)(B)(ii) adds nothing once (A) holds**: one who was never reprimanded
was not reprimanded "as a result of the investigation". So a resignation under
investigation does not disqualify such a judge. -/
theorem resignation_never_bars (j : Judge) (hA : b3A j = true) (hr : j.departure = .resigned)
    (hi : leftDuringInvestigation j = true) : b3Bii j = true := by
  simp only [b3A, List.all_eq_true] at hA
  simp only [b3Bii, hr, hi, beq_self_eq_true, Bool.and_self, Bool.true_and, List.all_eq_true]
  intro s hs
  have := hA s hs
  cases hk : s.kind <;> simp_all

/-- **But a retirement under investigation does**, reprimand or none. -/
theorem retirement_bars (j : Judge) (t : Certifications) (hr : j.departure = .retired)
    (hi : leftDuringInvestigation j = true) : b3 j t = false := by
  simp [b3, b3Bi, b3Bii, hr, hi]

/-- **Given the same rates, (e) totals the same for a former and a retired
judge**; only the fund it comes from differs. That the two have the same state
rate rests on the choice in `e` (`CaseLaw.formerJudgeStateSalary`). -/
theorem former_and_retired_same_total (s k : Cents) (n : Nat) :
    (e .retired s k n).generalRevenue + (e .retired s k n).county =
      (e .former s k n).generalRevenue + (e .former s k n).county := by
  simp only [e, Nat.add_zero, Nat.add_mul]

/-- **Only a sitting district judge reaches the two highest courts** under
§ 74.003. -/
theorem only_district_judge_higher (who : Assignee) (t : Target)
    (ht : t = .supremeCourt ∨ t = .criminalAppeals) :
    a who t = true ↔ who = .activeDistrictJudge := by
  rcases ht with rfl | rfl <;> cases who <;> simp [a]

end

/-! ### Retirees -/

/-- **No assignment under (a) without consent.** -/
theorem consent_needed (j : Judge) (court : CourtKind) (own to_ : Nat) (req dig : Bool) :
    Retiree.a1 j false dig = false ∧ Retiree.a2 j false = false ∧
      Retiree.a3 j false court own to_ req = false := by
  simp [Retiree.a1, Retiree.a2, Retiree.a3]

/-- **§ 75.002(a)(3) and (b) are both closed to a retiree whose last office was a
statutory probate court.** This is about § 75.002 alone: chapter 74 gives a
presiding judge other routes (§ 74.054(a)(2)–(3)), which are not modelled. -/
theorem a3_last_office (j : Judge) (con : Bool) (court : CourtKind) (own to_ res : Nat) (req : Bool)
    (h : j.lastOffice = .statutoryProbate) :
    Retiree.a3 j con court own to_ req = false ∧ Retiree.b j res to_ = false := by
  simp [Retiree.a3, Retiree.b, h, CourtKind.isAppellate]

/-- **(c): the powers follow the seat**, not the court the retiree left. -/
theorem powers_follow_the_seat (has : CourtKind → Bool) (k : CourtKind) :
    Retiree.c has k = has k := rfl

/-! ## 7. Questions only case law can settle -/

namespace CaseLaw

/-- `Objection.b`, `criminal_no_objection`. *In re Green*, 713 S.W.3d 843 (Tex.
Crim. App. 2025), holds this in an opinion of the Court (five judges), which
declines to overrule *Lanford*. -/
def defeatedJudgeInCriminalCase : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "§ 74.053(b) speaks of \"a party to a civil case\"; (d) says a defeated judge \
    \"may not sit in a case if either party objects\". May a party to a criminal case object \
    under (d)?"
  assumed := "No. (d) reaches civil cases only (`criminal_no_objection`)."

def defeatedJudgeInCriminalCase_ruling : Ruling defeatedJudgeInCriminalCase where
  citation := "In re Green, No. WR-91,714-02 (Tex. Crim. App. May 28, 2025) (reaffirming Lanford v. \
    Fourteenth Court of Appeals, 847 S.W.2d 581, 586-87 (Tex. Crim. App. 1993))"
  opinion := 11062954
  court := .highest
  words := "Although the statute has since been amended, the amendment did not change the statute in a \
    way that would affect Lanford’s reasoning. Further, we conclude that there is not \
    sufficient justification for overruling Lanford. Consequently, we hold that the statute \
    continues to ... apply only to civil cases."
  holding := "The objection to a defeated judge under § 74.053(d) applies only in civil cases. A party \
    to a criminal case may not use it."
  changed := false
  currency := "§ 74.053 was last amended in 2003, before this 2025 decision."

/-- `d_and_e_two_answers`. -/
def sittingDefeatedJudge : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "A judge still in office who lost the last primary for that office is assigned \
    elsewhere. Does (d) allow an objection, or does (e) forbid it?"
  assumed := "(e) governs: an active judge is not subject to an objection."

theorem sittingDefeatedJudge_settled : Settled sittingDefeatedJudge := sorry

/-- `Objection.b`. -/
def defeatedObjectionDeadline : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "Must an objection to a defeated judge under (d) be filed within the time (c) \
    sets for \"an objection under this section\"?"
  assumed := "Yes."

theorem defeatedObjectionDeadline_settled : Settled defeatedObjectionDeadline := sorry

/-- `Objection.bUsed`. -/
def defeatedObjectionUsesTheOne : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "\"Except as provided by Subsection (d), each party to the case is only entitled \
    to one objection\". After objecting to a defeated judge, has a party still its one \
    objection to another judge?"
  assumed := "Yes. An objection under (d) does not use it."

theorem defeatedObjectionUsesTheOne_settled : Settled defeatedObjectionUsesTheOne := sorry

/-- `Objection.bUsed`. -/
def ineffectiveObjectionUsesTheOne : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "Does an untimely objection, or one to an active judge, use up a party's one \
    objection for the case?"
  assumed := "No."

theorem ineffectiveObjectionUsesTheOne_settled : Settled ineffectiveObjectionUsesTheOne := sorry

/-- `notice_with_hearing`. -/
def noticeWithTheHearing : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "§ 74.053(c) requires filing \"before the date the first hearing or trial ... \
    commences\". Has a party who first learns of the assignment that day any time to object \
    without an extension?"
  assumed := "No."

theorem noticeWithTheHearing_settled : Settled noticeWithTheHearing := sorry

/-- `Objection.cExtended`. *In re Canales*, 52 S.W.3d 698, 704 (Tex. 2001), as
quoted in later opinions on disk, says that once an assigned judge "has heard
any matter in a case, the parties have waived the right to object". It was
decided before the section's 2003 amendment. -/
def extensionPastFirstHearing : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "May the presiding judge's extension of \"the time to file an objection\" let a \
    party object on or after the day of the first hearing or trial over which the assigned \
    judge presides? (In re Canales, 52 S.W.3d 698, 704 (Tex. 2001), said that hearing any \
    matter waives the objection.)"
  assumed := "Yes, through the day the presiding judge allows."

theorem extensionPastFirstHearing_settled : Settled extensionPastFirstHearing := sorry

/-- `Objection.dDefeated`. -/
def runoffIsPrimary : OpenQuestion where
  sections := [(.GV, "74.053")]
  question := "Is a judge who lost a primary runoff one \"defeated in the last primary or \
    general election\"?"
  assumed := "Yes."

theorem runoffIsPrimary_settled : Settled runoffIsPrimary := sorry

/-- `Objection.Assignment.underChapter74`. -/
def objectionToChapter75Assignment : OpenQuestion where
  sections := [(.GV, "74.053"), (.GV, "75.002")]
  question := "§ 74.053 applies when a judge is assigned \"under this chapter\". May a party \
    object under it to a retiree assigned to a trial court under chapter 75?"
  assumed := "No."

theorem objectionToChapter75Assignment_settled : Settled objectionToChapter75Assignment := sorry

/-- `Judge.isFormer`. -/
def sittingJudgeAsFormer : OpenQuestion where
  sections := [(.GV, "74.041")]
  question := "A \"former judge\" is one who \"has served as an active judge\" and is not \
    retired. Is a person still in office also a former judge?"
  assumed := "No."

theorem sittingJudgeAsFormer_settled : Settled sittingJudgeAsFormer := sorry

/-- `Judge.isRetired`. -/
def retiredJudgeMonths : OpenQuestion where
  sections := [(.GV, "74.041"), (.GV, "74.003"), (.GV, "74.055")]
  question := "How are the \"at least 72 months\" of § 74.041(6)(B) counted: may a calendar \
    month served in part count as one, as §§ 74.003(f) and 74.055(e) say for their own \
    subsections?"
  assumed := "Yes. A month in any part of which the person was authorized to preside counts."

theorem retiredJudgeMonths_settled : Settled retiredJudgeMonths := sorry

/-- `Appellate.e`. -/
def formerJudgeStateSalary : OpenQuestion where
  sections := [(.GV, "74.003")]
  question := "§ 74.003(e) measures the state salary for \"a former or retired\" judge by a \
    justice with years of service comparable to those of \"the retired justice or judge\". \
    By what is a former judge's amount measured?"
  assumed := "By the former judge's own years of service, as a retired judge's is."

theorem formerJudgeStateSalary_settled : Settled formerJudgeStateSalary := sorry

/-- `Appellate.g`. -/
def retiredSupremeCourtJustice : OpenQuestion where
  sections := [(.GV, "74.003")]
  question := "Is \"a retired justice of the supreme court\" one whose last judicial office was \
    there, or any retired judge who once sat there?"
  assumed := "One whose last judicial office was on the supreme court."

theorem retiredSupremeCourtJustice_settled : Settled retiredSupremeCourtJustice := sorry

/-- `Appellate.b3A`. -/
def rescindedReprimand : OpenQuestion where
  sections := [(.GV, "74.003"), (.GV, "74.055")]
  question := "Does a reprimand that a special court of review rescinded bar assignment to a \
    court of appeals? § 74.055(c)(4)(A) excludes it for the trial list; § 74.003(b)(3)(A) says \
    nothing."
  assumed := "Yes, it bars."

theorem rescindedReprimand_settled : Settled rescindedReprimand := sorry

/-- `Appellate.b3Bii`, `retirement_bars`. -/
def retiredUnderInvestigation : OpenQuestion where
  sections := [(.GV, "74.003"), (.GV, "74.055")]
  question := "A judge retired, rather than resigned, during a full investigation and was never \
    reprimanded. Subparagraph (i) names both; (ii) excuses only one who \"did resign\". Is the \
    retiree ineligible?"
  assumed := "Yes."

theorem retiredUnderInvestigation_settled : Settled retiredUnderInvestigation := sorry

/-- `TrialList.c4`. -/
def otherSanctionsByType : OpenQuestion where
  sections := [(.GV, "74.055")]
  question := "\"[N]ot received more than one of any other type of public sanction\": may a \
    judge with one each of two other types be listed?"
  assumed := "No. Other public sanctions are counted together."

theorem otherSanctionsByType_settled : Settled otherSanctionsByType := sorry

/-- `TrialList.certified`. -/
def revocationWithinAPeriod : OpenQuestion where
  sections := [(.GV, "74.0551")]
  question := "After the initial period, may a revocation take effect in the middle of a \
    two-year period, or only at its end?"
  assumed := "On the day it names."

theorem revocationWithinAPeriod_settled : Settled revocationWithinAPeriod := sorry

/-- `TrialList.revocationGood`. -/
def revocationDayOnWeekend : OpenQuestion where
  sections := [(.GV, "74.0551"), (.GV, "311.014")]
  question := "The 30th day before a revocation takes effect is a Saturday, Sunday or legal \
    holiday. Is a revocation filed on the next business day in time?"
  assumed := "No. A day counted back stays where it falls."

theorem revocationDayOnWeekend_settled : Settled revocationDayOnWeekend := sorry

/-- `Retiree.b`. -/
def electionAndConsentUnderB : OpenQuestion where
  sections := [(.GV, "75.002"), (.GV, "75.001")]
  question := "Must a retiree have elected under § 75.001, and consent, before the chief \
    justice assigns the retiree to a region under § 75.002(b)?"
  assumed := "No. (b) asks for neither."

theorem electionAndConsentUnderB_settled : Settled electionAndConsentUnderB := sorry

end CaseLaw

end TxLaw.Rules.GV.AssignedJudges
