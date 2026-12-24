import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 38: railroads

Written from the printed code (Supplement No. 92), in three passes:

1. **Types** – days (day 0 a Sunday), seconds of the day, a street crossing,
   a stretch of track.
2. **The text, clause by clause** – the § 38-1 definitions of a major street
   and a switch train; permits and right-of-way (§§ 38-2, 38-3); the § 38-4
   crossing categories, deadlines and review board; the § 38-5 license limit;
   the § 38-6 franchise terms and fee; drainage orders and their penalties
   (§ 38-7); the § 38-8 grade-separation hearing; blocked crossings and their
   reports (§§ 38-9, 38-10); gates, flagmen and lights (§§ 38-11 to 38-15);
   train speeds (§§ 38-18 to 38-20); whistles, switching and riding trains
   (§§ 38-21 to 38-23).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A gate cannot obey § 38-12 for a long train.** The gate must be kept
  "securely closed at the approach of and during the passage of any railway
  train", but "not ... closed longer than five (5) minutes at any one time".
  A train that takes more than five minutes to pass leaves no lawful way to
  work the gate (`long_train_no_lawful_gate`).
* **§ 38-19.1 and the "any train" limits.** § 38-18 sets 20 m.p.h. at
  crossings "Except as otherwise provided in section 38-19", and does not except
  § 38-19.1 (enacted in 1989, after § 38-18). On the Hempstead Road line § 38-19
  allows "any train" 30 m.p.h. while § 38-19.1 authorizes a first-class
  passenger train 60; on the Galveston, Houston and Henderson line it is 30
  against 45, and on the San Jacinto Street to 67th Street part, 20 (§ 38-18)
  against 45. If § 1-2's greater-restriction rule were applied between them,
  § 38-19.1 would never raise a limit (`passenger_section_never_raises_limit`)
  and would have no effect on any stretch it names (`strict_reading_leaves_19_1_idle`);
  read as the later, specific rule, it doubles the Hempstead limit
  (`specific_reading_doubles_hempstead`). The specific reading is the likelier
  one: § 1-2 speaks of a provision imposing "greater restrictions ... than the
  general provisions", not of a general provision overriding a specific grant,
  and the other reading leaves § 38-19.1 idle. An ambiguity in drafting (the
  missing cross-reference in § 38-18), not a contradiction.
* **§ 38-6(b) points to the wrong chapter.** Franchise crossings are to follow
  "the applicable specifications as set forth in section 39-4"; § 39-4 is
  "Penalties; enforcement" in Chapter 39, and the crossing specifications are in
  § 38-4 (`crossing_spec_reference_is_chapter_39`). § 38-4's history note reads
  "Code 1968, § 39-4": the reference is the 1968 number, left unchanged when the
  chapter was renumbered, so the intended section is plain.
* **The first year's franchise fee is a floor that exceeds a full year.**
  § 38-6(e) makes the first payment the greater of a prorated fee or $1,000.00;
  a full year's fee for a single track of 3,325 feet or less is under $1,000.00,
  so the part year costs more than any later whole year
  (`first_year_exceeds_full_year`). This is what the words say and is likely a
  deliberate minimum charge, not an arithmetic error; it is noted as an oddity.
* **The switch-train report can fall due on a closed day.** § 38-10(b) moves a
  Saturday or Sunday deadline to "the following Monday", and moves a holiday
  only when "the following day" is the holiday. Served on a Friday before a
  Monday holiday, the report is due that Monday, when city hall is closed
  (`friday_before_monday_holiday`). § 1-2's computation-of-time rule does not
  close it: that rule counts time "before any proceedings", and in any case
  yields where the Code has "otherwise provided", as § 38-10(b) has. A court
  might well extend the deadline by analogy; the words do not.
* **"Each and every ten (10) days"** in § 38-11(c) can count completed ten-day
  periods or periods begun; fifteen days late is one more $100 penalty or two
  (`ten_day_periods_can_differ`).

Checked and found consistent: the § 38-4 categories overlap (a designated
express street with 5,000 vehicles a day is both Category I and II) but both
call for the same permanent materials (`category_overlap_harmless`); every
street falls in some category (`every_street_categorized`).

Choices, each marked "**A choice:**" where made: "between the hours of A and B"
includes both ends; "15 full days from the date of the passage" leaves the day of
passage and fifteen whole days before the hearing day.

