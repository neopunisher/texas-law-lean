import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Article IV: Multi-Family Habitability Code

Written from the printed code (Supplement No. 92), Chapter 10, Article IV, as
amended by Ord. No. 2026-0388 (the high-risk rental building program,
§§ 10-170 to 10-179).

What is written out: what an MFRB and a unit are (§ 10-152); the conflict rule
(§ 10-151) and the lease rule (§ 10-153); registration and its 30-day deadlines
(§ 10-154); the posting rules, 28-point notice and five-foot distance
(§ 10-155); the inspection letter, the 45-day wait and the 30-day window
(§ 10-157, with the § 10-158 fee); the $500–$2,000 fine (§ 10-159); the
high-risk rental building (HRRB) test of ten citations in six months, counted
one per day (§ 10-171); registration and appeal deadlines (§ 10-172); the
$250–$2,000 fine and the manager's defense (§ 10-173); the inspection, access and
termination timetable (§ 10-174); transfer of ownership, 180 days and a 90-day
extension (§ 10-175); the 12-month extension of registration and the
repeat-offender count (§ 10-176); the online listing (§ 10-178); and landlord
training (§ 10-179).

Findings, each stated as a theorem:

* **Two floors, two divisions.** § 10-159 punishes an owner whose MFRB violates
  "any provision of this division" by $500 to $2,000; § 10-173(a) punishes an
  owner who lets an HRRB violate "any provision of this division" by $250 to
  $2,000. The printed code sets the heading "DIVISION 2 HIGH-RISK RENTAL
  BUILDINGS" immediately before § 10-170, so §§ 10-170 to 10-179 are Division 2
  and the two "this division"s are different divisions: the ranges do not
  meet, and this is no conflict. What remains is an oddity: the high-risk
  building's own penalty floor ($250) is half the ordinary MFRB floor ($500)
  (`two_floors`). (The parsed data files §§ 10-170 to 10-179 under Division 1;
  that is the parser following the reserved block, not the printed heading.)
* **The inspection window can close before it opens.** § 10-157(c) bars any
  program inspection until 45 days after the letter, and the letter names the
  first of "30 consecutive days" for inspection, with no rule that the first day
  be at least 45 days out. A letter naming day 10 leaves no lawful inspection day
  (`window_can_be_empty`); a first day of 45 or later leaves all 30
  (`window_full_from_45`).
* **Ten citations on one day are one.** § 10-171(c) counts "Multiple citations
  ... on a single calendar day" as one for the HRRB test, so a building needs
  citations on ten different days (`needs_ten_days`). The rule is stated "for
  purposes of ... whether the MFRB is an HRRB" only; § 10-176(c)'s repeat-offender
  count of "five or more citations" has no such rule, so five citations on one
  day can make a repeat offender (`repeat_offender_counts_every_citation`).
* **Six months of registration, or six months of compliance?** § 10-171(d)
  registers an HRRB "for six months from the date the notice of designation is
  issued"; § 10-174(d)(1) ends registration only after "a continuous period of
  six months from the date of completion of the last required corrective
  action". Any corrective action after the notice puts the earliest § 10-174
  termination past the § 10-171(d) six months (`termination_outlasts_six_months`).
* **The owner's 15 days can outrun the official's 30.** § 10-174(a) requires the
  initial inspection "within 30 days" of registration but gives the owner "a
  reasonable length of time, no more than fifteen (15) calendar days" to provide
  access after a request; where fifteen days is reasonable, a request on day 20
  lets the owner lawfully hold the inspection to day 35
  (`access_can_outrun_deadline`).
* **The appeal is written twice.** §§ 10-172(d) and 10-176(g) give the same
  15-day appeal and 30-business-day decision in the same words
  (`appeal_stated_twice`).
* **Transfer: 270 days only on a choice.** 180 days, plus an extension: "No
  extension shall exceed 90 days from the date the building official grants" it.
  The text does not say when it must be granted or how often. Read as one
  extension granted within the 180 days, the latest deadline is day 270
  (`transfer_max`); a grant on day 200 would run to day 290.

