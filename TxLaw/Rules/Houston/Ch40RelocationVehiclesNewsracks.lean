import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles XVIII–XX: relocation of
# privately owned facilities, vehicles parked for sale, and newsracks

Written from the printed code (Supplement No. 92), §§ 40-391 to 40-460. Written out:
the facility registry (§ 40-392); relocation at the owner's expense
(§ 40-393), the 60-day notice of the capital plan (§ 40-394), the preliminary and
final notices (§§ 40-395, 40-396), the 60-day and five-business-day schedule
windows, the 180-day cap and force majeure (§ 40-396), the city's remedies, the
three-day transfer notice and the five-year re-relocation rule (§ 40-397), the
30-day and 10-day hearing clocks (§§ 40-398, 40-399), and Article IX's priority
(§ 40-400); the "for sale" parking offense, its four exceptions, the class C
penalty, and the one- and two-hour towing clocks (§§ 40-431 to 40-434); and the
newsrack permit: its ten-business-day clocks, three-year term, the four-violation
suspension rule (§§ 40-452, 40-453), the sign and plate sizes (§ 40-454), the
size and weight standards (§ 40-455), the placement distances (§ 40-456),
abandonment and seizure (§§ 40-457, 40-458), and the offenses (§ 40-460).

What the text leaves open, each stated as a theorem:

* **Chapter 685 of the Transportation Code is gone.** § 40-434(b) gives a right
  to contest a tow "under chapter 685 of the Texas Transportation Code"; that
  chapter is not in the state corpus (it was recodified as Occupations Code
  chapter 2308, subchapter J, whose § 2308.452 gives the hearing). The right
  survives under the new chapter (`tow_hearing_moved`).
* **A mailed notice starts no clock.** § 40-432(d)(2) allows a tow from private
  property "not sooner than two hours after the notice pursuant to section
  40-433 ... is attached to the vehicle"; § 40-433(1) allows a mailed notice
  instead, which is never attached, so (d)(2)'s two-hour wait has no starting
  point (`mailed_notice_never_ripens`). § 40-433 itself lets the police chief tow
  once notice has been mailed, so the vehicle is not immune; what is open is
  whether any wait applies, and from when (mailing, or receipt).
* **"Immediate" removal waits an hour.** A for-sale vehicle on public property
  is "subject to immediate removal" (§ 40-432(d)(1)), but (e) gives the person
  reached by phone "one hour to remove the vehicle" (`immediate_is_an_hour`).
* **At most eight newsracks in a row.** A group may not "extend for a distance of
  more than ten feet" and each rack is at least 15 inches wide (§§ 40-455(a),
  40-456(b)(2)): no group holds more than eight (`group_holds_at_most_eight`).
* **Business days and days.** A newsrack hearing examiner decides "within 15
  business days after the date of the hearing" on a permit appeal (§ 40-453(k))
  but "within 15 days" on a seizure (§ 40-458(f)); read as calendar days, the
  seizure decision comes about a week sooner (`decision_clocks_differ`).
* **A re-relocation within five years is the city's cost.** § 40-397(f): the
  city pays for moving a facility again within five years of a relocation under
  the article; at five years and a day, the owner pays (`five_year_rule`).

Choices, each marked "**A choice:**" where made: "within N days" includes day N;
a year is 365 days; a business week is 5 business days and 7 calendar days.

