import TxLaw.Rules.Core
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 1: general provisions

Written from the printed code (Supplement No. 92). Chapter 1 holds the rules
every other chapter leans on: how time is counted and which of two limits
controls (§ 1-2), the general penalty and its per-day count (§ 1-6), aiding
(§ 1-7), the saving clause (§ 1-5), the criminal-history procedure and
look-back periods for licenses (§§ 1-9, 1-10), the sworn declaration (§ 1-11),
the 30-day grace period for late renewals (§ 1-12), the yearly CPI fee
increase (§ 1-13), the administrative fee (§ 1-14) and the fingerprint check
(§ 1-15).

Days are numbered (`Nat`), with day `0` a Sunday; elapsed time in § 1-10 is
counted in whole calendar months, as § 1-2 makes "month" a calendar month.
Money is in cents where the CPI rounds, in dollars elsewhere.

What the text leaves open, each stated as a theorem:

* **The general penalty's proviso reads two ways.** § 1-6(a) caps the fine at
  $500 and adds that "no penalty shall be greater or less than the penalty
  provided for the same or a similar offense under the laws of the state".
  If "the penalty" is the state's highest fine, then where the state fine runs
  to $2,000 (a Class B misdemeanor) no fine meets both
  (`general_penalty_proviso_conflict`). If it is the state's range, every fine
  up to $500 lies inside a $0–$2,000 range and there is no conflict
  (`proviso_range_reading_no_conflict`). A Class B offense also carries jail,
  which no ordinance fine can match, which favours the range reading.

Not a finding: § 1-6(b)'s knowing rule applies only where "the offense is
punishable by a fine exceeding $500.00", so it never reaches the general
penalty (`knowing_rule_never_reaches_general_penalty`). That is by design: it
tracks Penal Code § 6.02(f), made applicable by § 1-2(b), which forbids an
ordinance punishable by more than the Class C fine from dispensing with a
culpable mental state.
* **Computation of time speaks only of time *before* proceedings.** § 1-2
  counts "a certain length of time before any proceedings"; the Code's
  deadlines that run *after* an event (§ 1-9's 30 days, § 1-12's 30-day grace)
  are outside its words. Read with or without the Sunday/holiday extension,
  the two differ when the 30th day is a Sunday (`after_event_readings_differ`).
* **The taxicab ten-day rule is measured from a date not yet set.** § 1-9(a)(2)
  requires taxicab applicants to file "at least ten days prior to the date on
  which the hearing is to be held", but the hearing is noticed only after the
  evidence arrives; whether the applicant can comply depends wholly on when
  the city sets the hearing (`taxicab_ten_days_set_by_city`).
* **Game rooms: seven years or two?** § 1-10(a)'s lead-in denies a license for
  a listed conviction "within the seven-year period", while item (3), for game
  rooms, adds "and ... less than two years have elapsed" for a misdemeanor.
  A misdemeanor three years old is a ground under one and not the other
  (`game_room_two_readings`).
* **§ 1-10(c)'s deferred adjudication has no end.** (a)(ii) bars an applicant
  on deferred adjudication only until five years after supervision ends; (c)(ii)
  says only "is subject to deferred adjudication". Read as "ever placed on" it
  bars forever (`deferred_adjudication_c_has_no_end`).
* **A parking-lot fee is also a user fee.** § 1-13(b) defines "parking fee"
  (to park in a city-owned lot) and "user fee" (for the use of a city-owned
  facility), and excludes user fees from the CPI increase; every parking fee
  meets the user-fee definition (`parking_fee_is_user_fee`).
* **A $50 fee crosses § 1-14's line after one CPI increase.** The $50.00
  threshold is not itself a fee and is not indexed; a 2% increase takes a
  $50.00 fee to $51.00 and brings on the administrative fee
  (`cpi_pushes_fee_over_admin_threshold`).

Choices, each marked "**A choice:**" where made.