Not modelled: the identity of each named stretch of track in § 38-19 beyond
the ones that overlap § 38-19.1 (they are inputs: a stretch carries its
limit); whether something is "reasonable", "necessary" or "satisfactory to
the city engineer" (Bool inputs); the indemnity and reservation clauses of
§ 38-6(c), (d), (g), (j)–(l); § 38-24, whose heading the scan prints as
"See. 38-24". A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch38Railroads

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Chapter 38 cites no state statute; its penalties are municipal ordinance
penalties, enforced under Local Government Code § 54.001. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["38-1", "38-2", "38-3", "38-4", "38-5", "38-6", "38-7", "38-8", "38-9", "38-10",
   "38-11", "38-12", "38-13", "38-14", "38-15", "38-18", "38-19", "38-19.1", "38-20",
   "38-21", "38-22", "38-23"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

-- Days are Core's `Day`; seconds since midnight, Common's `hms`.

/-- A public street where it crosses a track. -/
structure Street where
  /-- designated a through or express street on the express street plan (§ 45-39(a)) -/
  expressDesignated : Bool
  /-- vehicles a day crossing the track, both directions added -/
  trafficCount : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### § 38-1: definitions -/

/-- § 38-1(1): a major street "a. Is a through or express street as designated
by the city traffic engineer ...; or b. Has a traffic count of 10,000 motor
vehicles or more per day over any railroad track intersecting it". -/
def majorStreet (s : Street) : Bool := s.expressDesignated || 10_000 ≤ s.trafficCount

/-- § 38-1(5): a switch train is "engaged solely in moving freight or passenger
cars within the city" between or within yards or to and from switch or spur
tracks, as distinct from a through train. -/
def switchTrain (solelyWithinCityYardMoves throughTrain : Bool) : Bool :=
  solelyWithinCityYardMoves && !throughTrain

/-! ### §§ 38-2, 38-3: permits and right-of-way -/

/-- § 38-2: "No railway company shall lay tracks within the limits of the city
without a special permit from the city council". -/
def mayLayTracks (specialPermit : Bool) : Bool := specialPermit

/-- § 38-3(a): no right-of-way "unless a map and profile of the grades ...
shall accompany the application", and "until such examination shall be made
and reported upon"; (b) on renewal of a franchise for existing track the city
engineer, with the director of administration and regulatory affairs
concurring, "may waive the requirement for filing a profile". -/
def rightOfWayGrantable (hasMap hasProfile engineerReported renewal profileWaived : Bool) :
    Bool :=
  hasMap && (hasProfile || (renewal && profileWaived)) && engineerReported

/-! ### § 38-4: grade crossings -/

/-- § 38-4(b)(1): "Category I: Major street". -/
def categoryI (s : Street) : Bool := majorStreet s

/-- § 38-4(b)(2): "a traffic count of 3,500 or more but less than 10,000". -/
def categoryII (s : Street) : Bool := 3_500 ≤ s.trafficCount && s.trafficCount < 10_000

/-- § 38-4(b)(3): "Any public street other than Categories I and II". -/
def categoryIII (s : Street) : Bool := !categoryI s && !categoryII s

inductive Material where
  /-- (c) "standard permanent type materials such as steel; ... full depth timber" -/
  | permanent
  /-- (d) "standard plain bituminous materials" -/
  | bituminous
  deriving DecidableEq, Repr

/-- § 38-4(c), (d): the least material each category the street is in calls for. -/
def materialsRequired (s : Street) : List Material :=
  (if categoryI s then [.permanent] else []) ++
  (if categoryII s then [.permanent] else []) ++
  (if categoryIII s then [.bituminous] else [])

/-- § 38-4(f): after notice that a crossing must be rebuilt, "in no event shall
such time exceed 120 days". -/
def repairDeadline (noticed : Day) : Day := noticed.plus 120

/-- § 38-4(g): a company "shall have ten days from the date it was notified" to
appeal to the grade crossing review board. -/
def appealDeadline (notified : Day) : Day := notified.plus 10

/-- § 38-4(h): the board's written decision "within five days after the date of
the hearing", "by a majority vote" of its three members. -/
def decisionDeadline (hearing : Day) : Day := hearing.plus 5
def boardSize : Nat := 3
def boardDecides (votesFor : Nat) : Bool := boardSize < 2 * votesFor

/-! ### § 38-5: licenses for city water and sewer lines -/

/-- § 38-5: the mayor may sign a crossing license on the railroad's "usual and
customary forms", "where the consideration to be paid by the city does not
exceed $10.00 in any one year", with no "special or extraordinary obligations". -/
def mayorMaySign (customaryForm : Bool) (yearlyConsideration : Cents) (extraordinary : Bool) :
    Bool :=
  customaryForm && yearlyConsideration ≤ dollars 10 && !extraordinary

/-! ### § 38-6: the franchise -/

/-- § 38-6(e): per track a year, "the fixed fee of $100.00, plus the charge of
$75.00 for the first 125 feet (or fraction thereof), and an additional $25.00
for each additional 100 feet (or fraction thereof)" of right-of-way occupied. -/
def annualFeePerTrack (feet : Nat) : Cents :=
  dollars 100 + (if feet = 0 then 0 else dollars 75 + dollars 25 * ((feet - 125 + 99) / 100))

/-- § 38-6(e), for a single track: the first year's payment is "the greater of: (1) A proportioned
amount ... according to the time remaining from the effective date ... until
the next succeeding first day of January; or (2) $1,000.00". **A choice:** the
proportion is by days, the effective date counted, of the calendar year (§ 1-2)
it falls in, 366 days in a leap year. Cents (any fraction of a cent dropped). -/
def firstYearPayment (feet : Nat) (effective : Day) : Cents :=
  let y := effective.ymd.1
  let remaining := daysBetween effective (date (y + 1) 1 1)
  let inYear := daysBetween (date y 1 1) (date (y + 1) 1 1)
  max (annualFeePerTrack feet * remaining / inYear) (dollars 1_000)

/-- § 38-6(e): "The first such payment shall be made within 30 days after the
effective date of the granting ordinance". -/
def firstPaymentDue (ordinanceEffective : Day) : Day := ordinanceEffective.plus 30

/-- § 38-6(f): the franchise does not take effect "until after the expiration
of 30 days after the granting ordinance has been duly passed ... and has been
approved by the mayor", and only if written acceptance is filed within that
time. The earliest day it can take effect. -/
def franchiseEarliestEffective (passedAndApproved : Day) : Day := passedAndApproved.plus 31

def franchiseTakesEffect (passedAndApproved acceptanceFiled : Day) : Bool :=
  acceptanceFiled ≤ passedAndApproved.plus 30

/-- § 38-6(f): "a term of 15 years ... unless some shorter term is specified". -/
def termYears (shorter : Option Nat) : Nat := min 15 (shorter.getD 15)

/-- § 38-6(i): the company may end the franchise "by giving the city 60 days'
written notice". -/
def voluntaryTerminationEffective (notice : Day) : Day := notice.plus 60

/-- § 38-6(i): the city may annul the franchise for "failure to commence
installation of the tracks within 90 days after the franchise takes effect".
`commenced` is the day installation began, if it has; until the 90 days have
passed on `today`, not yet having begun is no failure. -/
def forfeitableForDelay (franchiseEffective : Day) (commenced : Option Day) (today : Day) : Bool :=
  match commenced with
  | some c => franchiseEffective.plus 90 < c
  | none => franchiseEffective.plus 90 < today

/-- § 38-6(m): council's termination "shall not be effective until 60 days
after the company's receipt of written notice thereof delivered to it by
registered mail". -/
def councilTerminationEffective (received : Day) : Day := received.plus 60

/-! ### § 38-7: drainage and street improvements -/

/-- § 38-7(f): the officer in charge is "punished by a fine as provided in
section 1-6" ($500.00 at most) and "each day such violation is continued shall
constitute a separate offense"; the company owes "a civil penalty of $50.00 per
day". -/
-- The officer's maximum is Common's `generalMaxFine daysLate`.
def companyCivilPenalty (daysLate : Nat) : Cents := perDay (dollars 50) daysLate

/-! ### § 38-8: grade separation -/

/-- § 38-8(a)(1): "no such hearing shall be set for any date prior to the
elapse of 15 full days from the date of the passage of the resolution".
**A choice:** the day of passage does not count, and fifteen whole days pass
before the hearing day. -/
def earliestHearing (passed : Day) : Day := passed.plus 16

/-- § 38-8(b)(2): the four ways to separate the grades. -/
inductive Separation where
  | lowerTracks | raiseTracks | underpass | overpass
  deriving DecidableEq, Repr

/-- § 38-8(b)(4): the cost "paid by the railroad company, or all by the city, or
part by the company and part by the city"; shares in percent. -/
def apportionmentValid (railroadPct cityPct : Nat) : Bool := railroadPct + cityPct == 100

/-! ### §§ 38-9, 38-10: blocked crossings -/

/-- § 38-9: an officer, agent, servant or receiver "who willfully obstructs for
more than five minutes at any one time any street ... by permitting a train to
stand on or across such crossing". -/
def obstructionOffense (willful : Bool) (standingSeconds : Nat) : Bool :=
  willful && 300 < standingSeconds

/-- § 38-9: "fined not less than $50.00 nor more than $500.00". -/
def obstructionFineOk (fine : Cents) : Bool := dollars 50 ≤ fine && fine ≤ dollars 500

/-- § 38-10(a): a written report of every obstruction "within one week thereafter". -/
def crewReportDeadline (obstructed : Day) : Day := obstructed.plus 7

/-- § 38-10(b): the traffic engineer may demand a report when "a major street
has been blocked at a railroad crossing by a switch train for a longer period
than five minutes at one time". -/
def mayDemandReport (s : Street) (isSwitchTrain : Bool) (blockedSeconds : Nat) : Bool :=
  majorStreet s && isSwitchTrain && 300 < blockedSeconds

/-- City hall is open on a weekday that is not a holiday. -/
def cityHallOpen (holiday : Holidays) (d : Day) : Bool := isBusinessDay holiday d

/-- § 38-10(b): the report is due "not later than 5:00 p.m. of the day following
the day of service", but if that day is "a Saturday or a Sunday ... on the
following Monday by 5:00 p.m.", and if it is "a legal holiday ... the next day
thereafter when the city hall shall be open". -/
def switchReportDue (holiday : Holidays) (served : Day) : Day :=
  let f := served.plus 1
  if isSaturday f then f.plus 2
  else if isSunday f then f.plus 1
  else if holiday f then (f.plus 1).rollPast fun d => !cityHallOpen holiday d
  else f

/-! ### §§ 38-11 to 38-13: gates, guards and flagmen -/

/-- § 38-11(a): the city secretary serves the council's resolution "within ten
(10) days after passage". -/
def serviceDeadline (passed : Day) : Day := passed.plus 10

/-- § 38-11(c): "a civil penalty of one hundred dollars ($100.00) for every
failure", and "each and every ten (10) days after the expiration of the time so
fixed ... shall constitute a separate and distinct offense". Counting completed
ten-day periods after the deadline, on top of the first failure. `daysLate` is
days past the time fixed; at 0 there is no failure and no penalty. -/
def gatePenaltyCompleted (daysLate : Nat) : Cents :=
  if daysLate = 0 then 0 else dollars 100 * (1 + daysLate / 10)

/-- The same, counting each ten-day period begun. -/
def gatePenaltyBegun (daysLate : Nat) : Cents :=
  if daysLate = 0 then 0 else dollars 100 * (1 + (daysLate + 9) / 10)

/-- § 38-12: the gate is closed from `closeAt` to `openAt`; the train approaches
at `approach` and has passed at `passed` (seconds). The gate must be closed
"at the approach of and during the passage", and "the crossing shall not be
kept closed longer than five (5) minutes at any one time". -/
def gateLawful (closeAt openAt approach passed : Nat) : Bool :=
  closeAt ≤ approach && passed ≤ openAt && openAt - closeAt ≤ 300

/-- § 38-12: "a criminal penalty of not less than fifty dollars ($50.00) nor
more than five hundred dollars ($500.00)". -/
def gateFineOk (fine : Cents) : Bool := dollars 50 ≤ fine && fine ≤ dollars 500

/-- § 38-13: flagmen "by day and night" at crossings the council designates,
"except at crossings where the railroad company maintains electric warning
devices approved by the traffic engineer". -/
def flagmanRequired (designated approvedElectricDevices : Bool) : Bool :=
  designated && !approvedElectricDevices

/-! ### §§ 38-14, 38-15: lighting -/

/-- § 38-14(a): the light "of not less than fifty (50) watts, and ... not more
than seventy-five (75) feet distant from the nearest rail ... and not less than
twenty-two (22) feet distant from the ground". -/
def lightMeetsSpec (watts feetFromRail feetAboveGround : Nat) : Bool :=
  50 ≤ watts && feetFromRail ≤ 75 && 22 ≤ feetAboveGround

/-- § 38-14: a light must burn at a crossing the council designated (on finding
regular night trains and a need, (b)), unless a standard safety device or
watchman is there ((d)), and only while the city's street lights burn ((c)). -/
def lightRequired14 (designated safetyDeviceOrWatchman streetLightsOn : Bool) : Bool :=
  designated && !safetyDeviceOrWatchman && streetLightsOn

/-- § 38-15(a): "Regardless of whether trains are customarily and regularly
operated over a railroad crossing at night", the council may find a need, and
the company "shall erect, establish and maintain" a light; (d) the section is
"cumulative". -/
def lightRequired (designated14 safetyDeviceOrWatchman streetLightsOn need15 : Bool) : Bool :=
  lightRequired14 designated14 safetyDeviceOrWatchman streetLightsOn || need15

/-- § 38-15(b): the city may pay "up to one-half of the cost of electrical power". -/
def cityShareOk (cityShare powerCost : Cents) : Bool := 2 * cityShare ≤ powerCost

/-! ### §§ 38-18 to 38-20: train speeds at crossings -/

/-- A stretch of track: whether it crosses streets, the limit § 38-19 sets for
"any train" there, and the limit § 38-19.1 sets for a "first class passenger
train" there. -/
structure Stretch where
  crossesStreets : Bool
  sec19 : Option Nat
  sec19_1 : Option Nat
  deriving DecidableEq, Repr

/-- § 38-19(1)i. (30 m.p.h., the Texas and New Orleans line along Hempstead
Road, "from a point one hundred (100) feet south of Antoine to the north
corporate limits") and § 38-19.1(2)a. (60 m.p.h. for first-class passenger
trains, the same words). -/
def hempstead : Stretch := ⟨true, some 30, some 60⟩

/-- § 38-19(1)a. (30 m.p.h., the Galveston, Houston and Henderson line "from a
point one hundred (100) feet east of ... 67th Street, to a point one hundred
(100) feet southeast of ... Park Terrace Boulevard") and § 38-19.1(1)a. (45). -/
def ghh67thToParkTerrace : Stretch := ⟨true, some 30, some 45⟩

/-- § 38-19.1(1)a.: the same line "south from the Southern Pacific ... line at San
Jacinto Street" to 67th Street, which § 38-19 does not list. -/
def ghhSanJacintoTo67th : Stretch := ⟨true, none, some 45⟩

/-- § 38-18: "twenty (20) miles per hour" onto any street crossing, "Except as
otherwise provided in section 38-19"; § 38-20: "Where no streets are crossed ...
the speed of trains ... is not restricted". The limit for any train. -/
def anyTrainLimit (t : Stretch) : Option Nat :=
  if t.crossesStreets then some (t.sec19.getD 20) else none

/-- A first-class passenger train, read with § 1-2 ("the provision imposing the
greater restriction ... shall be deemed to be controlling"): the lowest limit
that applies. -/
def passengerLimitStrict (t : Stretch) : Option Nat :=
  (anyTrainLimit t).map fun l => match t.sec19_1 with
    | some p => min l p
    | none => l

/-- A first-class passenger train, reading § 38-19.1 as the later, specific rule
that displaces §§ 38-18 and 38-19 where it speaks. -/
def passengerLimitSpecific (t : Stretch) : Option Nat :=
  if t.crossesStreets then some (t.sec19_1.getD (t.sec19.getD 20)) else none

/-- An offense of speed onto a crossing. -/
def speeding (limit : Option Nat) (mph : Nat) : Bool :=
  match limit with
  | some l => l < mph
  | none => false

/-! ### §§ 38-21 to 38-23 -/

/-- § 38-21: no whistle or blast "for a longer period of time than five (5)
seconds, except when there is imminent danger of an accident". -/
def whistleOffense (seconds : Nat) (imminentDanger : Bool) : Bool :=
  5 < seconds && !imminentDanger

/-- § 38-22(b): crossing North San Jacinto Street at Allen Street "between the
hours of 7:00 a.m. to 9:00 a.m. and between the hours of 4:00 p.m. to 6:00 p.m."
needs a permit, "Except on Saturdays, Sundays or official city holidays".
**A choice:** both ends included. -/
def switchingPermitNeeded (holiday : Holidays) (d : Day) (s : Nat) : Bool :=
  isBusinessDay holiday d &&
  (inWindow (hms 7 0 0) (hms 9 0 0) s || inWindow (hms 16 0 0) (hms 18 0 0) s)

def sanJacintoOffense (holiday : Holidays) (d : Day) (s : Nat) (permit : Bool) : Bool :=
  switchingPermitNeeded holiday d s && !permit

/-- § 38-22(a): no switching of freight trains on "any part of Commerce Avenue ...
between San Jacinto and York (Travis) Streets". -/
def commerceAvenueOffense (switchingFreight onCommerceBetween : Bool) : Bool :=
  switchingFreight && onCommerceBetween

/-- § 38-23: unlawful to "jump off or on, cling to or hang on any railway engine or
car, while the same is in motion, such person not being a paying passenger, an
employee, or an official of the railroad company". -/
def ridingOffense (inMotion payingPassenger employee official : Bool) : Bool :=
  inMotion && !(payingPassenger || employee || official)

/-- § 1-6(a): where no specific penalty is given, "a fine of not exceeding
$500.00", each day a separate offense (§§ 38-10, 38-13, 38-14(e), 38-18 to
38-23): Common's `generalFineCap` and `generalMaxFine`. -/
example : generalFineCap = dollars 500 := rfl

/-! ## 3. Statements and proofs -/

/-- Every street is in at least one category. -/
theorem every_street_categorized (s : Street) :
    categoryI s = true ∨ categoryII s = true ∨ categoryIII s = true := by
  unfold categoryIII; cases categoryI s <;> cases categoryII s <;> simp

/-- Category III never overlaps I or II. -/
theorem categoryIII_exclusive (s : Street) (h : categoryIII s = true) :
    categoryI s = false ∧ categoryII s = false := by
  unfold categoryIII at h; cases h1 : categoryI s <;> cases h2 : categoryII s <;> simp_all

/-- A designated express street carrying 5,000 vehicles is in Categories I and
II at once, and both call for permanent materials. -/
theorem category_overlap_harmless :
    let s : Street := ⟨true, 5_000⟩
    categoryI s = true ∧ categoryII s = true ∧ materialsRequired s = [.permanent, .permanent] := by
  decide

/-- No street is ever required to have both materials. -/
theorem materials_never_conflict (s : Street) :
    ¬ (Material.permanent ∈ materialsRequired s ∧ Material.bituminous ∈ materialsRequired s) := by
  unfold materialsRequired categoryIII
  cases categoryI s <;> cases categoryII s <;> simp

/-- Without designation, 10,000 vehicles a day is the line between II and I. -/
example : categoryII ⟨false, 9_999⟩ = true ∧ categoryI ⟨false, 10_000⟩ = true ∧
    categoryIII ⟨false, 3_499⟩ = true := by decide

/-- Two of the three board members decide. -/
example : boardDecides 2 = true ∧ boardDecides 1 = false := by decide

/-- § 38-5: an $11 yearly fee is beyond the mayor's authority. -/
example : mayorMaySign true (dollars 10) false = true ∧
    mayorMaySign true (dollars 11) false = false := by decide

/-- § 38-6(e) worked: 125 feet costs $175; 126 feet $200; 225 feet $200; 226 feet $225. -/
example : annualFeePerTrack 125 = dollars 175 ∧ annualFeePerTrack 126 = dollars 200 ∧
    annualFeePerTrack 225 = dollars 200 ∧ annualFeePerTrack 226 = dollars 225 := by decide

/-- A full year's fee stays under $1,000.00 up to 3,325 feet. -/
theorem full_year_under_floor (feet : Nat) (h : feet ≤ 3_325) :
    annualFeePerTrack feet < dollars 1_000 := by
  show (100 * 100 + (if feet = 0 then 0 else 75 * 100 + 25 * 100 * ((feet - 125 + 99) / 100)) : Nat)
    < 1_000 * 100
  split <;> omega

/-- So for any such track, the first part year costs more than a full later year,
however few days are left in it. -/
theorem first_year_exceeds_full_year (feet : Nat) (effective : Day) (h : feet ≤ 3_325) :
    annualFeePerTrack feet < firstYearPayment feet effective := by
  exact Nat.lt_of_lt_of_le (full_year_under_floor feet h) (Nat.le_max_right _ _)

/-- 40,000 feet costs $10,150 a year; with 100 days of 2027 left the first
payment is 100/365 of that, $2,780.82. -/
example : firstYearPayment 40_000 (date 2027 9 23) = 2_780_82 := by decide

/- In a leap year the whole year costs the annual fee, not 366/365 of it, and
from 29 February 2028 the share is 307/366. -/
example : firstYearPayment 40_000 (date 2028 1 1) = 10_150_00 ∧
    firstYearPayment 40_000 (date 2028 2 29) = 8_513_79 := by decide

/-- A 3,426-foot track is the first whose full year passes $1,000. -/
example : annualFeePerTrack 3_425 = dollars 1_000 ∧ annualFeePerTrack 3_426 = dollars 1_025 := by
  decide

/-- If the granting ordinance takes effect on passage, the first payment falls
due (day 30) before the franchise can take effect (day 31). -/
theorem payment_before_franchise (d : Day) :
    firstPaymentDue d < franchiseEarliestEffective d := by
  show d.n + 30 < d.n + 31; omega

/-- § 38-7(f): ten days late, the officer faces up to $5,000 and the company $500. -/
example : generalMaxFine 10 = dollars 5_000 ∧ companyCivilPenalty 10 = dollars 500 := by decide

/-- § 38-9 and § 38-12 share the $50–$500 range and the five-minute mark. -/
example : obstructionOffense true 300 = false ∧ obstructionOffense true 301 = true ∧
    obstructionOffense false 3_600 = false := by decide

/-- § 38-10(b): served Monday, March 2, 2026, due Tuesday; served Friday, March 6,
due Monday, March 9; served Saturday, March 7, due Monday. -/
example : switchReportDue noHolidays (date 2026 3 2) = date 2026 3 3 ∧
    switchReportDue noHolidays (date 2026 3 6) = date 2026 3 9 ∧
    switchReportDue noHolidays (date 2026 3 7) = date 2026 3 9 := by decide

/-- Served Thursday, March 5 before a Friday holiday: due Monday, March 9. -/
example : switchReportDue (· == date 2026 3 6) (date 2026 3 5) = date 2026 3 9 := by decide

/-- Served Friday, March 6 before a Monday holiday (March 9): § 38-10(b) makes it
due that Monday, a day city hall is closed. -/
theorem friday_before_monday_holiday :
    let hol : Holidays := (· == date 2026 3 9)
    switchReportDue hol (date 2026 3 6) = date 2026 3 9 ∧ cityHallOpen hol (date 2026 3 9) = false := by decide

/-- § 38-11(c): fifteen days late is $200 counting completed periods, $300
counting periods begun. -/
theorem ten_day_periods_can_differ :
    gatePenaltyCompleted 15 = dollars 200 ∧ gatePenaltyBegun 15 = dollars 300 := by decide

/-- The two counts never differ by more than one penalty. -/
theorem gate_counts_close (n : Nat) :
    gatePenaltyCompleted n ≤ gatePenaltyBegun n ∧
    gatePenaltyBegun n ≤ gatePenaltyCompleted n + dollars 100 := by
  unfold gatePenaltyCompleted gatePenaltyBegun
  split
  · decide
  · show 100 * 100 * (1 + n / 10) ≤ 100 * 100 * (1 + (n + 9) / 10) ∧
      100 * 100 * (1 + (n + 9) / 10) ≤ 100 * 100 * (1 + n / 10) + 100 * 100
    omega

/-- § 38-11(c): finished on the last day allowed is no failure and no penalty;
one day late is $100 counting completed ten-day periods and $200 counting
periods begun. -/
example : gatePenaltyCompleted 0 = 0 ∧ gatePenaltyBegun 0 = 0 ∧
    gatePenaltyCompleted 1 = dollars 100 ∧ gatePenaltyBegun 1 = dollars 200 := by decide

/-- § 38-12: a train that takes more than five minutes to pass leaves no lawful
way to work the gate. -/
theorem long_train_no_lawful_gate (approach passed : Nat) (h : approach + 300 < passed)
    (closeAt openAt : Nat) : gateLawful closeAt openAt approach passed = false := by
  unfold gateLawful
  cases h1 : decide (closeAt ≤ approach) <;> cases h2 : decide (passed ≤ openAt) <;>
    simp_all <;> omega

/-- A train passing in four minutes can be gated lawfully. -/
example : gateLawful 0 280 30 270 = true := by decide

/-- § 38-13: approved electric warning devices replace flagmen. -/
example : flagmanRequired true true = false ∧ flagmanRequired true false = true := by decide

/-- § 38-14(a): the light's three limits, at their edges. -/
example : lightMeetsSpec 50 75 22 = true ∧ lightMeetsSpec 49 75 22 = false ∧
    lightMeetsSpec 50 76 22 = false ∧ lightMeetsSpec 50 75 21 = false := by decide

/-- § 38-15 reaches where § 38-14 does not: a crossing with a watchman, while
street lights are off, can still be required to be lit. -/
theorem section_15_cumulative :
    lightRequired14 true true false = false ∧ lightRequired true true false true = true := by
  decide

/-- Half the power bill and no more. -/
example : cityShareOk 50 100 = true ∧ cityShareOk 51 100 = false := by decide

/-- Read with § 1-2's greater-restriction rule, § 38-19.1 never lets a passenger
train go faster than any train may. -/
theorem passenger_section_never_raises_limit (t : Stretch) (l : Nat)
    (h : passengerLimitStrict t = some l) : ∃ a, anyTrainLimit t = some a ∧ l ≤ a := by
  unfold passengerLimitStrict at h
  cases ha : anyTrainLimit t with
  | none => simp [ha] at h
  | some a =>
    refine ⟨a, rfl, ?_⟩
    simp only [ha, Option.map_some, Option.some.injEq] at h
    cases hp : t.sec19_1 <;> simp [hp] at h <;> omega

/-- On the strict reading, § 38-19.1 changes nothing on any stretch it names. -/
theorem strict_reading_leaves_19_1_idle :
    passengerLimitStrict hempstead = anyTrainLimit hempstead ∧
    passengerLimitStrict ghh67thToParkTerrace = anyTrainLimit ghh67thToParkTerrace ∧
    passengerLimitStrict ghhSanJacintoTo67th = anyTrainLimit ghhSanJacintoTo67th := by decide

/-- On those readings: at Hempstead Road, 30 or 60; on the GH&H south of 67th
Street, 30 or 45; north of it, 20 or 45. -/
theorem specific_reading_doubles_hempstead :
    passengerLimitStrict hempstead = some 30 ∧ passengerLimitSpecific hempstead = some 60 ∧
    passengerLimitStrict ghh67thToParkTerrace = some 30 ∧
    passengerLimitSpecific ghh67thToParkTerrace = some 45 ∧
    passengerLimitStrict ghhSanJacintoTo67th = some 20 ∧
    passengerLimitSpecific ghhSanJacintoTo67th = some 45 := by decide

/-- A first-class passenger train at 50 m.p.h. on Hempstead Road: an offense on
one reading, not the other. -/
example : speeding (passengerLimitStrict hempstead) 50 = true ∧
    speeding (passengerLimitSpecific hempstead) 50 = false := by decide

/-- § 38-20: with no crossing there is no city limit. -/
example : speeding (anyTrainLimit ⟨false, none, none⟩) 90 = false := by decide

/-- § 38-21: five seconds is lawful, six is not, unless danger is imminent. -/
example : whistleOffense 5 false = false ∧ whistleOffense 6 false = true ∧
    whistleOffense 30 true = false := by decide

/-- § 38-22(b): Monday, March 2, 2026, 8 a.m. needs a permit; Saturday, March 7
does not; Monday noon does not; that Monday as a holiday does not. -/
example : switchingPermitNeeded noHolidays (date 2026 3 2) (hms 8 0 0) = true ∧
    switchingPermitNeeded noHolidays (date 2026 3 7) (hms 8 0 0) = false ∧
    switchingPermitNeeded noHolidays (date 2026 3 2) (hms 12 0 0) = false ∧
    switchingPermitNeeded (· == date 2026 3 2) (date 2026 3 2) (hms 8 0 0) = false := by decide

/-- § 38-23: a railroad employee may jump on a moving car; anyone else may not. -/
example : ridingOffense true false true false = false ∧
    ridingOffense true false false false = true := by decide

/-- § 38-8: the earliest hearing on a resolution passed day 0 is day 16; the
cost split must add to the whole. -/
example : earliestHearing ⟨0⟩ = ⟨16⟩ ∧ apportionmentValid 60 40 = true ∧
    apportionmentValid 60 30 = false := by decide

/-- § 38-6(f), (i): an acceptance on day 30 after approval is in time; day 31 is
not. Track begun 91 days after the franchise takes effect is forfeitable; track
not yet begun is forfeitable only once the 90 days have passed. -/
example : franchiseTakesEffect ⟨0⟩ ⟨30⟩ = true ∧ franchiseTakesEffect ⟨0⟩ ⟨31⟩ = false ∧
    forfeitableForDelay ⟨31⟩ (some ⟨121⟩) ⟨200⟩ = false ∧
    forfeitableForDelay ⟨31⟩ (some ⟨122⟩) ⟨200⟩ = true ∧
    forfeitableForDelay ⟨31⟩ none ⟨40⟩ = false ∧
    forfeitableForDelay ⟨31⟩ none ⟨121⟩ = false ∧
    forfeitableForDelay ⟨31⟩ none ⟨122⟩ = true := by
  decide

/-- § 38-6(b)'s "section 39-4" is in Chapter 39, under the heading "Penalties;
enforcement": not crossing specifications. -/
def headingOf (label : String) : Option String :=
  (TxLaw.Houston.Gen.code.findSome? fun ch =>
    ch.sections.find? fun s => s.label == label).map (·.heading)

#guard headingOf "39-4" == some "Penalties; enforcement"
#guard headingOf "38-4" == some "Duty to reconstruct or construct grade crossings"

/-- The wrong-chapter reference, as a statement over the parsed code. -/
def crossing_spec_reference_is_chapter_39 : Bool :=
  headingOf "39-4" == some "Penalties; enforcement"

#guard crossing_spec_reference_is_chapter_39

/-! ### Questions for case law -/

namespace CaseLaw

def passengerSpeed : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 38-18, 38-19, 38-19.1: may a first-class passenger \
    train run onto a crossing at the § 38-19.1 speed where § 38-19 or § 38-18 sets a \
    lower limit for any train, given that § 38-18 excepts only § 38-19?"
  assumed := "Both readings are modelled (`passengerLimitStrict`, `passengerLimitSpecific`); \
    the specific reading is likelier, since the strict one leaves § 38-19.1 idle."

def tenDayPeriods : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 38-11(c): does each ten days after the deadline count when \
    begun or only when completed?"
  assumed := "Both readings are modelled (`gatePenaltyCompleted`, `gatePenaltyBegun`)."

def longTrainGate : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 38-12: when a train takes more than five minutes to pass, \
    which duty yields: keeping the gate closed during passage, or the five-minute limit?"
  assumed := "Neither; `long_train_no_lawful_gate` shows the two cannot both be met."

def firstYearProportion : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 38-6(e): is the first year's 'proportioned amount' figured by \
    days or by months, and is the effective date itself counted?"
  assumed := "By days of that calendar year, the effective date counted (`firstYearPayment`)."

theorem firstYearProportion_settled : Settled firstYearProportion := sorry
theorem passengerSpeed_settled : Settled passengerSpeed := sorry
theorem tenDayPeriods_settled : Settled tenDayPeriods := sorry
theorem longTrainGate_settled : Settled longTrainGate := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch38Railroads
