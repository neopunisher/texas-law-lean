import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 33, Articles I–IV: the planning commission, the general plan, city surveys

Written from the printed code (Supplement No. 92). Written out: the
commission's make-up (§§ 33-14, 33-15), the county engineer's seat
(§ 33-16), the chair's term limit (§ 33-18), the quorum (§ 33-19), the
three-absence rule (§ 33-21), meeting notice and special meetings (§ 33-24),
the general-plan hearing sequence (§§ 33-54, 33-55), the $1.00 map
certification fee (§ 33-82) and the official coordinate system for surveys
(§§ 33-81, 33-83 to 33-86).

What the text leaves open, each stated as a theorem:

* **Four ex officio members or five.** § 33-14 creates "a commission composed
  of 26 members", "Five of the 26" nonvoting ex officio: the director "and"
  "The four additional ex officio members". § 33-15(a) speaks of "Four members
  ... ex officio ... as specified in section 33-14", then three county members,
  two from the extraterritorial jurisdiction and "The remaining 16":
  4 + 3 + 2 + 16 = 25 (`members_add_up_with_five_not_four`). Read as § 33-14's
  "four additional" members, with the director as the fifth, the count is 26
  (`four_additional_plus_director`): a drafting looseness, not a
  contradiction.
* **A vacancy raises the quorum.** § 33-19: eleven members are a quorum;
  "however, in the event of vacancies", a majority. With one vacancy among 26
  the majority is 13 (or 14 of the full 26), more than eleven
  (`one_vacancy_raises_quorum`). Read instead as an alternative quorum, the
  clause never matters until 19 or fewer seats are filled
  (`alternative_reading_matters_only_below_20`).
* **The chair needs two-thirds of the voters.** § 33-18 requires "a majority
  of the entire commission", 14 of 26, while only 21 members vote
  (`chair_needs_two_thirds_of_voters`).
* **"Ten days after publication ... for three consecutive days".** § 33-24(a)
  does not say whether the ten days run from the first or the last day of
  publication; the earliest effective day differs by two
  (`schedule_effective_two_readings`).