Not modelled: the confidentiality procedure of § 40-392(b); the city engineer's
design discretion (§ 40-393(b)); suits by the city attorney (§ 40-401);
citations by trained employees (§ 40-459); the maintenance standards of § 40-454(a)(1)–(5)
and the material standards of § 40-455(b)(1)–(3), (6)–(10) beyond the numbers.
Judgment standards ("sound engineering judgment", "good cause", "endangers
public safety", "severely damaged") are Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40RelocationVehiclesNewsracks

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 40-431 adopts Transportation Code § 502.001's "motor vehicle"; the hearing
§ 40-434 promised under former Transportation Code ch. 685 is now Occupations Code
§ 2308.452. -/
def cites : List (Code × String) := [(.TN, "502.001"), (.OC, "2308.452")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-391", "40-392", "40-393", "40-394", "40-395", "40-396", "40-397", "40-398",
   "40-399", "40-400", "40-431", "40-432", "40-433", "40-434", "40-451", "40-452",
   "40-453", "40-454", "40-455", "40-456", "40-457", "40-458", "40-460"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- § 1-6(a): at most $500 an offense where no other penalty is provided, each
day a separate offense: `Common.generalMaxFine`. -/
example : generalMaxFine 1 = dollars 500 := rfl

/-! ## 1. Article XVIII: relocation of privately owned facilities -/

/-- § 40-392(a): owners other than Article IX pipelines keep contact and location
information current; failing to is unlawful. -/
def registryOffense (isArticleIXPipeline infoCurrent : Bool) : Bool :=
  !isArticleIXPipeline && !infoCurrent

/-- § 40-393(a): the owner relocates "at the owner's sole expense" and bears the
city's losses from its delay; § 40-397(f): except as a franchise or § 40-234(k)
says, or a second relocation "within five years following" one under the
article, which the city pays. Days since the prior relocation. -/
def ownerPays (franchiseOtherwise : Bool) (priorRelocationDaysAgo : Option Nat) : Bool :=
  !franchiseOtherwise &&
    match priorRelocationDaysAgo with
    | some d => 5 * 365 < d
    | none => true

/-- § 40-394: notice of the adopted capital plan "within 60 days of its passage". -/
def capitalPlanNoticeTimely (passedDay noticeDay : Nat) : Bool := noticeDay ≤ passedDay + 60

/-- § 40-395: the notices "are for the purpose of coordination only and [are] not
a condition precedent" to the city's rights. -/
def cityRightsDependOnNotice : Bool := false

/-- § 40-396(c)–(d): the owner's schedule window: 60 days after a final notice,
extendable by up to 60 more; for a facility discovered during construction,
five business days. -/
inductive NoticeKind where
  | finalDesign | discovered
  deriving DecidableEq, Repr

def scheduleWindowDays (k : NoticeKind) (extension : Nat) : Nat :=
  match k with
  | .finalDesign => 60 + min extension 60
  | .discovered => 5      -- business days

/-- § 40-396(d): "No schedule ... longer than 180 days without written approval
of the director"; the clock stops for force majeure. Days of work, days lost to
force majeure. -/
def scheduleOk (relocationDays : Nat) (directorApproved : Bool) : Bool :=
  relocationDays ≤ 180 || directorApproved

def relocationDeadline (start allowed forceMajeureDays : Nat) : Nat := start + allowed + forceMajeureDays

/-- § 40-397(a), (d): with no agreed schedule when the window closes, the city
may sue or relocate and recover its cost; the owner waives damages claims. -/
def cityMayRelocate (windowEnd today : Nat) (scheduleAgreed : Bool) : Bool :=
  !scheduleAgreed && windowEnd < today

/-- § 40-397(c): the transfer notice goes "Not less than three days before" the
transfer is feasible; the owner must begin "within 24 hours after the expiration
of the third calendar day following the giving of notice", or the original is
deemed abandoned. Hours after the notice. -/
def transferDeadlineHours : Nat := 3 * 24 + 24

def originalAbandoned (hoursAfterNotice : Nat) (transferBegun : Bool) : Bool :=
  !transferBegun && transferDeadlineHours < hoursAfterNotice

/-- § 40-398: notice of the right to a hearing "within 30 days of the completion";
§ 40-399: the request "within 10 days from the mailing". -/
def hearingNoticeTimely (completedDay noticeDay : Nat) : Bool := noticeDay ≤ completedDay + 30
def relocationHearingTimely (mailedDay requestDay : Nat) : Bool := requestDay ≤ mailedDay + 10

/-- § 40-400: Article IX controls for its pipelines "to the extent inconsistent". -/
inductive Governing where
  | articleIX | articleXVIII
  deriving DecidableEq, Repr

def governs (isArticleIXPipeline inconsistent : Bool) : Governing :=
  if isArticleIXPipeline && inconsistent then .articleIX else .articleXVIII

/-! ## 2. Article XIX: vehicles parked for sale -/

/-- § 40-432(b): the four exceptions. -/
structure ForSaleFacts where
  /-- (1) a dealer lot with a certificate of occupancy and a TxDOT licence -/
  dealerLot : Bool := false
  /-- (2) a single vehicle at the owner-occupant's residence -/
  atOwnResidence : Bool := false
  vehiclesAtResidence : Nat := 1
  /-- (3) parked where the owner went for work or an errand -/
  onErrand : Bool := false
  /-- (4) a notarized permission on the windshield, on private property -/
  notarizedPermission : Bool := false
  onPrivateProperty : Bool := false
  deriving Repr

/-- § 40-432(a), (c): parking a vehicle with a for-sale writing is "a class C
misdemeanor", unless an exception applies. -/
def forSaleOffense (forSaleSign : Bool) (f : ForSaleFacts) : Bool :=
  forSaleSign && !f.dealerLot && !(f.atOwnResidence && f.vehiclesAtResidence ≤ 1) &&
    !f.onErrand && !(f.notarizedPermission && f.onPrivateProperty)

def forSaleGrade : Grade := .classC

/-- § 40-432(d)–(e), § 40-433: the earliest minute a for-sale vehicle may be towed.
Public property: at once, but one hour after any phone contact. Private property:
two hours after a notice is attached, and one hour after any contact. `none`:
no notice attached, so the private-property clock never starts. -/
def earliestTow (onPublic : Bool) (attachedAt contactAt : Option Nat) (now : Nat) : Option Nat :=
  let afterContact := match contactAt with
    | some c => c + 60
    | none => 0
  if onPublic then some (max now afterContact)
  else match attachedAt with
    | some a => some (max (a + 120) afterContact)
    | none => none

/-! ## 3. Article XX: newsracks -/

/-- § 40-452: a newsrack on the right-of-way needs a permit and a decal. -/
def newsrackOffense (permit decal : Bool) : Bool := !(permit && decal)

/-- § 40-453(c), (i): decide "within ten business days"; the applicant has "ten
business days from the receipt" to correct or appeal. Business days. -/
def newsrackDecisionTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 40-453(d): "A permit shall be valid for three years." -/
def newsrackPermitValid (issueDay day : Nat) : Bool := issueDay ≤ day && day < issueDay + 3 * 365

/-- § 40-453(j): suspension or termination needs "a minimum of four violations in
a 12-month period" with convictions or pleas; suspension "not to exceed six
months"; after termination, no new permit "for a period of 12 months". Days of
the convictions. -/
def suspensionGrounds (convictionDays : List Nat) : Bool :=
  convictionDays.any fun a => (convictionDays.filter fun b => a ≤ b && b < a + 365).length ≥ 4

def suspensionLengthOk (months : Nat) : Bool := months ≤ 6

/-- § 40-453(k): hearing "within 30 days"; notice "at least ten business days
prior"; decision "within 15 business days". § 40-458(d), (f): hearing within 30
days; decision "within 15 days". In calendar days, a business week as 7 days. -/
def permitAppealDecisionCalendarDays : Nat := 15 / 5 * 7
def seizureDecisionCalendarDays : Nat := 15

/-- § 40-454(a)(6)–(8), (b)(2): sign "no larger than 15 inches by 17 inches";
identifying information "no larger than three inches by five inches"; face plate
"no larger that four inches by seven inches"; refund information three by five. -/
def fits (w h maxW maxH : Nat) : Bool := (w ≤ maxW && h ≤ maxH) || (w ≤ maxH && h ≤ maxW)

def newsrackSignsOk (sign idInfo facePlate : Nat × Nat) : Bool :=
  fits sign.1 sign.2 15 17 && fits idInfo.1 idInfo.2 3 5 && fits facePlate.1 facePlate.2 4 7

/-- § 40-455(a): height 36–54 inches, width 15–25, depth 12–21; (b)(4): empty
weight at least 80 pounds coin-operated, 50 free; (b)(5): base at least 95 pounds,
23 inches front to back, no more than 1½ inches beyond each side, 3 inches high.
Lengths in half inches. -/
structure Newsrack where
  heightIn : Nat
  widthIn : Nat
  depthIn : Nat
  weightLb : Nat
  coinOperated : Bool
  baseWeightLb : Nat
  baseDepthHalfIn : Nat
  baseOverhangHalfIn : Nat
  baseHeightHalfIn : Nat
  deriving Repr

def newsrackBuiltOk (n : Newsrack) : Bool :=
  36 ≤ n.heightIn && n.heightIn ≤ 54 && 15 ≤ n.widthIn && n.widthIn ≤ 25 &&
    12 ≤ n.depthIn && n.depthIn ≤ 21 &&
    (if n.coinOperated then 80 ≤ n.weightLb else 50 ≤ n.weightLb) &&
    95 ≤ n.baseWeightLb && n.baseDepthHalfIn == 46 && n.baseOverhangHalfIn ≤ 3 &&
    n.baseHeightHalfIn == 6

/-- § 40-456(b)(2): a group "abutting" in a straight line, "no ... more than ten
feet" long, at least four feet from the next group, one rack per publication. -/
def groupOk (widths : List Nat) (feetToNextGroup : Nat) (publications : List Nat) : Bool :=
  widths.foldl (· + ·) 0 ≤ 120 && 4 ≤ feetToNextGroup && publications.Nodup

/-- § 40-456(b)(4), (c)(1), (d): the least distance, in feet, from each kind of
thing, by where the rack stands. -/
inductive Near where
  | hydrantOrEmergency | meterBenchPole | transitStop | alleyRampLoading | landscaping
  | windowDisplay | vault | crosswalk
  deriving DecidableEq, Repr

def minDistanceFeet (inCBDOrMajor : Bool) : Near → Nat
  | .hydrantOrEmergency => 3
  | .meterBenchPole => 3
  | .transitStop => if inCBDOrMajor then 10 else 5
  | .alleyRampLoading => 5
  | .landscaping => 3
  | .windowDisplay => 3
  | .vault => 3
  | .crosswalk => 20

def placementOk (inCBDOrMajor : Bool) (near : Near) (feet : Nat) : Bool :=
  minDistanceFeet inCBDOrMajor near ≤ feet

/-- § 40-456(b)(4)e., (c)(1)b.: clear pedestrian passage of at least three feet
(five in the CBD), or the ADA width if greater. Inches. -/
def clearPassageOk (inCBD : Bool) (adaInches clearInches : Nat) : Bool :=
  max (if inCBD then 60 else 36) adaInches ≤ clearInches

/-- § 40-456(c)(2): in the CBD, the back of the rack "not less than 18 inches nor
more than 24 inches from the face of the curb in no parking zones, otherwise, not
less than 36 inches and no more than 42 inches"; exempt behind a vending screen. -/
def curbSetbackOk (noParking behindScreen : Bool) (inches : Nat) : Bool :=
  behindScreen || (if noParking then 18 ≤ inches && inches ≤ 24 else 36 ≤ inches && inches ≤ 42)

/-- § 40-457: "remains empty for more than 31 days", or severely damaged: abandoned. -/
def newsrackAbandoned (daysEmpty : Nat) (severelyDamaged : Bool) : Bool :=
  severelyDamaged || 31 < daysEmpty

/-- § 40-458(a)–(b): seizure without notice only for no permit; otherwise after
ten business days without remedy or a hearing request. -/
def mayseize (permit : Bool) (businessDaysSinceNotice : Nat) (remedied hearingRequested : Bool) : Bool :=
  !permit || (10 < businessDaysSinceNotice && !remedied && !hearingRequested)

/-- § 40-458(g): unclaimed "within 31 calendar days", the city may dispose of it. -/
def mayDispose (seizedOrNoticeDay today : Nat) (claimed : Bool) : Bool :=
  !claimed && seizedOrNoticeDay + 31 < today

/-- § 40-460(c): taking "more than one copy" for resale, barter or to deprive
others is unlawful, except for the owner, publisher or distributor. -/
def copiesOffense (copies : Nat) (forbiddenPurpose authorized : Bool) : Bool :=
  1 < copies && forbiddenPurpose && !authorized

/-! ## 4. Statements and proofs -/

/-- § 40-397(f): moved again 4 years later, the city pays; 6 years later, the owner. -/
theorem five_year_rule :
    ownerPays false (some (4 * 365)) = false ∧ ownerPays false (some (5 * 365)) = false ∧
    ownerPays false (some (5 * 365 + 1)) = true ∧ ownerPays false none = true := by decide

/-- § 40-396(c): an extension cannot push the window past 120 days. -/
theorem window_at_most_120 (e : Nat) : scheduleWindowDays .finalDesign e ≤ 120 := by
  show 60 + min e 60 ≤ 120
  omega

/-- § 40-396(d): 181 days needs the director; force majeure extends the deadline
day for day. -/
example : scheduleOk 180 false = true ∧ scheduleOk 181 false = false ∧
    relocationDeadline 0 180 12 = 192 := by decide

/-- § 40-397(c): the owner has four days, 96 hours, from the notice to begin the transfer. -/
example : transferDeadlineHours = 96 ∧ originalAbandoned 96 false = false ∧
    originalAbandoned 97 false = true := by decide

/-- § 40-398, § 40-399: notice 30 days after completion, then 10 days to ask. -/
example : hearingNoticeTimely 0 30 = true ∧ relocationHearingTimely 30 40 = true ∧
    relocationHearingTimely 30 41 = false := by decide

/-- § 40-400: Article IX wins only where it conflicts. -/
example : governs true true = .articleIX ∧ governs true false = .articleXVIII := by decide

/-- § 40-432: two cars for sale at home is an offense; one is not. -/
example : forSaleOffense true { atOwnResidence := true, vehiclesAtResidence := 2 } = true ∧
    forSaleOffense true { atOwnResidence := true } = false := by decide

/-- A notarized permission counts on private property only. -/
example : forSaleOffense true { notarizedPermission := true } = true ∧
    forSaleOffense true { notarizedPermission := true, onPrivateProperty := true } = false := by decide

/-- § 40-432(c): a class C misdemeanor, at most $500. -/
example : maxFine forSaleGrade = 500 := by decide

/-- § 40-432(d)(1), (e): on public property, "immediate" removal waits an hour if
the seller answers the phone. -/
theorem immediate_is_an_hour :
    earliestTow true none none 100 = some 100 ∧ earliestTow true none (some 100) 100 = some 160 := by
  decide

/-- § 40-432(d)(2) with § 40-433(1): a vehicle on private property noticed only
by mail has no attached notice, and the two-hour clock never starts. (`none` is
"no time computed by (d)(2)"; § 40-433 still authorizes the tow.) -/
theorem mailed_notice_never_ripens (c : Option Nat) (now : Nat) :
    earliestTow false none c now = none := by
  simp [earliestTow]

/-- With a notice attached at minute 0 and the owner reached at minute 90, the
tow may come at minute 150. -/
example : earliestTow false (some 0) (some 90) 0 = some 150 := by decide

set_option maxRecDepth 100000 in
/-- § 40-434: the chapter cited is not in the state corpus; the hearing it
promised is Occupations Code § 2308.452, which is. -/
theorem tow_hearing_moved :
    citesExist [(.OC, "2308.452")] = true ∧ citesExist [(.TN, "685.001")] = false := by decide

/-- § 40-453(j): four convictions in a year allow suspension; four over more than
a year do not. -/
example : suspensionGrounds [0, 100, 200, 300] = true ∧ suspensionGrounds [0, 100, 200, 400] = false :=
  by decide

/-- § 40-453(k), § 40-458(f): 15 business days are 21 calendar days; the seizure
decision's 15 days, read as calendar days, are 6 fewer. -/
theorem decision_clocks_differ :
    permitAppealDecisionCalendarDays = 21 ∧
    permitAppealDecisionCalendarDays - seizureDecisionCalendarDays = 6 := by decide

/-- § 40-455: a coin rack 48 by 20 by 16 inches of 85 pounds on a proper base
passes; a free rack of 45 pounds fails. -/
example : newsrackBuiltOk ⟨48, 20, 16, 85, true, 100, 46, 2, 6⟩ = true := by decide
example : newsrackBuiltOk ⟨48, 20, 16, 45, false, 100, 46, 2, 6⟩ = false := by decide

/-- § 40-456(b)(2) with § 40-455(a): racks at least 15 inches wide in a group of
at most 120 inches: no more than eight. -/
theorem group_holds_at_most_eight (ws : List Nat) (hw : ∀ w ∈ ws, 15 ≤ w)
    (h : ws.foldl (· + ·) 0 ≤ 120) : ws.length ≤ 8 := by
  have key : ∀ (l : List Nat) (acc : Nat), (∀ w ∈ l, 15 ≤ w) →
      acc + 15 * l.length ≤ l.foldl (· + ·) acc := by
    intro l
    induction l with
    | nil => intro acc _; simp
    | cons x xs ih =>
      intro acc hx
      have h1 := ih (acc + x) (fun w hw' => hx w (List.mem_cons_of_mem x hw'))
      have h2 := hx x List.mem_cons_self
      simp only [List.foldl_cons, List.length_cons]
      omega
  have := key ws 0 hw
  omega

/-- Eight racks of 15 inches fit exactly. -/
example : groupOk (List.replicate 8 15) 4 [1, 2, 3, 4, 5, 6, 7, 8] = true := by decide
example : groupOk (List.replicate 9 15) 4 [1, 2, 3, 4, 5, 6, 7, 8, 9] = false := by decide

/-- § 40-456: a rack 7 feet from a bus stop is fine on a local street, not in the CBD. -/
example : placementOk false .transitStop 7 = true ∧ placementOk true .transitStop 7 = false := by decide

/-- § 40-456(c)(2): 20 inches from the curb in a no-parking zone, 40 elsewhere. -/
example : curbSetbackOk true false 20 = true ∧ curbSetbackOk false false 20 = false ∧
    curbSetbackOk false false 40 = true := by decide

/-- § 40-457: 31 empty days are not yet abandonment; 32 are. -/
example : newsrackAbandoned 31 false = false ∧ newsrackAbandoned 32 false = true := by decide

/-- § 40-458: an unpermitted rack can be seized at once; a permitted one only
after ten business days without remedy. -/
example : mayseize false 0 false false = true ∧ mayseize true 10 false false = false ∧
    mayseize true 11 false false = true := by decide

/-- § 40-460(c): one copy is never the offense. -/
theorem one_copy_ok (p a : Bool) : copiesOffense 1 p a = false := by
  simp [copiesOffense]

/-! ### Questions for case law -/

namespace CaseLaw

def mailedNoticeClock : OpenQuestion where
  sections := [(.TN, "502.001")]
  question := "Houston Code §§ 40-432(d)(2), 40-433(1): when a for-sale vehicle on \
    private property is noticed by mail, when may it be towed?"
  assumed := "Not decided; `earliestTow` gives no time for a notice not attached."

theorem mailedNoticeClock_settled : Settled mailedNoticeClock := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40RelocationVehiclesNewsracks