Not modelled: the Fire Code, Existing Building Code, Chapters 41 and 43 and the
Property Code security-device sections that § 10-155(1) adopts by reference
(each becomes one Bool); the citation categories of § 10-171(b)(1)–(9), which
are judgments about what a citation is for; the MFRB Checklist's content. A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10Habitability

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the article cites: Local Government Code § 214.219 (its
stated purpose), §§ 250.003, 250.004 (manager as agent; manager's defense),
Property Code §§ 92.153, 92.162 (security devices), Education Code § 61.003. -/
def cites : List (Code × String) :=
  [(.LG, "214.219"), (.LG, "250.003"), (.LG, "250.004"), (.PR, "92.153"), (.PR, "92.162"),
   (.ED, "61.003")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-151", "10-152", "10-153", "10-154", "10-155", "10-157", "10-158", "10-159",
   "10-171", "10-172", "10-173", "10-174", "10-175", "10-176", "10-178", "10-179"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 10-152: what is an MFRB -/

/-- The four kinds of rooms § 10-152 excludes from "unit", and § 10-171(e)
excepts from the HRRB rules. -/
inductive RoomKind where
  /-- ordinary residential lease -/
  | lease
  /-- (a) rented "primarily for the purpose of receiving services regulated" by a
  federal or state agency -/
  | regulatedServices
  /-- (b) owned or operated by an accredited college or university -/
  | college
  /-- (c), (d) a condominium apartment or unit (Property Code ch. 81 or 82) -/
  | condo
  deriving DecidableEq, Repr

/-- § 10-152 "Unit means one or more rooms rented for use as permanent residence
under a lease", except (a)–(d). -/
def isUnit (k : RoomKind) (permanentResidence : Bool) : Bool := k == .lease && permanentResidence

/-- § 10-152 "Multi-family rental building or MFRB means a building that has
three or more units." -/
def isMFRB (rooms : List (RoomKind × Bool)) : Bool :=
  3 ≤ (rooms.filter fun r => isUnit r.1 r.2).length

/-- A building of three condominium units is no MFRB; three leased apartments
are. -/
example : isMFRB [(.condo, true), (.condo, true), (.condo, true)] = false := by decide
example : isMFRB [(.lease, true), (.lease, true), (.lease, true)] = true := by decide
example : isMFRB [(.lease, true), (.lease, true), (.college, true)] = false := by decide

/-- § 10-152 ASEC (1)–(8): two police, two Public Works, and one each from fire,
health, housing, solid waste, an owner and a tenant; (9) adds an "Ex-officio
representative from the office of the mayor". The text says nothing about who
votes. -/
def asecRepresentatives : Nat := 2 + 2 + 1 + 1 + 1 + 1 + 1 + 1

theorem asec_size : asecRepresentatives = 10 ∧ asecRepresentatives + 1 = 11 := by decide

/-! ## §§ 10-151, 10-153: conflicts and leases -/

/-- § 10-151: "In the event of a conflict between this Habitability Code and
another law or regulation of the city, the provisions of this Habitability Code
shall control." Which of two conflicting city rules governs. -/
def governs (habitabilityRule otherRule : α) (conflict : Bool) : List α :=
  if conflict then [habitabilityRule] else [habitabilityRule, otherRule]

/-- § 10-153: "no provision of any such lease ... shall be construed to excuse
compliance". A violation stays a violation whatever the lease says. -/
def violationWithLease (violation _leaseExcuses : Bool) : Bool := violation

/-! ## § 10-154: registration -/

/-- § 10-154(e), (g): the 30-day count. (g): an amended form "No later than 30 days
after" the owner knows or should know a statement is wrong. Days since the trigger,
now and (if the form has been filed) on filing. -/
def registrationLate (daysSinceTrigger : Nat) (filedOnDay : Option Nat) : Bool :=
  decide (30 < filedOnDay.getD daysSinceTrigger)

/-- § 10-154(e): the deadline "no later than 30 days after the MFRB receives a
Certificate of Occupancy" is only for an MFRB "not in existence on January 1,
2010". -/
def newBuildingRegistrationLate (existedOnJan1_2010 : Bool) (daysSinceCertificate : Nat)
    (filedOnDay : Option Nat) : Bool :=
  !existedOnJan1_2010 && registrationLate daysSinceCertificate filedOnDay

/-- Filing on day 45 does not cure lateness. -/
example : newBuildingRegistrationLate false 45 (some 45) = true ∧
    newBuildingRegistrationLate false 45 (some 30) = false ∧
    newBuildingRegistrationLate false 31 none = true ∧
    newBuildingRegistrationLate true 45 none = false := by decide

/-- § 10-154(a)(1)–(7): the form's seven required disclosures. -/
def registrationItems : Nat := 7

/-- § 10-154(c), (d): an owner must file the form and post a hard copy. -/
def registrationViolation (filed posted : Bool) : Bool := !filed || !posted

/-! ## § 10-155: standards and posting -/

/-- § 10-155(1): compliance with the codes adopted by reference, each one input:
the Fire Code, Existing Building Code §§ D102–D108, §§ 10-211 to 10-218,
Chapter 41, Chapter 43, Property Code §§ 92.153–92.162. -/
structure Adopted where
  fire : Bool
  existingBuilding : Bool
  numbering : Bool
  addresses : Bool
  pools : Bool
  securityDevices : Bool
  deriving DecidableEq, Repr

def Adopted.ok (a : Adopted) : Bool :=
  a.fire && a.existingBuilding && a.numbering && a.addresses && a.pools && a.securityDevices

/-- § 10-155(3): a posted document is placed (a) "as provided by the Building Code",
or (b) as "an accurate copy ... reasonably protected from weather and in a place
conspicuous to ordinary tenants no more than five feet from each mailbox facility"
(or, with no mailbox facility, in a place "equally conspicuous"). Inches from the
farthest mailbox facility, `none` if there is none. -/
def postingPlaceOk (perBuildingCode : Bool) (inchesFromMailbox : Option Nat)
    (weatherProtected conspicuous accurateCopy : Bool) : Bool :=
  perBuildingCode ||
  (accurateCopy && weatherProtected && conspicuous &&
    match inchesFromMailbox with
    | some d => decide (d ≤ 60)
    | none => true)

/-- § 10-155(2): post a valid certificate, and the notice "in a font 28 points or
larger, in both English and Spanish". -/
def postingContentOk (certificatePosted : Bool) (fontPoints : Nat) (english spanish : Bool) : Bool :=
  certificatePosted && decide (28 ≤ fontPoints) && english && spanish

/-- § 10-155: the owner violates the division unless every rule holds. -/
def standardsViolation (a : Adopted) (contentOk placeOk : Bool) : Bool :=
  !(a.ok && contentOk && placeOk)

example : postingContentOk true 27 true true = false := by decide
example : postingPlaceOk false (some 60) true true true = true := by decide
example : postingPlaceOk false (some 61) true true true = false := by decide
/-- Close to the mailboxes but hidden, or not an accurate copy: not posted. -/
example : postingPlaceOk false (some 12) true false true = false ∧
    postingPlaceOk false (some 12) true true false = false := by decide

/-! ## §§ 10-157, 10-158: the MFRB inspection program -/

/-- § 10-157(b)(1), (2): the checklist (or an amendment) has "no force or effect
until 90 days after" it is available for public view. Days since posting. -/
def checklistInForce (daysPublic : Nat) : Bool := 90 ≤ daysPublic

/-- § 10-157(c): no inspection "until at least 45 days after the building
official has mailed to the owner a letter stating ... The first day of 30
consecutive days during which the building may be inspected". Days counted from
the mailing (day 0); `firstDay`: the day the letter names. -/
def mayInspectOn (firstDay d : Nat) : Bool :=
  decide (45 ≤ d) && decide (firstDay ≤ d) && decide (d < firstDay + 30)

/-- The number of days in the window on which an inspection is lawful. -/
def lawfulDays (firstDay : Nat) : Nat :=
  ((List.range (firstDay + 30)).filter (mayInspectOn firstDay)).length

/-- A letter naming day 10 as the first day leaves no lawful inspection day. -/
theorem window_can_be_empty : lawfulDays 10 = 0 ∧ lawfulDays 15 = 0 ∧ lawfulDays 16 = 1 := by
  decide

/-- A first day 45 or more days after mailing leaves the whole 30-day window. -/
theorem window_full_from_45 : lawfulDays 45 = 30 ∧ lawfulDays 60 = 30 := by decide

/-- Every lawful day is in the stated window and at least 45 days out. -/
theorem lawful_day_bounds (f d : Nat) (h : mayInspectOn f d = true) :
    45 ≤ d ∧ f ≤ d ∧ d < f + 30 := by
  simp [mayInspectOn] at h; omega

/-- § 10-157(c)(3), § 10-158: the MFRB Inspection Fee is paid "prior to the first
day of the said 30 consecutive days". Day paid, day the window opens. -/
def feeTimely (dayPaid firstDay : Nat) : Bool := dayPaid < firstDay

/-- § 10-157(c)–(e): no inspection until 45 days after the letter is mailed, sent
as (d) requires; (e): none is delayed "solely because the owner did not receive or
did not understand a letter prepared and sent as required". **A choice:** a letter
not sent as (c) and (d) require holds up the inspection even if the owner got and
understood it; (e) speaks only to a letter properly sent. -/
def inspectionDelayed (letterSentProperly _ownerReceivedAndUnderstood : Bool) : Bool :=
  !letterSentProperly

/-- § 10-157(e): non-receipt of a properly sent letter delays nothing. -/
theorem non_receipt_no_ground (r : Bool) : inspectionDelayed true r = false := rfl

/-- Receipt does not cure a letter not sent to both addresses. -/
example : inspectionDelayed false true = true := by decide

/-- § 10-157(f): no inspector enters a unit "without the written permission of a
person who has a legal right to occupy the unit". -/
def mayEnterUnit (writtenPermissionFromOccupant : Bool) : Bool := writtenPermissionFromOccupant

/-! ## § 10-159 and § 10-173: two penalties -/

/-- § 10-159: "a fine of not less than $500.00 nor more than $2,000.00", each
violation and each day separate. Cents. -/
def fine159 : Cents × Cents := (dollars 500, dollars 2_000)

/-- § 10-173(a): "a fine of not less than $250.00 nor more than $2,000.00". -/
def fine173 : Cents × Cents := (dollars 250, dollars 2_000)

/-- A fine is within a range. -/
def within (r : Cents × Cents) (f : Cents) : Bool := decide (r.1 ≤ f) && decide (f ≤ r.2)

/-- The Division 2 (HRRB) floor is below the Division 1 (MFRB) floor: a $300 fine
is within § 10-173's range and not § 10-159's. The two govern different
divisions, so no single violation carries both; from $500 up they agree. -/
theorem two_floors :
    within fine173 (dollars 300) = true ∧ within fine159 (dollars 300) = false ∧
    (∀ f : Cents, dollars 500 ≤ f → f ≤ dollars 2_000 →
      within fine159 f = true ∧ within fine173 f = true) := by
  refine ⟨by decide, by decide, fun f h1 h2 => ?_⟩
  have h3 : dollars 250 ≤ f := by
    have : (500 * 100 : Nat) ≤ (f : Nat) := h1
    show (250 * 100 : Nat) ≤ (f : Nat); omega
  exact ⟨by simp [within, fine159, h1, h2], by simp [within, fine173, h3, h2]⟩

/-- Both ceilings exceed $500, so § 1-6(b) supplies a culpable mental state
("with knowledge"); neither section names one. -/
theorem knowledge_required :
    knowledgeRequired fine159.2 false = true ∧ knowledgeRequired fine173.2 false = true := by decide

/-- "Each violation, and each day that a violation continues": the most for `v`
violations each lasting `d` days. -/
def maxTotal (r : Cents × Cents) (v d : Nat) : Cents := perDay r.2 d * v

example : maxTotal fine159 2 10 = dollars 40_000 := by decide

/-- § 10-173(d): a cited manager "shall not be personally liable" if, "in accordance
with section 250.003", the manager "timely provides" the owner's name, current street
address and telephone number. Local Government Code § 250.003(a) sets the time: "not
later than the fifth calendar day after the date the citation is issued".
`providedOnDay`: calendar days after issue, `none` if not provided. **A choice:**
"in accordance with" says how and when to provide, so the defense is open to any
§ 10-317 "manager" ("an individual authorized by the owner of property to control or
supervise the property"); § 250.003's own limits to employees and to property with a
certificate are not read in (`managerLiableStateLimits` is the other reading). -/
def managerLiable (citedManager : Bool) (providedOnDay : Option Nat) : Bool :=
  citedManager && !(providedOnDay.any fun d => decide (d ≤ 5))

example : managerLiable true (some 5) = false ∧ managerLiable true (some 6) = true ∧
    managerLiable true none = true := by decide

/-- The other reading: the defense is § 250.003's, only for an "employee of the
owner ... or of a company that manages the property" (a), and only for property with
"a certificate of occupancy or a certificate of completion" (b). -/
def managerLiableStateLimits
    (citedManager employeeOfOwnerOrManagementCo certificateIssued : Bool)
    (providedOnDay : Option Nat) : Bool :=
  citedManager &&
  !(employeeOfOwnerOrManagementCo && certificateIssued && providedOnDay.any fun d => decide (d ≤ 5))

/-- The readings part where the manager is no employee or there is no certificate. -/
example : managerLiableStateLimits true true false (some 1) = true ∧
    managerLiableStateLimits true false true (some 1) = true ∧
    managerLiable true (some 1) = false := by decide

/-! ## § 10-171: the high-risk rental building -/

/-- A citation, by the calendar day it was issued and whether it is for one of the
§ 10-171(b)(1)–(9) matters. -/
structure Citation where
  day : Day
  listed : Bool
  deriving DecidableEq

/-- The distinct days in a list. -/
def distinctDays (ds : List Day) : List Day := ds.eraseDups

/-- § 10-171(b), (c): an MFRB is an HRRB if it "receives ten or more citations in
a 6-month period" for listed matters, "Multiple citations issued ... on a single
calendar day" counting as one. Six months are calendar months (§ 1-2 "Year,
month"): a period beginning on a citation's day still includes `today` if `today`
is before the same date six months on. -/
def hrrbCount (cs : List Citation) (today : Day) : Nat :=
  (distinctDays ((cs.filter fun c => c.listed && decide (today < plusMonths c.day 6) &&
    decide (c.day ≤ today)).map Citation.day)).length

def isHRRB (cs : List Citation) (today : Day) : Bool := 10 ≤ hrrbCount cs today

/-- Twelve citations on one day: one, by § 10-171(c). -/
theorem needs_ten_days :
    isHRRB (List.replicate 12 ⟨date 2026 3 1, true⟩) (date 2026 3 1) = false ∧
    isHRRB ((List.range 10).map fun d => ⟨(date 2026 3 1).plus d, true⟩) (date 2026 3 10) =
      true := by decide

/-- Citations more than six months old drop out. -/
example : isHRRB ((List.range 10).map fun d => ⟨(date 2026 1 1).plus d, true⟩)
    (date 2026 7 10) = false := by decide

/-- Nine citations on 1–9 July and a tenth on 31 December are within one 6-month
period, though 1 July is 183 days back. -/
example : isHRRB (⟨date 2026 12 31, true⟩ ::
    (List.range 9).map fun d => ⟨(date 2026 7 1).plus d, true⟩) (date 2026 12 31) = true := by
  decide

/-- § 10-176(c): a repeat offender if it "incurs five or more citations ... within
a twelve-month period after having first been designated". No same-day rule:
every citation counts. Twelve calendar months from `designated`. -/
def repeatOffender (cs : List Citation) (designated : Day) : Bool :=
  5 ≤ (cs.filter fun c => c.listed && decide (designated ≤ c.day) &&
    decide (c.day < plusMonths designated 12)).length

/-- Five citations on one day make a repeat offender, though ten on one day do
not make an HRRB. -/
theorem repeat_offender_counts_every_citation :
    repeatOffender (List.replicate 5 ⟨date 2026 6 1, true⟩) (date 2026 3 1) = true ∧
    isHRRB (List.replicate 10 ⟨date 2026 6 1, true⟩) (date 2026 6 1) = false := by decide

/-- A twelve-month period spanning 29 February keeps its last day. -/
example : repeatOffender (List.replicate 5 ⟨date 2028 5 31, true⟩) (date 2027 6 1) = true ∧
    repeatOffender (List.replicate 5 ⟨date 2028 6 1, true⟩) (date 2027 6 1) = false := by decide

/-- § 10-171(e): the HRRB rules "shall not apply to any building with any" of the
four excepted kinds of room, even one. -/
def hrrbExcepted (rooms : List RoomKind) : Bool := rooms.any (· != .lease)

/-- One college-owned room in a 200-unit building excepts the whole building. -/
example : hrrbExcepted (.college :: List.replicate 200 .lease) = true := by decide

/-! ## § 10-172: registration and appeal -/

/-- § 10-172(c): the owner registers "within 15 days after receipt of notice". Days
since receipt, now and (if registered) on registration. -/
def hrrbRegistrationLate (daysSinceNotice : Nat) (registeredOnDay : Option Nat) : Bool :=
  decide (15 < registeredOnDay.getD daysSinceNotice)

example : hrrbRegistrationLate 20 (some 20) = true ∧ hrrbRegistrationLate 20 (some 15) = false ∧
    hrrbRegistrationLate 16 none = true := by decide

/-- § 10-172(d): an appeal "within 15 days of receiving the notice of
designation"; a decision "within 30 business days" of filing. -/
def appealTimely (daysSinceNotice : Nat) : Bool := daysSinceNotice ≤ 15

def decisionTimely (businessDaysSinceFiling : Nat) : Bool := businessDaysSinceFiling ≤ 30

/-- § 10-176(g): the same appeal, stated again. -/
def appealTimely176 (daysSinceNotice : Nat) : Bool := daysSinceNotice ≤ 15

def decisionTimely176 (businessDaysSinceFiling : Nat) : Bool := businessDaysSinceFiling ≤ 30

theorem appeal_stated_twice : appealTimely = appealTimely176 ∧ decisionTimely = decisionTimely176 :=
  ⟨rfl, rfl⟩

/-- § 10-172(b): a manager reachable "twenty-four (24) hours a day, seven (7)
days a week": 168 hours. -/
theorem manager_hours : 24 * 7 = 168 := by decide

/-! ## § 10-174: inspections and termination -/

/-- § 10-174(a): initial inspection "within 30 days" of registration; the written
accounting "no later than twenty (20) days" after it; (b) a follow-up "within 30
days after the initial inspection". Days after registration. -/
structure Timetable where
  initial : Nat
  accounting : Nat
  followUp : Nat
  deriving DecidableEq, Repr

def Timetable.ok (t : Timetable) : Bool :=
  decide (t.initial ≤ 30) && decide (t.accounting ≤ t.initial + 20) &&
  decide (t.initial ≤ t.accounting) && decide (t.followUp ≤ t.initial + 30) &&
  decide (t.initial < t.followUp)

/-- The latest a compliant follow-up can fall is day 60 after registration; with
the 15 days to register, day 75 after the designation notice. -/
theorem latest_follow_up (t : Timetable) (h : t.ok = true) : t.followUp ≤ 60 := by
  simp [Timetable.ok] at h; omega

/-- § 10-174(a): the owner provides access "within a reasonable length of time, no
more than fifteen (15) calendar days from receipt of said request". The latest day
the owner may lawfully provide access, after a request on day `r`;
`reasonableDays`, the reasonable length of time, is a judgment, taken as an
input. -/
def latestAccess (requestDay reasonableDays : Nat) : Nat := requestDay + min reasonableDays 15

theorem latestAccess_le (r t : Nat) : latestAccess r t ≤ r + 15 := by
  unfold latestAccess; omega

/-- Where fifteen days is reasonable, a request on day 20 after registration lets
the owner lawfully hold access to day 35, past the 30-day deadline for the initial
inspection. -/
theorem access_can_outrun_deadline : 30 < latestAccess 20 15 ∧ latestAccess 15 15 ≤ 30 := by
  decide

/-- Where three days is reasonable, fifteen are not allowed. -/
example : latestAccess 20 3 = 23 := by decide

/-- § 10-174(d)(1): termination after "a continuous period of six months from
the date of completion of the last required corrective action"; (2) or when the
HRRB "no longer houses residents". Calendar months (§ 1-2). -/
def mayTerminate (lastCorrection today : Day) (citationsResolved compliant vacant : Bool) :
    Bool :=
  vacant || (citationsResolved && compliant && decide (plusMonths lastCorrection 6 ≤ today))

/-- § 10-171(d): registration "for six months from the date the notice of
designation is issued", calendar months (§ 1-2). **A choice:** the registration
period stops short of the same date six months on
(`CaseLaw.registrationLastDay`). -/
def registeredUnder171 (noticed today : Day) : Bool := decide (today < plusMonths noticed 6)

/-- A last corrective action a month or more after the notice puts § 10-174
termination after § 10-171(d)'s six months: on the day they end, the property is
no longer registered and may not yet be terminated. -/
theorem termination_outlasts_six_months (noticed lastCorrection : Day)
    (h : plusMonths noticed 1 ≤ lastCorrection) :
    mayTerminate lastCorrection (plusMonths noticed 6) true true false = false ∧
      registeredUnder171 noticed (plusMonths noticed 6) = false := by
  have h1 := (plusMonths_bounds noticed).1.1
  have h2 := (plusMonths_bounds noticed).2.2.1.2
  have h3 := (plusMonths_bounds lastCorrection).2.2.1.1
  simp only [LawCore.Day.le_def, LawCore.Day.plus] at h h1 h2 h3
  have : ¬ plusMonths lastCorrection 6 ≤ plusMonths noticed 6 := by
    simp only [LawCore.Day.le_def]; omega
  simp [mayTerminate, registeredUnder171, this, LawCore.Day.lt_def]

/- Six months from 31 August 2027 end on 29 February 2028. -/
example : mayTerminate (date 2027 8 31) (date 2028 2 29) true true false = true ∧
    mayTerminate (date 2027 8 31) (date 2028 2 28) true true false = false := by decide

/-- § 10-176(a): if the manager "has failed to resolve all violations ... within a
6-month period" after the notice, the building official "shall extend the time
period ... for 12 months": the six months of § 10-171(d) and twelve more. -/
def registrationMonths (resolvedWithinSix : Bool) : Nat :=
  if resolvedWithinSix then 6 else 6 + 12

#guard registrationMonths false = 18

/-! ## § 10-175: transfer of ownership -/

/-- § 10-175(a), (b): notice to the building official and to prospective buyers
"at least 30 days prior". Days before transfer or closing. -/
def transferNoticeTimely (daysBefore : Nat) : Bool := 30 ≤ daysBefore

/-- § 10-175(c)(1)–(4): the good-faith showing; (d) failing it is "grounds for
denial". -/
def goodFaith (permits commenced committed documented : Bool) : Bool :=
  permits && commenced && committed && documented

/-- § 10-175(c), (d): the new owner's deadline, in days after the transfer: 180,
or, with an extension granted on day `g`, up to 90 days from `g`, whichever is
later. **A choice:** one extension, granted within the 180 days; the text sets
neither limit, only that no extension runs more than 90 days from its grant. -/
def transferDeadline (extension : Option (Nat × Nat)) : Nat :=
  match extension with
  | none => 180
  | some (grantedDay, days) => max 180 (grantedDay + min days 90)

/-- With the extension granted by day 180, the latest deadline is day 270. -/
theorem transfer_max (g d : Nat) (hg : g ≤ 180) : transferDeadline (some (g, d)) ≤ 270 := by
  simp only [transferDeadline]; omega

example : transferDeadline (some (180, 120)) = 270 := by decide
/-- An extension granted on day 60 adds nothing. -/
example : transferDeadline (some (60, 90)) = 180 := by decide
/-- Nothing in the text stops a grant after day 180; it would pass day 270. -/
example : transferDeadline (some (200, 90)) = 290 := by decide

/-! ## §§ 10-178, 10-179 -/

/-- § 10-178: the HRRB's name and address are public "For as long as the HRRB is
in the Program". -/
def listedOnline (inProgram : Bool) : Bool := inProgram

/-- § 10-179(b)–(d): the owner or manager completes the training; the manager
keeps records and produces them on written request. -/
def trainingViolation (completed recordsKept requested produced : Bool) : Bool :=
  !completed || !recordsKept || (requested && !produced)

/-! ### Questions for case law -/

namespace CaseLaw

def hrrbDivision : OpenQuestion where
  sections := [(.LG, "214.219")]
  question := "Houston Code §§ 10-152, 10-159, 10-173: with §§ 10-170 to 10-179 printed \
    under a Division 2 heading, do § 10-152's definitions ('when used in this division') \
    and § 10-159's $500 floor reach the HRRB sections, or only § 10-173's $250 floor?"
  assumed := "The printed heading is followed: §§ 10-170 to 10-179 are Division 2, \
    governed by § 10-173 (`fine173`); § 10-152's terms are read as meant for the \
    whole article, since it defines HRRB and the Program itself."

def registrationEnd : OpenQuestion where
  sections := [(.LG, "214.219")]
  question := "Houston Code §§ 10-171(d), 10-174(d): does HRRB registration end six \
    months after the notice of designation, or only when § 10-174(d) termination \
    conditions are met?"
  assumed := "Both are modelled (`registeredUnder171`, `mayTerminate`); neither is \
    taken as the law."

def defectiveLetter : OpenQuestion where
  sections := [(.LG, "214.219")]
  question := "Houston Code § 10-157(c)–(e): may an MFRB be inspected when the letter \
    was not sent as subsections (c) and (d) require, but the owner received and \
    understood it?"
  assumed := "No (`inspectionDelayed`): subsection (e) speaks only to a letter sent as \
    required."

def managerDefenseLimits : OpenQuestion where
  sections := [(.LG, "250.003")]
  question := "Houston Code § 10-173(d): does 'in accordance with section 250.003' \
    confine the manager's defense to employees and to property with a certificate of \
    occupancy or completion, as Local Government Code § 250.003 does?"
  assumed := "No: only the fifth-day deadline is read in (`managerLiable`); the \
    other reading is `managerLiableStateLimits`."

def transferExtension : OpenQuestion where
  sections := [(.LG, "214.219")]
  question := "Houston Code § 10-175(c), (d): must an extension be granted within the \
    180 days, and may there be more than one?"
  assumed := "One extension, granted within the 180 days (`transferDeadline`, \
    `transfer_max`)."

def registrationLastDay : OpenQuestion where
  sections := [(.LG, "214.219")]
  question := "Houston Code § 10-171(d): is the same date six months after the notice of \
    designation is issued still inside 'for six months from' that date?"
  assumed := "No (`registeredUnder171`)."

theorem registrationLastDay_settled : Settled registrationLastDay := sorry
theorem hrrbDivision_settled : Settled hrrbDivision := sorry
theorem registrationEnd_settled : Settled registrationEnd := sorry
theorem defectiveLetter_settled : Settled defectiveLetter := sorry
theorem managerDefenseLimits_settled : Settled managerDefenseLimits := sorry
theorem transferExtension_settled : Settled transferExtension := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10Habitability