Not modelled: § 1-1 (designation, adoption of the Construction Code by
reference), § 1-3 (catchlines), § 1-4 (amendment form), § 1-8 (severability),
§ 1-16 (non-substantive corrections); the definitions in § 1-2 that name an
officer or a code; the list of offenses in § 1-10 beyond the look-back
periods (each offense is a Bool input: "listed offense"); the Occupations
Code chapter 53 judgment, a Bool input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch01GeneralProvisions

open TxLaw.Rules

/-- The state sections Chapter 1 itself cites: Occupations Code § 53.021
(§ 1-10), Civil Practice and Remedies Code § 132.001 (§ 1-11), Government
Code §§ 411.122 and 411.087 (§ 1-15), and Local Government Code § 54.001,
the state cap on fines for ordinance violations that § 1-6 sits under. -/
def cites : List (Code × String) :=
  [(.OC, "53.021"), (.CP, "132.001"), (.GV, "411.122"), (.GV, "411.087"), (.LG, "54.001"),
   (.GV, "406.101")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["1-2", "1-5", "1-6", "1-7", "1-9", "1-10", "1-11", "1-12", "1-13", "1-14", "1-15"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 1-2: rules of construction -/

/-- § 1-2 "Generally": "Where any provision of the Code imposes greater
restrictions ... the provision imposing the greater restriction ... shall be
deemed to be controlling." For two upper limits, the lower controls. -/
def controllingLimit (a b : Nat) : Nat := min a b

theorem controlling_is_stricter (a b : Nat) :
    controllingLimit a b ≤ a ∧ controllingLimit a b ≤ b := by
  simp only [controllingLimit]; omega

/-- § 1-2 "Or, and. 'Or' may be read 'and' and 'and' may be read 'or' if the
sense requires it." `sense = true`: the sense requires the swap. -/
def readOr (sense : Bool) (a b : Bool) : Bool := if sense then a && b else a || b

/-- The swap matters only when exactly one of the two holds. -/
theorem or_and_differ_only_on_one (a b : Bool) :
    readOr true a b ≠ readOr false a b ↔ a ≠ b := by
  cases a <;> cases b <;> decide

/-- A day number; `0` is a Sunday. **A choice:** day zero's weekday. -/
def isSunday (d : Nat) : Bool := d % 7 == 0

/-- § 1-2 "Computation of time": "the day on which such notice is given ...
shall not be counted ..., but the day on which such proceedings are to be had
shall be counted". Notice on day `notice` is `n` days before a proceeding on
day `proc` when `proc - notice ≥ n`. -/
def timelyBefore (n notice proc : Nat) : Bool := notice + n ≤ proc

/-- § 1-2: "unless it is a Sunday or a legal holiday on which city offices are
closed, in which event the period runs until the end of the next day which is
neither a Sunday nor a legal holiday." `closed d`: day `d` is a Sunday or such
a holiday. `fuel` bounds the search. -/
def nextOpen (closed : Nat → Bool) (d : Nat) : Nat → Nat
  | 0 => d
  | k + 1 => if closed d then nextOpen closed (d + 1) k else d

/-- The extension never moves a day earlier. -/
theorem nextOpen_ge (c : Nat → Bool) (d k : Nat) : d ≤ nextOpen c d k := by
  induction k generalizing d with
  | zero => simp [nextOpen]
  | succ k ih =>
    simp only [nextOpen]
    split
    · exact Nat.le_trans (Nat.le_succ d) (ih (d + 1))
    · exact Nat.le_refl d

/-- With only Sundays closed, a deadline moves at most one day. -/
theorem sunday_moves_one_day (d k : Nat) (hk : 2 ≤ k) :
    nextOpen isSunday d k ≤ d + 1 := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 2 := ⟨k - 2, by omega⟩
  simp only [nextOpen, isSunday]
  by_cases h : d % 7 = 0
  · have h1 : (d + 1) % 7 ≠ 0 := by omega
    simp [h, h1]
  · simp [h]

/-- A deadline `n` days after an event, read with the § 1-2 extension. -/
def deadlineExtended (closed : Nat → Bool) (event n : Nat) : Nat :=
  nextOpen closed (event + n) 30

/-- The same deadline read strictly, without the extension, because § 1-2
speaks only of time "before any proceedings". -/
def deadlineStrict (event n : Nat) : Nat := event + n

/-- Notice on a Friday (day 5): the 30th day after is a Sunday (day 35). Read
strictly the deadline is that Sunday; with § 1-2's extension it is Monday. -/
theorem after_event_readings_differ :
    deadlineStrict 5 30 = 35 ∧ isSunday 35 = true ∧ deadlineExtended isSunday 5 30 = 36 := by
  decide

/-! ## § 1-5: effect of repeal -/

/-- § 1-5: "Ordinances repealed remain in force for the trial and punishment
of all past violations of them". Punishable if the ordinance was in force when
the act was done, whatever has happened since. -/
def punishableAfterRepeal (inForceAtAct _repealedSince : Bool) : Bool := inForceAtAct

/-- § 1-5: "The repeal of any prior ordinance ... shall not operate to revive
the provisions of any ordinance which may have been repealed by such prior
ordinance, unless such revival shall be expressly provided for." -/
def revived (expresslyRevived : Bool) : Bool := expresslyRevived

theorem repeal_does_not_excuse : punishableAfterRepeal true true = true := rfl
theorem repealing_the_repealer_alone_revives_nothing : revived false = false := rfl

/-! ## § 1-6: general penalty; continuing violations -/

/-- § 1-6(a): "shall be punished by a fine of not exceeding $500.00", where no
specific penalty is provided. Dollars. -/
def generalFineCap : Nat := 500

/-- § 1-6(a): "Each day any violation ... shall continue shall constitute a
separate offense." The highest total for `days` days. -/
def generalMaxTotal (days : Nat) : Nat := generalFineCap * days

/-- § 1-6(a) proviso: "no penalty shall be greater or less than the penalty
provided for the same or a similar offense under the laws of the state".
`state = some p`: the state's highest fine for the same offense. A fine `f`
meets the section when it is within $500 and, if the state sets a penalty,
neither greater nor less than it. **A choice:** penalties compared by their
highest fine. -/
def meetsGeneralPenalty (state : Option Nat) (f : Nat) : Prop :=
  f ≤ generalFineCap ∧ ∀ p, state = some p → f = p

/-- A Class B misdemeanor under state law carries a fine of up to $2,000; read
as comparing highest fines, no fine meets both the $500 cap and the proviso. -/
theorem general_penalty_proviso_conflict : ¬ ∃ f, meetsGeneralPenalty (some 2000) f := by
  rintro ⟨f, h1, h2⟩
  have := h2 2000 rfl
  simp [generalFineCap] at h1; omega

/-- § 1-6(a) proviso, second reading: the city fine must lie within the state's
range for the same offense, here `0` to the state's highest fine `p`. -/
def meetsGeneralPenaltyRange (state : Option Nat) (f : Nat) : Prop :=
  f ≤ generalFineCap ∧ ∀ p, state = some p → f ≤ p

/-- On the range reading a $500 fine meets the section beside a $2,000 state fine. -/
theorem proviso_range_reading_no_conflict : meetsGeneralPenaltyRange (some 2000) 500 :=
  ⟨Nat.le_refl _, fun _ hp => by cases hp; decide⟩

/-- With no state counterpart, every fine up to $500 meets the section. -/
theorem general_penalty_without_state (f : Nat) (h : f ≤ 500) : meetsGeneralPenalty none f :=
  ⟨h, fun _ hp => by cases hp⟩

/-- Ten days of a continuing violation: up to $5,000. -/
example : generalMaxTotal 10 = 5000 := rfl

/-- § 1-6(b): where "the offense is punishable by a fine exceeding $500.00, yet
no culpable mental state is prescribed", the person must have "acted with
knowledge". -/
def knowingRequired (maxFine : Nat) (statesMentalState : Bool) : Bool :=
  decide (500 < maxFine) && !statesMentalState

theorem knowing_rule_never_reaches_general_penalty (f : Nat) (h : f ≤ generalFineCap) :
    knowingRequired f false = false := by
  simp [knowingRequired, generalFineCap] at *; omega

/-- A specific penalty of $2,000 with no mental state stated (Chapter 30's
noise fine, for instance) requires knowledge. -/
example : knowingRequired 2000 false = true := rfl

/-- § 1-6(c): license action and penalty are independent; neither bars the other. -/
def bothAvailable (_licenseActionTaken _penaltyImposed : Bool) : Bool × Bool := (true, true)

/-! ## § 1-7: aiding or abetting -/

/-- § 1-7: "The prohibition of any act ... shall include the causing,
securing, aiding, or abetting of another person to do such act." -/
def violates (didAct causedSecuredAidedOrAbetted : Bool) : Bool :=
  didAct || causedSecuredAidedOrAbetted

theorem aider_violates : violates false true = true := rfl

/-! ## § 1-9: criminal-history procedure -/

/-- § 1-9(a)(2): "within 30 days of the date of the notice"; otherwise "the
application shall be rejected". Read with the § 1-2 count (notice day not
counted). -/
def evidenceTimely (noticeDay evidenceDay : Nat) : Bool := evidenceDay ≤ noticeDay + 30

/-- § 1-9(a)(2): taxicab applicants "at least ten days prior to the date on
which the hearing is to be held". -/
def taxicabTimely (evidenceDay hearingDay : Nat) : Bool := timelyBefore 10 evidenceDay hearingDay

/-- § 1-9(a)(2): the hearing notice follows the evidence: "If the applicant
provides the city with evidence ... the applicant shall be given notice that a
hearing will be held". So the hearing day is set after `evidenceDay`. An
applicant who files on the 30th day complies or not as the city schedules. -/
theorem taxicab_ten_days_set_by_city (e : Nat) :
    taxicabTimely e (e + 10) = true ∧ taxicabTimely e (e + 9) = false := by
  simp [taxicabTimely, timelyBefore]

/-- § 1-9(g), as printed with part of its text displaced into the history
note: review in district court is sought "within 30 days after the date the
decision was rendered", and "There shall be no appeal to city council". -/
def reviewTimely (decisionDay filingDay : Nat) : Bool := filingDay ≤ decisionDay + 30

/-- § 1-9(d): an applicant who "fails to appear at the hearing" is denied;
on a revocation the city must still make "a prima facie case". -/
inductive HearingKind where
  | application | revocation
  deriving DecidableEq, Repr

def deniedForNonAppearance (k : HearingKind) (appeared : Bool) : Bool :=
  k == .application && !appeared

theorem revocation_needs_proof_even_if_absent :
    deniedForNonAppearance .revocation false = false := rfl

/-! ## § 1-10: look-back periods -/

/-- The criminal history of one listed offense, in whole calendar months
before the application. -/
structure History where
  /-- months since conviction -/
  convictedAgo : Option Nat := none
  /-- months since release from confinement for it -/
  releasedAgo : Option Nat := none
  /-- the conviction is of a felony (for § 1-10(a)(3)'s two- and five-year periods) -/
  felony : Bool := false
  /-- on deferred adjudication; `some m`: supervision completed `m` months ago;
  `none` inside: still under supervision -/
  deferred : Option (Option Nat) := none
  /-- sexual or violent felony (§ 1-10(a), wrecker driver licenses) -/
  sexualOrViolentFelony : Bool := false
  /-- set aside as invalid, or chapter 53 relief found -/
  relieved : Bool := false
  deriving DecidableEq, Repr

/-- Within a period of `y` years "immediately preceding the date of the
filing", counted in months. **A choice:** a conviction exactly `12*y` months
old is outside. -/
def within (y : Nat) (ago : Option Nat) : Bool :=
  match ago with
  | some m => m < 12 * y
  | none => false

/-- § 1-10(a): denied if convicted "within the seven-year period", or jailed
within it for the conviction, or on deferred adjudication not completed "or
completed ... less than five years before". `wrecker`: item (2), where "the
seven-year limitation shall not apply to any felony conviction for any sexual
offense or offense involving violence". -/
def groundA (wrecker : Bool) (h : History) : Bool :=
  !h.relieved &&
  (within 7 h.convictedAgo || within 7 h.releasedAgo ||
   (wrecker && h.sexualOrViolentFelony && h.convictedAgo.isSome) ||
   match h.deferred with
   | some none => true
   | some (some m) => m < 60
   | none => false)

/-- § 1-10(a)(3), game rooms, read on its own words: a listed offense "and
[1] Less than two years have elapsed since the date of conviction or the date
of release ... whichever is the later date if ... a misdemeanor ...; or [2]
Less than five years ... if ... a felony". The later date is the smaller
number of months ago. -/
def gameRoomItem (h : History) : Bool :=
  let ago := match h.convictedAgo, h.releasedAgo with
    | some c, some r => some (min c r)
    | some c, none => some c
    | none, r => r
  !h.relieved && within (if h.felony then 5 else 2) ago

/-- § 1-10(a)(3), read through the lead-in's seven years. -/
def gameRoomLeadIn (h : History) : Bool := groundA false h

theorem game_room_two_readings :
    let h : History := { convictedAgo := some 36, releasedAgo := some 36 }
    gameRoomLeadIn h = true ∧ gameRoomItem h = false := by decide

/-- § 1-10(b): "within the five-year period". No deferred-adjudication clause. -/
def groundB (h : History) : Bool :=
  !h.relieved && (within 5 h.convictedAgo || within 5 h.releasedAgo)

/-- § 1-10(c)(ii): "is subject to deferred adjudication", read as *currently
under* supervision. -/
def groundCCurrent (h : History) : Bool :=
  !h.relieved && (within 10 h.convictedAgo || within 10 h.releasedAgo || h.deferred == some none)

/-- § 1-10(c)(ii), read as *ever placed on* deferred adjudication. -/
def groundCEver (h : History) : Bool :=
  !h.relieved && (within 10 h.convictedAgo || within 10 h.releasedAgo || h.deferred.isSome)

/-- Deferred adjudication completed 40 years ago: no ground under (a) or the
"current" reading of (c), a permanent ground under the "ever" reading. -/
theorem deferred_adjudication_c_has_no_end :
    let h : History := { deferred := some (some 480) }
    groundA false h = false ∧ groundCCurrent h = false ∧ groundCEver h = true := by decide

/-- § 1-10(a)(2): a wrecker driver's felony sexual or violent conviction is a
ground however old; any other wrecker driver's conviction lapses at seven years. -/
example : groundA true { convictedAgo := some 240, sexualOrViolentFelony := true } = true := by
  decide
example : groundA false { convictedAgo := some 240, sexualOrViolentFelony := true } = false := by
  decide
/-- Relief under chapter 53 removes every ground. -/
theorem relief_removes_ground_a (w : Bool) (h : History) (hr : h.relieved = true) :
    groundA w h = false := by simp [groundA, hr]

/-- Each ground is longer than the last: (b)'s five years inside (a)'s seven
inside (c)'s ten. -/
theorem periods_nest (ago : Option Nat) :
    (within 5 ago → within 7 ago) ∧ (within 7 ago → within 10 ago) := by
  cases ago <;> simp [within] <;> omega

/-- § 1-10(a)(2)j: "Four or more moving violations ..., each of which arises
from a separate incident, occurring within any 12-month period during the
three years immediately preceding the application". `vs`: months ago of each. -/
def wreckerMoving (vs : List Nat) : Bool :=
  (List.range 25).any fun w => decide (4 ≤ (vs.filter fun v => w ≤ v && v < w + 12 && v < 36).length)

/-- § 1-10(c)(1)i (chapter 46 and SGT licenses): "Three or more moving
violations ... within the two years immediately preceding the application". -/
def chauffeurMoving (vs : List Nat) : Bool := decide (3 ≤ (vs.filter fun v => v < 24).length)

/-- Three violations in one month: a ground for a taxicab or chapter 46
license, not for a wrecker driver. Four spread over 35 months, two in the last two years: neither. -/
example : chauffeurMoving [1, 1, 1] = true ∧ wreckerMoving [1, 1, 1] = false := by decide
example : chauffeurMoving [0, 10, 30, 35] = false ∧ wreckerMoving [0, 10, 30, 35] = false := by
  decide
example : wreckerMoving [24, 26, 30, 35] = true := by decide
/-- A violation 36 months old is outside the wrecker window. -/
example : wreckerMoving [26, 30, 35, 36] = false := by decide

/-! ## § 1-11: declaration -/

inductive Application where
  | original | renewal
  deriving DecidableEq, Repr

/-- § 1-11(a), (c): a license, permit or certificate "shall not be issued
unless the applicant submits ... the following declaration"; "applicable to
original applications and renewal applications". -/
def mayIssue (_kind : Application) (declarationSubmitted : Bool) : Bool := declarationSubmitted

theorem no_declaration_no_renewal : mayIssue .renewal false = false := rfl

/-! ## § 1-12: late renewals -/

/-- § 1-12(b): a director "shall accept and process a late filed application
... if ... filed or tendered for filing within the 30 day period following the
last day otherwise authorized" and the failure "was based upon an error or
misunderstanding and was not the result of a conscious indifference".
`barred`: § 1-12(e), a superseding state or federal law forbids the late
filing; it does not touch a timely one. -/
def mustAcceptRenewal (lastDay filedDay : Nat) (errorNotIndifference barred : Bool) : Bool :=
  decide (filedDay ≤ lastDay) ||
    (!barred && decide (filedDay ≤ lastDay + 30) && errorNotIndifference)

/-- § 1-12(c): "A permit renewal issued under this section shall not be
retroactive". Business is lawful on `day` only while the old permit ran or
once the renewal issued. -/
def lawfulToOperate (lastDay renewedDay day : Nat) : Bool := day ≤ lastDay || renewedDay ≤ day

/-- § 1-12(f): for proximity rules, "a lapsed permit shall be considered to
still exist during the grace period ... and until the resolution of any late
renewal application". -/
def deemedExisting (lastDay day : Nat) (pendingLateApplication : Bool) : Bool :=
  decide (day ≤ lastDay + 30) || pendingLateApplication

theorem grace_day_thirty : mustAcceptRenewal 100 130 true false = true := rfl
theorem grace_day_thirty_one : mustAcceptRenewal 100 131 true false = false := rfl
theorem indifference_gets_no_grace : mustAcceptRenewal 100 101 false false = false := rfl

/-- In the grace period the permit "exists" for a rival's proximity check, yet
its holder may not operate on it. -/
theorem exists_but_may_not_operate :
    deemedExisting 100 110 false = true ∧ lawfulToOperate 100 120 110 = false := by decide

/-! ## § 1-13: annual CPI increase -/

/-- § 1-13(b), (d): the kinds of fee. -/
inductive FeeKind where
  | contract | franchise | license | parking | parkingMeter | permit | service | user
  | otherAutomatic
  deriving DecidableEq, Repr

/-- § 1-13(d): the section "shall not apply to" fees under other automatic
increases, "Contract fees", "Franchise fees" and "User fees". -/
def cpiApplies : FeeKind → Bool
  | .contract | .franchise | .user | .otherAutomatic => false
  | _ => true

/-- § 1-13(b): "User fee means a fee paid to the city for the use of a
city-owned or controlled facility, structure, recreational or other area";
"Parking fee means a fee paid to the city to park a vehicle in a city-owned
parking lot, garage or other structure". The facts of a fee. -/
structure FeeFacts where
  forUseOfCityFacility : Bool
  forParkingInCityLot : Bool

def meetsUserFee (f : FeeFacts) : Bool := f.forUseOfCityFacility
def meetsParkingFee (f : FeeFacts) : Bool := f.forParkingInCityLot

/-- A city lot is a city-owned facility, so parking in it is using one. -/
def consistent (f : FeeFacts) : Bool := !f.forParkingInCityLot || f.forUseOfCityFacility

/-- Every parking fee is also a user fee, which § 1-13(d)(4) excludes. -/
theorem parking_fee_is_user_fee (f : FeeFacts) (hc : consistent f = true)
    (hp : meetsParkingFee f = true) : meetsUserFee f = true ∧ cpiApplies .user = false := by
  simp [consistent, meetsParkingFee, meetsUserFee, cpiApplies] at *; simp_all

/-- § 1-13(a): increased "by a percentage equal to the percentage increase" in
the CPI; "If there is a decrease ... or ... no increase ..., the fees then
existing shall remain unchanged." Cents; `bp` the CPI change in basis points
(signed). **A choice:** rounding down, which § 1-13(g) leaves to the finance
director. -/
def adjust (fee : Nat) (bp : Int) : Nat :=
  if 0 < bp then fee + fee * bp.toNat / 10000 else fee

theorem adjust_never_lowers (fee : Nat) (bp : Int) : fee ≤ adjust fee bp := by
  unfold adjust; split <;> omega

/-- § 1-13(c): "each end of the range of such fee shall be subject to this
provision"; adjusting both ends keeps the range in order. -/
theorem adjust_keeps_range (lo hi : Nat) (bp : Int) (h : lo ≤ hi) :
    adjust lo bp ≤ adjust hi bp := by
  unfold adjust
  split
  · have : lo * bp.toNat / 10000 ≤ hi * bp.toNat / 10000 :=
      Nat.div_le_div_right (Nat.mul_le_mul_right _ h)
    omega
  · exact h

/-- Applied year after year, fees only ratchet upward. -/
def adjustYears (fee : Nat) : List Int → Nat
  | [] => fee
  | b :: bs => adjustYears (adjust fee b) bs

theorem fees_ratchet (fee : Nat) (bs : List Int) : fee ≤ adjustYears fee bs := by
  induction bs generalizing fee with
  | nil => exact Nat.le_refl _
  | cons b bs ih => exact Nat.le_trans (adjust_never_lowers fee b) (ih _)

/-- A fall in the CPI after a rise does not undo the rise. -/
example : adjustYears 10000 [300, -300] = 10300 := by decide

/-! ## § 1-14: administrative fee -/

/-- § 1-14: collected "for any license, permit or service for which the fee is
greater than $50.00", unless another administrative-fee provision applies.
Cents. -/
def adminFeeDue (feeCents : Nat) (otherProvision : Bool) : Bool :=
  decide (5000 < feeCents) && !otherProvision

theorem fifty_dollars_exactly_no_admin_fee : adminFeeDue 5000 false = false := rfl

/-- A $50.00 fee, raised 2% under § 1-13, becomes $51.00 and now draws the
administrative fee, though the threshold did not move. -/
theorem cpi_pushes_fee_over_admin_threshold :
    adminFeeDue 5000 false = false ∧ adjust 5000 200 = 5100 ∧ adminFeeDue (adjust 5000 200) false = true := by
  decide

/-! ## § 1-15: national background checks -/

/-- § 1-15(a)(1)–(13): the authorizations that require fingerprints. -/
inductive Checked where
  | ch8ArtII | wreckerDriver | gameRoom | privateStorageLot | sobEntertainerManager
  | valetParking | vehicleImmobilization | ch46OrSgt | preciousMetals | boardingHome
  | danceHall | metalRecycler | byob
  deriving DecidableEq, Repr

/-- A paragraph of § 1-10: subsection and item. -/
inductive Sub where
  | a | b | c
  deriving DecidableEq, Repr

/-- § 1-15(e): the results are "used to determine compliance with section
1-10". The § 1-10 paragraphs that give the grounds for each: metal recyclers
have two, (b)(9) for misdemeanors "greater than a Class C" and (c)(2) for
felonies. (Several of these businesses also appear in the (b)(8) table of
occupational permits; that table is not listed here.) -/
def groundsIn : Checked → List (Sub × Nat)
  | .ch8ArtII => [(.a, 1)] | .wreckerDriver => [(.a, 2)] | .gameRoom => [(.a, 3)]
  | .preciousMetals => [(.a, 5)] | .privateStorageLot => [(.b, 1)]
  | .sobEntertainerManager => [(.b, 2)] | .valetParking => [(.b, 4)]
  | .vehicleImmobilization => [(.b, 5)] | .boardingHome => [(.b, 6)]
  | .danceHall => [(.b, 7)] | .byob => [(.b, 10)] | .ch46OrSgt => [(.c, 1)]
  | .metalRecycler => [(.b, 9), (.c, 2)]

/-- § 1-15(c): fingerprints are required for these. -/
def fingerprintsRequired (_c : Checked) : Bool := true

/-- Each of the thirteen authorizations checked under § 1-15 has its own
paragraphs of grounds in § 1-10; no two share them. -/
theorem checks_match_grounds_one_to_one (c d : Checked) (h : groundsIn c = groundsIn d) :
    c = d := by
  cases c <;> cases d <;> simp_all [groundsIn]

/-- A metal recycler's license is checked against two look-back periods:
five years for (b)(9), ten for (c)(2). -/
example : groundsIn .metalRecycler = [(.b, 9), (.c, 2)] := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def provisoDirection : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 1-6(a): when the state penalty for the same offense exceeds \
    $500, is the proviso that no penalty be 'greater or less' than the state's a comparison \
    of highest fines (which no fine within the $500 cap can meet) or a requirement that the \
    city fine fall within the state's range?"
  assumed := "Both stated (`meetsGeneralPenalty`, `meetsGeneralPenaltyRange`); they part \
    where the state fine is higher (`general_penalty_proviso_conflict`, \
    `proviso_range_reading_no_conflict`)."

def computationAfterEvent : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-2: does the computation-of-time rule, written for time \
    'before any proceedings', extend deadlines running after an event (§§ 1-9, 1-12) past \
    a Sunday or holiday?"
  assumed := "Both readings modelled (`deadlineStrict`, `deadlineExtended`)."

def gameRoomPeriod : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-10(a)(3): for a game-room license, is a misdemeanor \
    conviction two to seven years old a ground for denial under the lead-in's seven years?"
  assumed := "Both readings modelled (`gameRoomLeadIn`, `gameRoomItem`)."

def deferredInC : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-10(c)(ii): is an applicant who completed deferred \
    adjudication long ago still one who 'is subject to deferred adjudication'?"
  assumed := "Both readings modelled (`groundCCurrent`, `groundCEver`)."

theorem provisoDirection_settled : Settled provisoDirection := sorry
theorem computationAfterEvent_settled : Settled computationAfterEvent := sorry
theorem gameRoomPeriod_settled : Settled gameRoomPeriod := sorry
theorem deferredInC_settled : Settled deferredInC := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch01GeneralProvisions