Not modelled: the department and director (§§ 33-1 to 33-3); the
commission's powers (§ 33-22) and rule-making (§ 33-23); committees
(§ 33-20); the contents of the general plan (§§ 33-51 to 33-53); the
confirmation of the Allen survey (§ 33-71). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch33PlanningCommission

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code chapter 212 (§ 33-22(a): the commission has "all
powers of a planning commission" under it), § 212.002 (municipal rules on
plats), and § 211.007 (zoning commissions), with § 54.001 (enforcement). -/
def cites : List (Code × String) := [(.LG, "212.002"), (.LG, "211.007"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["33-14", "33-15", "33-16", "33-18", "33-19", "33-21", "33-24", "33-54", "33-55",
   "33-81", "33-82", "33-83", "33-84", "33-85", "33-86"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## §§ 33-14, 33-15: make-up -/

/-- § 33-14: "a commission composed of 26 members. Five of the 26 members
shall be nonvoting ex officio members." -/
def totalMembers : Nat := 26
def exOfficio33_14 : Nat := 5

/-- § 33-15(a): "Four members ... shall be ex officio members as specified in
section 33-14"; "three members ... may be appointed, one each, from the
membership of the Commissioners' Courts of Harris ..., Fort Bend ..., and
Montgomery"; "Two members ... shall be residents of the city's
extraterritorial jurisdiction"; "The remaining 16 members shall be residents
and qualified voters of the city." -/
def exOfficio33_15 : Nat := 4
def countySeats : Nat := 3
def etjSeats : Nat := 2
def citySeats : Nat := 16

theorem members_add_up_with_five_not_four :
    exOfficio33_15 + countySeats + etjSeats + citySeats = 25 ∧
    exOfficio33_14 + countySeats + etjSeats + citySeats = totalMembers := by decide

/-- § 33-14: "The director or his designee shall serve as ex officio member and
secretary"; "The four additional ex officio members shall be ...". -/
def directorSeat : Nat := 1

/-- § 33-15(a)'s four read as § 33-14's "four additional", plus the director:
26. -/
theorem four_additional_plus_director :
    directorSeat + exOfficio33_15 = exOfficio33_14 ∧
    directorSeat + exOfficio33_15 + countySeats + etjSeats + citySeats = totalMembers := by decide

/-- § 33-15(d), (e): "Within 12 months after the population within the city's
extraterritorial jurisdiction in Waller County [Liberty County] exceeds 25,000
persons, according to the most recent federal census, one member of the
commission shall be appointed from the membership of the Commissioners' Court
... . At such time the number of commission members will be increased by one."
"Within 12 months after" the census figure is passed. **A choice:** "At such
time" is the appointment, not the census. -/
def seatsWith (wallerPop libertyPop : Nat) (wallerMemberAppointed libertyMemberAppointed : Bool) : Nat :=
  totalMembers + (if 25000 < wallerPop && wallerMemberAppointed then 1 else 0) +
    (if 25000 < libertyPop && libertyMemberAppointed then 1 else 0)

example : seatsWith 25000 30000 true true = 27 := by decide
/-- Over the figure, but the Waller member not yet appointed: still 26. -/
example : seatsWith 25001 0 false false = 26 ∧ seatsWith 25001 0 true false = 27 := by decide

/-- Voting members: all but the five nonvoting ex officio. -/
def votingMembers (seats : Nat) : Nat := seats - exOfficio33_14

/-- § 33-15(b): a member other than an ex officio or county member who "removes
his or her actual residence from the city or the city's extraterritorial
jurisdiction, as applicable" is disqualified at once. -/
inductive Seat where
  | exOfficio | county | etj | city
  deriving DecidableEq, Repr

def disqualifiedByMove (s : Seat) (stillResident : Bool) : Bool :=
  match s with
  | .exOfficio | .county => false
  | .etj | .city => !stillResident

/-- § 33-15(c): "two-year staggered terms"; "Each commissioner shall continue
to act after the end of his or her term until a successor is appointed and
confirmed." Months since appointment. -/
def serving (monthsSinceAppointment : Nat) (successorConfirmed : Bool) : Bool :=
  decide (monthsSinceAppointment < 24) || !successorConfirmed

example : serving 30 false = true := rfl

/-! ## § 33-16: the county engineer -/

/-- § 33-16: "A county engineer may serve ... in the absence of the member
representing his county commissioners court whenever a member of that court is
serving as a duly appointed member". -/
def engineerMaySit (countyMemberAbsent memberIsCommissioner : Bool) : Bool :=
  countyMemberAbsent && memberIsCommissioner

/-! ## § 33-18: the chair -/

/-- § 33-18: "elected by a majority of the entire commission"; "not more than
eight consecutive years as chairman". -/
def chairElected (votes seats : Nat) : Bool := decide (seats / 2 < votes)
def chairMayServe (consecutiveYears : Nat) : Bool := decide (consecutiveYears < 8)

/-- Fourteen of the 21 voting members are needed: two-thirds. -/
theorem chair_needs_two_thirds_of_voters :
    chairElected 13 26 = false ∧ chairElected 14 26 = true ∧ votingMembers 26 = 21 ∧
    3 * 14 = 2 * votingMembers 26 := by decide

/-! ## § 33-19: quorum -/

/-- § 33-19, read as replacing eleven: "Eleven members ... shall constitute a
quorum; however, in the event of vacancies ..., a majority of the members of
the commission ... shall constitute a quorum". **A choice:** "members"
counts filled seats. -/
def quorumReplace (seats vacancies : Nat) : Nat :=
  if vacancies = 0 then 11 else (seats - vacancies) / 2 + 1

/-- The same, with "members of the commission" as all its seats. -/
def quorumReplaceFull (seats vacancies : Nat) : Nat :=
  if vacancies = 0 then 11 else seats / 2 + 1

/-- § 33-19, read as an alternative: either eleven or, with vacancies, a
majority of those seated, whichever is fewer. -/
def quorumAlternative (seats vacancies : Nat) : Nat :=
  if vacancies = 0 then 11 else min 11 ((seats - vacancies) / 2 + 1)

theorem one_vacancy_raises_quorum :
    quorumReplace 26 0 = 11 ∧ quorumReplace 26 1 = 13 ∧ quorumReplaceFull 26 1 = 14 := by decide

/-- The replacing reading is not monotone: one vacancy raises the quorum to
13, eight vacancies lower it to 10. -/
example : quorumReplace 26 8 = 10 := by decide

theorem alternative_reading_matters_only_below_20 (v : Nat) (h : 0 < v) (h2 : v ≤ 6) :
    quorumAlternative 26 v = 11 := by
  simp only [quorumAlternative]
  have : v ≠ 0 := by omega
  simp only [this, ite_false]
  omega

/-! ## § 33-21: absences -/

/-- `dueNotice`: notice of the meeting's time and place was "served by
telephone or mail". -/
inductive Attendance where
  | present | excused | unexcused (dueNotice : Bool)
  deriving DecidableEq, Repr

/-- § 33-21: "Three successive unexcused absences from the regularly scheduled
meetings, after due notice served by telephone or mail of the time and place of
such meetings, shall ipso facto terminate membership". Meetings in order. **A
choice:** an absence from a meeting without that notice does not count and
breaks the run. -/
def terminated : List Attendance → Bool
  | a :: b :: c :: rest =>
    (a == .unexcused true && b == .unexcused true && c == .unexcused true) ||
      terminated (b :: c :: rest)
  | _ => false

/-- § 33-21: "Absences may be excused only by a majority of the commissioners
present and voting". -/
def excused (yes voting : Nat) : Bool := decide (voting / 2 < yes)

example : terminated [.unexcused true, .unexcused true, .excused, .unexcused true] = false := by decide
example : terminated [.present, .unexcused true, .unexcused true, .unexcused true] = true := by decide
/-- No notice served, no termination. -/
example : terminated [.unexcused false, .unexcused false, .unexcused false] = false := by decide

/-! ## § 33-24: meetings -/

/-- § 33-24(a): "publication for three consecutive days"; a new schedule's
"effective date ... shall not be less than ten days after publication of the
new schedule for three consecutive days". Counted from the last day. -/
def scheduleEffectiveFromLast (firstPubDay effectiveDay : Nat) : Bool :=
  daysBefore 10 ⟨firstPubDay + 2⟩ ⟨effectiveDay⟩

/-- Counted from the first day of publication. -/
def scheduleEffectiveFromFirst (firstPubDay effectiveDay : Nat) : Bool :=
  daysBefore 10 ⟨firstPubDay⟩ ⟨effectiveDay⟩

theorem schedule_effective_two_readings :
    scheduleEffectiveFromFirst 1 11 = true ∧ scheduleEffectiveFromLast 1 11 = false ∧
    scheduleEffectiveFromLast 1 13 = true := by decide

/-- § 33-24(b): "a special meeting for any purpose except for the filing of any
plats or replats pursuant to chapter 42". -/
def specialMeetingMay (isPlatFiling : Bool) : Bool := !isPlatFiling

/-- § 33-24(c): "at least one public hearing prior to the adoption of the
major thoroughfare and freeway plan or any amendments". -/
def mtfpMayAdopt (hearingsHeld : Nat) : Bool := decide (1 ≤ hearingsHeld)

/-! ## §§ 33-54, 33-55: the general plan -/

/-- § 33-54: after its hearing the commission may "recommend the adoption",
"refer ... back to the director", "defer" or "disapprove". -/
inductive CommissionVote where
  | recommend | refer | defer | disapprove
  deriving DecidableEq, Repr

/-- § 33-55: council "is authorized to adopt a general plan after conducting a
public hearing on the recommendation of the commission to adopt or amend". -/
def councilMayAdopt (commissionHearing : Bool) (v : CommissionVote) (councilHearing : Bool) : Bool :=
  commissionHearing && v == .recommend && councilHearing

example : councilMayAdopt true .disapprove true = false := rfl

/-! ## §§ 33-81 to 33-86: surveys -/

/-- § 33-82: "In addition to the established sale price of the copy of the
map, a fee of $1.00 ... shall be charged ... for certifying such copy." Cents. -/
def certifiedCopyCost (price : Cents) : Cents := price + dollars 1

/-- Who makes a survey, for §§ 33-84 to 33-86. -/
inductive Surveyor where
  /-- § 33-84: a subdivision plat tendered to the commission; `onGround`: based
  on "a survey upon the ground" -/
  | subdivisionPlat (onGround : Bool)
  /-- § 33-85: Houston Public Works, a city contractor, or work for a
  contracting political subdivision on public works -/
  | cityWork
  /-- § 33-86: a utility or permittee using the streets, when a survey is
  otherwise required; `mapFiled`: its map filed with Houston Public Works "when
  the application for permit for the installation is made" -/
  | streetUser (surveyRequired mapFiled : Bool)
  | private_
  deriving DecidableEq, Repr

/-- §§ 33-81(b), 33-83 to 33-86: the survey must be "based on the official
coordinate system" (the Texas Coordinate System of 1983 or newer) and, by
§ 33-83, made "by reference to the National Spatial Reference System and the
city's continuously operating reference system". A plat's survey must be "upon
the ground" (§ 33-84); a street user's map "shall be filed" (§ 33-86). -/
def surveyOk (s : Surveyor) (officialSystem nsrsAndCors : Bool) : Bool :=
  nsrsAndCors &&
  match s with
  | .subdivisionPlat onGround => onGround && officialSystem
  | .cityWork => officialSystem
  | .streetUser req mapFiled => !req || (officialSystem && mapFiled)
  | .private_ => true

example : surveyOk (.subdivisionPlat true) false true = false := rfl
/-- A desk-compiled plat, and a required survey whose map was never filed. -/
example : surveyOk (.subdivisionPlat false) true true = false ∧
    surveyOk (.streetUser true false) true true = false ∧
    surveyOk (.streetUser true true) true true = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def quorumWithVacancies : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code § 33-19: with vacancies, is the quorum a majority of the \
    seated members instead of eleven, or may the commission act with either?"
  assumed := "Three readings modelled (`quorumReplace`, `quorumReplaceFull`, \
    `quorumAlternative`)."

def exOfficioCount : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code §§ 33-14, 33-15(a): are there four ex officio members or five?"
  assumed := "Five, by § 33-14, reading § 33-15(a)'s four as § 33-14's 'four additional' \
    ex officio members beside the director, which makes the 26 add up \
    (`four_additional_plus_director`)."

def countySeatTiming : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code § 33-15(d), (e): is the commission enlarged when the census \
    figure passes 25,000, or only when the county member is appointed?"
  assumed := "On appointment (`seatsWith`)."

def unnoticedAbsence : OpenQuestion where
  sections := [(.LG, "211.007")]
  question := "Houston Code § 33-21: does an absence from a meeting without due notice \
    break a run of 'three successive unexcused absences', or is it passed over?"
  assumed := "It breaks the run (`terminated`)."

theorem countySeatTiming_settled : Settled countySeatTiming := sorry
theorem unnoticedAbsence_settled : Settled unnoticedAbsence := sorry
theorem quorumWithVacancies_settled : Settled quorumWithVacancies := sorry
theorem exOfficioCount_settled : Settled exOfficioCount := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch33PlanningCommission
