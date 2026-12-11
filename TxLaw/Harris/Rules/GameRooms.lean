import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28C: Game Room Regulations

What the county's game room regulations (Order of 12-17-2013, as amended
through 8-25-2015) say about: what a Game Room is (§ 1.4), the permit fees and
term (§§ 2.1, 2.6, 2.7), the grounds for denial (§ 2.2(b)), the appeal clock
(§§ 2.3–2.5), hours (§ 3.5), windows (§ 3.4), distancing (§ 3.9), machine tax
permits (§ 3.11), the food and beverage exemption (§ 3.13) and the civil
penalty that nearly every subsection carries. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts the regulations ask about.
2. **The text, clause by clause** – each test named after its subsection.
3. **Statements and proofs** – what follows, including where the text is open
   or disagrees with itself.

Money is in cents, distances in feet, window measurements in inches, times of
day in minutes after midnight, and dates in days (or `yyyymmdd` numbers where
the text names a calendar date).

Findings stated as theorems rather than settled silently:
* § 1.4(a) does not say whether the "six or more" machines may be a mix of the
  two kinds (`six_machine_readings_differ`); § 3.1(b)'s "six or more machines
  described in Subsection 1.4(a)(1)-(2)" suggests a combined count, which
  `isGameRoom` uses.
* The two- and five-year look-back in § 2.2(b)(1) is undone by § 3.8(b), which
  bars anyone ever convicted of the same offenses, and § 2.2(b)(9), which makes
  any violation of Section 3 a ground for denial (`lookback_is_ineffective`).
* The § 3.13 charitable bingo exemption frees a game room from the sign,
  window and hours rules but not from distancing, which § 3.9(f) gives only to
  the food and beverage exemption (`bingo_exempts_hours_not_distance`).
* § 2.1(c) caps the fee at $1,000 "annual permit fee limit"; §§ 2.1(d)(6) and
  2.6(b) charge exactly $1,000, leaving no room under the cap (`fees_at_cap`).
* § 2.3(i) cites "Section 2001.174 of the Texas Local Government Code"; the
  corpus has § 2001.174 only in the Government Code (checked by `#guard` below).

Not modelled: §§ 1.1–1.3 (authority, administration, area), inspections and
entry (§ 3.1), fire safety (§ 3.3), permit display (§ 3.6), recordkeeping
(§ 3.7) beyond its retention periods, memberships (§ 3.10), illegal machines
(§ 3.12) except as a denial ground, and municipal interlocal procedures.
This is a reading aid, not legal advice.

Data note: in the source file the provision `1.4_Definitions` (index 140) is
printed after all of Subchapter 28D (junkyards), not after § 1.3 (index 75)
where it belongs; the anchor names still identify it.
-/

namespace TxLaw.Harris.Rules.GameRooms

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What § 1.4(a) counts in "a building or place". -/
structure Premises where
  /-- "a for-profit business" -/
  forProfit : Bool := true
  /-- Amusement Redemption Machines, § 1.4(a)(1). -/
  redemptionMachines : Nat := 0
  /-- Contrivances that award a prize "determined solely or partially by
  chance", § 1.4(a)(2). -/
  chanceContrivances : Nat := 0
  deriving DecidableEq, Repr

/-- One machine's prize, for the Amusement Redemption Machine definition. -/
structure Machine where
  /-- "designed, made, and adopted for bona fide amusement purposes" -/
  bonaFideAmusement : Bool := true
  /-- Rewards "exclusively with non-cash merchandise, prizes, toys, or
  novelties, or a representation of value redeemable for those items". -/
  nonCashOnly : Bool := true
  /-- "the amount charged to play the game or device once", in cents. -/
  playCharge : Nat
  /-- Wholesale value of the prize "available from a single play", in cents. -/
  prizeWholesale : Nat
  deriving DecidableEq, Repr

/-- The § 3.13 exemptions written on a permit (§ 3.13, § 2.7). The text's
letters for them are unclear: counting paragraphs, charitable bingo is
§ 3.13(c) and food and beverage § 3.13(d), but § 3.9(f)(1) and § 3.13's own
renewal clause ("Subsection 3.13(c)(3)(a)-(g)", the food and beverage
documents) call food and beverage § 3.13(c). They are named by kind here. -/
structure Exemptions where
  /-- Charitable bingo: a Texas Lottery Commission Charitable Bingo License. -/
  charitableBingo : Bool := false
  /-- Food and beverage sales. -/
  foodAndBeverage : Bool := false
  deriving DecidableEq, Repr

/-- What § 3.9 measures, "in a straight line from the nearest portion of the
building or appurtenances" (§ 3.9(c)), in feet. -/
structure Site where
  /-- Distance to the nearest existing or planned school, regular place of
  religious worship, or residential neighborhood; `none` if there is none. -/
  nearestSensitive : Option Nat := none
  /-- Distance to each other Game Room. -/
  otherGameRooms : List Nat := []
  deriving DecidableEq, Repr

/-- The facts behind the § 3.9(d) grandfather exemption. Dates as `yyyymmdd`. -/
structure History where
  /-- Since when the Applicant has "continuously owned and operated the Game
  Room at the same location and under the same name". -/
  operatingSince : Nat
  /-- When the application claiming the exemption was submitted. -/
  claimFiled : Nat
  /-- Changed its name, its Owner, or added another Owner after June 1, 2014. -/
  nameOrOwnerChanged : Bool := false
  /-- Its permit "was suspended or revoked, or ... denied renewal, or ...
  allowed to lapse". -/
  permitInterrupted : Bool := false
  deriving DecidableEq, Repr

/-- What the § 3.13 food and beverage exemption asks about. -/
structure FoodService where
  /-- "the Applicant's primary business on the premises is Food or Beverage
  Service" -/
  primaryBusiness : Bool
  /-- Different entrées available per meal period ("Multiple Entrées" means
  "no fewer than eight"). -/
  entreesPerMealPeriod : Nat
  /-- Food Service Facilities maintained on the premises. -/
  facilities : Bool
  /-- Food service hours are the Game Room's hours. -/
  sameHours : Bool
  /-- Net income from the sale of food or beverages, in cents, leaving out
  complimentary food and beverages, which § 3.13's recordkeeping clause says
  "shall not be calculated". -/
  foodBeverageIncome : Nat
  /-- "the Game Room's total net income", in cents. -/
  totalNetIncome : Nat
  deriving DecidableEq, Repr

/-- An offense listed in § 2.2(b)(1)(A)–(D) (gambling, forgery, credit card
abuse, commercial bribery, Penal Code ch. 34, or attempt, conspiracy or
solicitation), by an Applicant, Owner or Operator. Dates in days; `0` where
there is no conviction or confinement. -/
structure Prior where
  felony : Bool
  violationDay : Nat
  convictionDay : Nat := 0
  releaseDay : Nat := 0
  deriving DecidableEq, Repr

/-- What § 2.2(b) asks about an application. -/
structure Application where
  applicantAge : Nat
  /-- Day the application was filed. -/
  filedDay : Nat
  /-- § 2.2(b)(1) offenses of the Applicant, Owners and Operators. -/
  priors : List Prior := []
  /-- § 2.2(b)(2): a misleading, false or withheld statement. -/
  misleading : Bool := false
  /-- § 2.2(b)(4): days since an Applicant's, Owner's or Operator's Game Room
  permit was revoked, if one was. -/
  daysSinceRevocation : Option Nat := none
  /-- § 2.2(b)(5): delinquent in county taxes, fees, fines or penalties. -/
  delinquent : Bool := false
  /-- § 2.2(b)(6) -/
  feePaid : Bool := true
  /-- § 2.2(b)(7) and § 2.1(c): days taken from the initial inspection to the
  end of the inspection process. -/
  inspectionDays : Nat := 0
  /-- § 2.2(b)(8): a (b)(1) or § 3.12(a) offense at the Game Room or another at
  the same location within one year before the application. -/
  offenseAtLocation : Bool := false
  /-- § 2.2(b)(9): any other violation of Sections 2 or 3. -/
  otherViolation : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 1.4: definitions -/

/-- § 1.4, "Amusement Redemption Machine": the prize's wholesale value is "not
more than 10 times the amount charged to play the game or device once, or $5,
whichever amount is less". -/
def prizeCap (playCharge : Nat) : Nat := min (10 * playCharge) 5_00

/-- § 1.4, "Amusement Redemption Machine". -/
def isRedemptionMachine (m : Machine) : Bool :=
  m.bonaFideAmusement && m.nonCashOnly && m.prizeWholesale ≤ prizeCap m.playCharge

/-- § 1.4(a): a for-profit business in a building or place that "contains six
or more" machines of kinds (1) or (2). Reading chosen: the two kinds are
counted together, as § 3.1(b) ("six or more machines described in Subsection
1.4(a)(1)-(2)") suggests. -/
def isGameRoom (p : Premises) : Bool :=
  p.forProfit && 6 ≤ p.redemptionMachines + p.chanceContrivances

/-- § 1.4(a) read the other way: six or more of (1), or six or more of (2). -/
def isGameRoomSeparately (p : Premises) : Bool :=
  p.forProfit && (6 ≤ p.redemptionMachines || 6 ≤ p.chanceContrivances)

/-- § 1.4, "Current Annual Fire Inspection Report": issued "within 90 days
immediately preceding the date of any application". `age` is its age in days
on the application date. -/
def fireReportCurrent (age : Nat) : Bool := age ≤ 90

/-! ### §§ 2.1, 2.6, 2.7: fees and term -/

/-- § 2.1(c): "the annual permit fee limit of $1,000 as established by the
Commissioners Court". -/
def annualFeeLimit : Nat := 1_000_00

/-- § 2.1(d)(6): "a non-refundable application fee of $1,000". -/
def applicationFee : Nat := 1_000_00

/-- § 2.6(b): "a non-refundable permit fee of $1,000", paid on renewal. -/
def renewalFee : Nat := 1_000_00

/-- Fees over `years` years of permits: the application fee for the first,
a renewal fee for each later one. -/
def feesOver (years : Nat) : Nat :=
  if years = 0 then 0 else applicationFee + (years - 1) * renewalFee

/-- § 2.7: the permit lasts "one year from the date the permit is issued".
Choice: a year is 365 days; leap years are not modelled. -/
def expiresOn (issuedDay : Nat) : Nat := issuedDay + 365

/-- § 2.6(a): renewal may be filed "starting 60 days before expiration of the
current permit". Filed in the window, the old permit stays in effect until
the Administrator decides. -/
def inRenewalWindow (expiry day : Nat) : Bool := expiry ≤ day + 60 && day < expiry

/-- § 2.1(c) (paragraph on the inspection process): "The Applicant has 60 days
from the initial inspection to complete the inspection process." -/
def inspectionTimely (days : Nat) : Bool := days ≤ 60

/-! ### § 2.2(b): grounds for denial -/

/-- The latest of "the date of violation, or conviction, or the date of
release from confinement imposed by the conviction". -/
def Prior.lastDate (p : Prior) : Nat := max p.violationDay (max p.convictionDay p.releaseDay)

/-- § 2.2(b)(1)(E)–(F): two years for a misdemeanor, five for a felony.
Choice: a year is 365 days. -/
def Prior.lookback (p : Prior) : Nat := if p.felony then 5 * 365 else 2 * 365

/-- § 2.2(b)(1): the offense bars a permit if less than the look-back has
elapsed since its last date when the application is filed. -/
def Prior.bars (p : Prior) (day : Nat) : Bool := day < p.lastDate + p.lookback

/-- § 3.8(b): "It shall be unlawful for any Owner, Operator, employee, agent
... to have been previously convicted of, entered a plea of nolo contendere or
guilty, or received deferred adjudication for any offense set forth in
Subsection 2.2(b)(1)." No time limit. Choice: every `Prior` counts here (a
violation without conviction, plea or deferred adjudication would not, but
`Prior` does not distinguish them). -/
def s3_8_violated (priors : List Prior) : Bool := !priors.isEmpty

def b1 (a : Application) : Bool := a.priors.any (·.bars a.filedDay)
def b2 (a : Application) : Bool := a.misleading
/-- § 2.2(b)(3): "an Applicant is under 18 years of age" -/
def b3 (a : Application) : Bool := a.applicantAge < 18
/-- § 2.2(b)(4): "revoked within the 180 day period immediately preceding the
date the application was filed". Choice: day 180 is still within it. -/
def b4 (a : Application) : Bool :=
  match a.daysSinceRevocation with
  | some d => d ≤ 180
  | none => false
def b5 (a : Application) : Bool := a.delinquent
def b6 (a : Application) : Bool := !a.feePaid
/-- § 2.2(b)(7): fails to complete inspection "within the 60 day period". -/
def b7 (a : Application) : Bool := !inspectionTimely a.inspectionDays
def b8 (a : Application) : Bool := a.offenseAtLocation
/-- § 2.2(b)(9): "any violation of Sections 2 or 3", which includes § 3.8. -/
def b9 (a : Application) : Bool := s3_8_violated a.priors || a.otherViolation

/-- § 2.2(b): "A Game Room permit shall be denied upon a finding ... of any of
the following facts". -/
def denied (a : Application) : Bool :=
  b1 a || b2 a || b3 a || b4 a || b5 a || b6 a || b7 a || b8 a || b9 a

/-- § 2.2(b) without (b)(9), to show what the look-back alone would do. -/
def deniedWithoutB9 (a : Application) : Bool :=
  b1 a || b2 a || b3 a || b4 a || b5 a || b6 a || b7 a || b8 a

/-! ### §§ 2.2–2.5: notices, hearings, appeals (days) -/

/-- § 2.2(c), (e): notice of denial or revocation within 21 days of documenting it. -/
def noticeDays : Nat := 21
/-- § 2.2(e): "The revocation shall become final on the seventh day after Notice." -/
def revocationFinalDays : Nat := 7
/-- § 2.3(b): a hearing request "within 14 days upon Notice". -/
def requestDays : Nat := 14
/-- § 2.3(c): the hearing "within 21 days of the receipt of request". -/
def hearingDays : Nat := 21
/-- § 2.3(f): the written order "within 21 days of the hearing". -/
def orderDays : Nat := 21
/-- § 2.3(g): a suspension in lieu of revocation, "not to exceed 180 days". -/
def maxSuspensionDays : Nat := 180
/-- § 2.3(i): petition to district court "within 30 days after the date of the decision". -/
def districtCourtDays : Nat := 30
/-- § 2.5(a): reapply "after the expiration of 180 days from the date of the final ruling". -/
def mayReapply (daysSinceFinalRuling : Nat) : Bool := 180 < daysSinceFinalRuling

/-! ### Section 3: operating rules -/

/-- § 3.5(b): "A Game Room shall operate only between the hours of 8 a.m. and
10 p.m." Choice: 8:00 a.m. is inside, 10:00 p.m. is not. -/
def opens : Nat := 8 * 60
def closes : Nat := 22 * 60

/-- § 3.5(b) with the § 3.5(d) exemption: "A Game Room that has been issued
an exemption pursuant to Subsection 3.13" (either one) is exempt. -/
def mayOperateAt (e : Exemptions) (minute : Nat) : Bool :=
  e.charitableBingo || e.foodAndBeverage || (opens ≤ minute && minute < closes)

/-- § 3.4(c): the required windows or transparent walls, measured in inches:
on at least two sides; lowest point "not more than four feet" above ground;
highest point "at least eight feet" above it; "at least four feet wide". -/
def windowsComply (sides lowestIn highestIn widthIn : Nat) : Bool :=
  2 ≤ sides && lowestIn ≤ 48 && 96 ≤ highestIn && 48 ≤ widthIn

/-- § 3.2(b): "GAME ROOM" in "four inch or larger block lettering", legible
"from a distance of 25 feet". -/
def signComplies (letterInches legibleFromFeet : Nat) : Bool :=
  4 ≤ letterInches && 25 ≤ legibleFromFeet

/-- § 3.9(b)(1): "within 1,500 feet" of a school, place of worship or
residential neighborhood. Choice: exactly 1,500 feet is within. -/
def s3_9_b1 (s : Site) : Bool :=
  match s.nearestSensitive with
  | some d => d ≤ 1500
  | none => false

/-- § 3.9(b)(2): "within a distance of 2,000 feet from where two or more other
Game Rooms are located". One other Game Room nearby is not enough. -/
def s3_9_b2 (s : Site) : Bool := 2 ≤ (s.otherGameRooms.filter (· ≤ 2000)).length

/-- § 3.9(d): continuously owned and operated at the same location and under
the same name since before June 1, 2014, nothing interrupted since, and the
claim submitted "on or before April 30, 2015". -/
def grandfathered (h : History) : Bool :=
  h.operatingSince < 20140601 && !h.nameOrOwnerChanged && !h.permitInterrupted
    && h.claimFiled ≤ 20150430

/-- § 3.13: the food and beverage sales exemption's five conditions. "At
least 51 percent" of net income is compared in cents without rounding. -/
def foodBeverageQualifies (f : FoodService) : Bool :=
  f.primaryBusiness && 8 ≤ f.entreesPerMealPeriod && f.facilities && f.sameHours
    && 51 * f.totalNetIncome ≤ 100 * f.foodBeverageIncome

/-- § 3.9(f): exempt are Game Rooms meeting "Subsection 3.13(c)" and "3.9(d)".
Reading: "3.13(c)" is the food and beverage exemption, as § 3.13's own
renewal clause uses the same letter for it (see `Exemptions`). If it meant
charitable bingo instead, the finding `bingo_exempts_hours_not_distance` would
flip to food and beverage; either way only one of the two § 3.13 exemptions
reaches distancing, while §§ 3.2, 3.4 and 3.5 exempt both. -/
def distanceExempt (e : Exemptions) (grandfather : Bool) : Bool :=
  e.foodAndBeverage || grandfather

/-- § 3.9(b) with its exemptions: is the location in violation? -/
def distancingViolation (e : Exemptions) (grandfather : Bool) (s : Site) : Bool :=
  !distanceExempt e grandfather && (s3_9_b1 s || s3_9_b2 s)

/-- § 3.11(b): "The annual fee to be paid to the Harris County Tax
Assessor-Collector will be 25 percent of the State's annual fee per machine."
Choice: rounded down to the cent. -/
def countyMachineFee (stateFee : Nat) : Nat := stateFee / 4

/-- § 3.11(d): a locked machine is unlocked by buying a tax permit "at a cost
of $100, regardless of which quarter of the year" and paying "an 'unlock fee'
of $5 per machine". -/
def unlockCost (machines : Nat) : Nat := machines * (100_00 + 5_00)

/-! ### Penalties -/

/-- "a civil penalty not to exceed $10,000 per violation" (§§ 2.1(a), 2.8(a),
3.1–3.12). -/
def civilPenaltyCap : Nat := 10_000_00

/-- The criminal grade: §§ 1.2(b), 2.1(f), 2.8(b), 3.1–3.11 make it a Class A
misdemeanor. -/
def offenseGrade : Grade := .classA

/-- § 3.5(c): "Each hour of a day that a Game Room is operating during
prohibited hours ... is a separate violation." -/
def maxHoursPenalty (hoursOpenOutsideWindow : Nat) : Nat :=
  hoursOpenOutsideWindow * civilPenaltyCap

/-- § 3.2(c): each unmarked outside door, each day, is a separate violation. -/
def maxSignPenalty (unmarkedDoors days : Nat) : Nat := unmarkedDoors * days * civilPenaltyCap

/-! ## 3. Statements and proofs -/

/-- Five machines of any mix are never a Game Room. -/
theorem five_machines_never_game_room (p : Premises)
    (h : p.redemptionMachines + p.chanceContrivances ≤ 5) : isGameRoom p = false := by
  simp [isGameRoom]; omega

/-- A non-profit is never a Game Room, however many machines it has. -/
theorem nonprofit_never_game_room (p : Premises) (h : p.forProfit = false) :
    isGameRoom p = false := by simp [isGameRoom, h]

/-- The separate-count reading is narrower: whatever it catches, the combined
count catches too. -/
theorem separately_implies_combined (p : Premises) (h : isGameRoomSeparately p = true) :
    isGameRoom p = true := by
  simp only [isGameRoomSeparately, isGameRoom, Bool.and_eq_true, Bool.or_eq_true,
    decide_eq_true_iff] at *
  exact ⟨h.1, by omega⟩

/-- **§ 1.4(a) can be read two ways.** Three redemption machines and three
chance machines make a Game Room counted together, but not counted apart. -/
theorem six_machine_readings_differ :
    ∃ p : Premises, isGameRoom p = true ∧ isGameRoomSeparately p = false :=
  ⟨{ redemptionMachines := 3, chanceContrivances := 3 }, by decide⟩

/-- No Amusement Redemption Machine offers a prize worth more than $5 wholesale. -/
theorem redemption_prize_at_most_5 (m : Machine) (h : isRedemptionMachine m = true) :
    m.prizeWholesale ≤ 5_00 := by
  simp only [isRedemptionMachine, Bool.and_eq_true, decide_eq_true_iff] at h
  unfold prizeCap at h
  exact Nat.le_trans h.2 (Nat.min_le_right _ _)

/-- At 50 cents a play or more the $5 limit governs; below it, ten times the charge. -/
theorem prize_cap_switches_at_50_cents (c : Nat) :
    (50 ≤ c → prizeCap c = 5_00) ∧ (c ≤ 50 → prizeCap c = 10 * c) := by
  constructor <;> intro h <;> unfold prizeCap <;> rw [Nat.min_def] <;> split <;> omega

/-- Both fees sit exactly on the $1,000 limit of § 2.1(c): no room below the cap. -/
theorem fees_at_cap : applicationFee = annualFeeLimit ∧ renewalFee = annualFeeLimit := by decide

/-- Every year of permits costs $1,000. -/
theorem fees_per_year (n : Nat) : feesOver n = n * 1_000_00 := by
  unfold feesOver applicationFee renewalFee
  split <;> rename_i h
  · simp [h]
  · obtain ⟨k, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
    rw [Nat.add_sub_cancel, Nat.add_mul, Nat.one_mul, Nat.add_comm]

/-- The renewal window is the 60 days before expiry. -/
theorem renewal_window (issued day : Nat) :
    inRenewalWindow (expiresOn issued) day = true ↔ issued + 305 ≤ day ∧ day < issued + 365 := by
  simp only [inRenewalWindow, Bool.and_eq_true, decide_eq_true_iff]; unfold expiresOn; omega

/-- A felony bars for at least as long as a misdemeanor on the same dates. -/
theorem felony_bars_longer (p : Prior) (day : Nat) (h : p.bars day = true) :
    ({ p with felony := true } : Prior).bars day = true := by
  simp [Prior.bars, Prior.lastDate, Prior.lookback] at *
  split at h <;> omega

/-- A later release from confinement never shortens the bar. -/
theorem later_release_never_shortens (p : Prior) (r day : Nat) (hr : p.releaseDay ≤ r)
    (h : p.bars day = true) : ({ p with releaseDay := r } : Prior).bars day = true := by
  simp [Prior.bars, Prior.lastDate, Prior.lookback] at *
  split at h <;> split <;> omega

/-- **The § 2.2(b)(1) look-back is ineffective.** Any § 2.2(b)(1) offense,
however old, means denial: § 3.8(b) has no time limit and § 2.2(b)(9) denies
for any violation of Section 3. (§ 2.1(d)(17) likewise asks the Applicant to
certify that no one acting for the Game Room has ever been convicted.) -/
theorem lookback_is_ineffective (a : Application) (h : a.priors ≠ []) : denied a = true := by
  cases hp : a.priors with
  | nil => exact absurd hp h
  | cons p ps => simp [denied, b9, s3_8_violated, hp]

/-- The same in one case: a misdemeanor ten years past passes (b)(1)–(8) but is
denied under (b)(9). -/
theorem old_misdemeanor_still_denied :
    let a : Application :=
      { applicantAge := 40, filedDay := 3650, priors := [{ felony := false, violationDay := 0 }] }
    b1 a = false ∧ deniedWithoutB9 a = false ∧ denied a = true := by decide

/-- An Applicant of 17 is always denied. -/
theorem minor_denied (a : Application) (h : a.applicantAge = 17) : denied a = true := by
  simp [denied, b3, h]

/-- Missing the 60-day inspection deadline is always a denial. -/
theorem slow_inspection_denied (a : Application) (h : 60 < a.inspectionDays) :
    denied a = true := by
  simp [denied, b7, inspectionTimely]; omega

/-- Waiting out § 2.5's 180 days after a final revocation ruling also clears
§ 2.2(b)(4), since the revocation comes no later than the ruling. -/
theorem reapply_clears_b4 (a : Application) (sinceRuling sinceRevocation : Nat)
    (hr : a.daysSinceRevocation = some sinceRevocation) (hle : sinceRuling ≤ sinceRevocation)
    (hm : mayReapply sinceRuling = true) : b4 a = false := by
  simp [mayReapply] at hm; simp [b4, hr]; omega

/-- From the Administrator's documentation to the examiner's order the
deadlines add to at most 77 days. -/
theorem appeal_clock_at_most_77 : noticeDays + requestDays + hearingDays + orderDays = 77 := by decide

/-- § 3.5: without an exemption a Game Room may operate exactly 14 hours a day,
8:00 a.m. to 9:59 p.m. -/
theorem hours_window (t : Nat) :
    mayOperateAt {} t = true ↔ 480 ≤ t ∧ t < 1320 := by
  simp only [mayOperateAt, Bool.false_or, Bool.and_eq_true, decide_eq_true_iff]
  unfold opens closes; omega

/-- Either § 3.13 exemption lifts the hours limit entirely. -/
theorem exemption_lifts_hours (e : Exemptions) (t : Nat)
    (h : e.charitableBingo = true ∨ e.foodAndBeverage = true) : mayOperateAt e t = true := by
  rcases h with h | h <;> simp [mayOperateAt, h]

/-- **Bingo exempts hours, not distance.** A charitable bingo game room next
door to a school may stay open at 3 a.m. but violates § 3.9. -/
theorem bingo_exempts_hours_not_distance :
    let e : Exemptions := { charitableBingo := true }
    let s : Site := { nearestSensitive := some 100 }
    mayOperateAt e (3 * 60) = true ∧ distancingViolation e false s = true := by decide

/-- One other Game Room, however close, never triggers § 3.9(b)(2). -/
theorem one_neighbor_is_allowed (d : Nat) : s3_9_b2 { otherGameRooms := [d] } = false := by
  by_cases hd : d ≤ 2000 <;> simp [s3_9_b2, List.filter, hd]

/-- Moving away from the nearest sensitive use never creates a violation. -/
theorem farther_is_never_worse (d d' : Nat) (others : List Nat) (hd : d ≤ d')
    (e : Exemptions) (g : Bool)
    (h : distancingViolation e g { nearestSensitive := some d, otherGameRooms := others } = false) :
    distancingViolation e g { nearestSensitive := some d', otherGameRooms := others } = false := by
  unfold distancingViolation s3_9_b1 s3_9_b2 at *
  cases hx : distanceExempt e g <;> simp only [hx, Bool.not_false, Bool.not_true,
    Bool.true_and, Bool.false_and, Bool.or_eq_false_iff, decide_eq_false_iff_not] at *
  exact ⟨by omega, h.2⟩

/-- The grandfather exemption is closed: no claim filed after April 30, 2015 qualifies. -/
theorem grandfather_closed (h : History) (hf : 20150430 < h.claimFiled) :
    grandfathered h = false := by
  simp [grandfathered]; intros; omega

/-- Seven entrées never qualify for the food and beverage exemption, whatever the sales. -/
theorem seven_entrees_never_qualify (f : FoodService) (h : f.entreesPerMealPeriod = 7) :
    foodBeverageQualifies f = false := by
  simp [foodBeverageQualifies, h]

/-- The windows are at least four feet tall. -/
theorem windows_at_least_four_feet_tall (s l hi w : Nat) (h : windowsComply s l hi w = true) :
    48 ≤ hi - l := by
  simp [windowsComply] at h; omega

/-- The county's machine fee never exceeds the State's. -/
theorem county_machine_fee_le_state (s : Nat) : countyMachineFee s ≤ s := by
  exact Nat.div_le_self _ _

/-- The civil penalty per violation is more than the Class A fine for the offense
($10,000 against $4,000). -/
theorem civil_cap_exceeds_criminal_fine : maxFine offenseGrade * 100 < civilPenaltyCap := by decide

/-! ### Worked cases -/

-- Six eight-liners in a for-profit store: a Game Room.
example : isGameRoom { chanceContrivances := 6 } = true := by decide
-- A 25-cent crane game with a $3 wholesale plush: the cap is $2.50, so not a redemption machine.
example : isRedemptionMachine { playCharge := 25, prizeWholesale := 3_00 } = false := by decide
-- A $1 game with a $5 prize is at the cap.
example : isRedemptionMachine { playCharge := 1_00, prizeWholesale := 5_00 } = true := by decide
-- Open from 10 p.m. to 2 a.m. on one night: four hours, up to $40,000 in civil penalties.
example : maxHoursPenalty 4 = 40_000_00 := by decide
-- 9:59 p.m. is open, 10:00 p.m. is not, 7:59 a.m. is not.
example : mayOperateAt {} (21 * 60 + 59) = true ∧ mayOperateAt {} (22 * 60) = false
    ∧ mayOperateAt {} (7 * 60 + 59) = false := by decide
-- Two other Game Rooms at 1,900 and 1,999 feet: violation; one moved to 2,001 feet: none.
example : distancingViolation {} false { otherGameRooms := [1900, 1999] } = true := by decide
example : distancingViolation {} false { otherGameRooms := [1900, 2001] } = false := by decide
-- Unlocking eight untaxed machines costs $840.
example : unlockCost 8 = 840_00 := by decide
-- A restaurant with ten entrées and 60% of net income from food qualifies.
example : foodBeverageQualifies
    { primaryBusiness := true, entreesPerMealPeriod := 10, facilities := true,
      sameHours := true, foodBeverageIncome := 60_000_00, totalNetIncome := 100_000_00 }
    = true := by decide
-- A felony conviction with release three years before filing still bars; a misdemeanor would not.
example : ({ felony := true, violationDay := 0, releaseDay := 1000 } : Prior).bars (1000 + 3 * 365) = true
    ∧ ({ felony := false, violationDay := 0, releaseDay := 1000 } : Prior).bars (1000 + 3 * 365) = false := by
  decide
-- Ten years of permits: $10,000.
example : feesOver 10 = 10_000_00 := by decide

/-! ## 4. The remaining provisions

§§ 1.1, 1.3, 2.4, 2.6 (renewal mechanics), 2.9, 3.3, 3.6, 3.7, 3.10, 3.12,
3.14 and 3.15, encoded with the same three passes. §§ 4.1 (cumulative effect)
and 4.2 (severability) state no rule and are recorded as narrative in
`data/harris/coverage/C28.csv`.
-/

/-! ### § 1.1, § 1.3, § 2.9: scope and effect -/

/-- § 1.1: "These Regulations do not legalize anything prohibited under the
Texas Penal Code or any other law(s) or regulation(s)." Conduct is lawful only
if it is lawful under the regulations *and* under every other law. -/
def lawfulOverall (lawfulUnderRegulations lawfulUnderOtherLaw : Bool) : Bool :=
  lawfulUnderRegulations && lawfulUnderOtherLaw

/-- § 1.3: "These Regulations apply to enterprises located in Harris County,
Texas." Unlike Subchapters 28B, 28D and 28E, no unincorporated-area limit:
an enterprise inside a city is covered too (§ 4.1 speaks of the cumulative
authority of "its incorporated municipalities"). -/
def covered (inHarrisCounty : Bool) (_inCity : Bool) : Bool := inHarrisCounty

/-- § 2.9: issuing a permit "shall not excuse" anyone "from compliance with
such law(s)". Whether a person complies with other law never depends on
holding a permit. -/
def compliesWithOtherLaw (_holdsPermit : Bool) (meetsOtherLaw : Bool) : Bool := meetsOtherLaw

/-! ### § 2.4: operating while a district court appeal is pending -/

/-- What was appealed to the hearing examiner, § 2.4. -/
inductive Appealed where
  | denial | revocation | suspension
  deriving DecidableEq, Repr

/-- § 2.4: after an unsuccessful appeal of a revocation or suspension the Game
Room "shall not operate" pending the district court appeal; after a successful
one it "may resume operation"; and "No Game Room may operate pending an appeal
for denial", whoever won before the hearing examiner. -/
def mayOperatePendingCourt (what : Appealed) (wonBeforeExaminer : Bool) : Bool :=
  match what with
  | .denial => false
  | .revocation | .suspension => wonBeforeExaminer

/-! ### § 2.6: renewal mechanics (days counted to expiry) -/

/-- § 2.6(b): the $1,000 permit fee is "non-refundable". -/
def renewalFeeRefundable : Bool := false

/-- § 2.6(b): the receipt is hand delivered or certified-mailed "within 14
days of the receipt of the non-refundable fee". -/
def receiptDays : Nat := 14

/-- § 2.6(a): a renewal filed "starting 60 days before expiration" keeps "the
previous permit ... in effect until the Game Room Permit Administrator makes a
determination". `filedBefore` is how many days before expiry the completed
application was filed; `daysAfterExpiry` how long after expiry we ask. -/
def permitInEffectAfterExpiry (filedBefore daysAfterExpiry : Nat) (determined : Bool) : Bool :=
  daysAfterExpiry = 0 || (0 < filedBefore && filedBefore ≤ 60 && !determined)

/-! ### § 3.3: fire and life safety -/

/-- The facts § 3.3 asks about, during business or other hours of operation. -/
structure FireFacts where
  /-- (b) doors "readily accessible without the use of a key, special
  knowledge, or effort". -/
  doorsFreeToOpen : Bool := true
  /-- (c) complies with "all construction and fire codes" (adopted elsewhere:
  the codes themselves are not in this text, hence an input). -/
  meetsCodes : Bool := true
  /-- (c) has paid "any court-approved fee(s)" for inspection, plan review,
  occupancy load calculation or complaint (amounts set by court order, not here). -/
  feesPaid : Bool := true
  /-- (d) gives "any Fire Safety Official ... immediate access to the premises
  at all times". -/
  immediateAccess : Bool := true
  /-- (e) uses electronic locks "to prevent entry during business hours". -/
  electronicLocks : Bool := false
  deriving DecidableEq, Repr

/-- § 3.3(b)–(e). -/
def s3_3_complies (f : FireFacts) : Bool :=
  f.doorsFreeToOpen && f.meetsCodes && f.feesPaid && f.immediateAccess && !f.electronicLocks

/-! ### § 3.6: display of the permit -/

/-- Where the permit is posted, § 3.6(b). -/
structure Display where
  /-- a "current" permit -/
  current : Bool
  /-- "in plain sight" -/
  plainSight : Bool
  /-- "in a common area accessible to the public without having to enter into
  a controlled area of the business" -/
  publicCommonArea : Bool
  deriving DecidableEq, Repr

/-- § 3.6(b). -/
def s3_6_complies (d : Display) : Bool := d.current && d.plainSight && d.publicCommonArea

/-! ### § 3.7: recordkeeping -/

/-- The fields § 3.7(b)(1) requires in each employee record. -/
inductive EmployeeField where
  | name | address | dateOfBirth | stateIdOrSsn | jobFunction | w2OrW4
  | workApplication | i9 | photograph
  deriving DecidableEq, Repr

/-- § 3.7(b)(1): all nine fields. -/
def employeeFields : List EmployeeField :=
  [.name, .address, .dateOfBirth, .stateIdOrSsn, .jobFunction, .w2OrW4,
   .workApplication, .i9, .photograph]

/-- The fields of the § 3.7(b)(2) daily register (no address, unlike (b)(1)). -/
def registerFields : List EmployeeField := [.name, .dateOfBirth, .stateIdOrSsn, .jobFunction]

/-- § 3.7(b)(1): an employee record is complete if it has every field. -/
def employeeRecordComplete (have_ : List EmployeeField) : Bool :=
  employeeFields.all (have_.contains ·)

/-- What § 3.7(b)(3) requires for each machine, in the tax record spreadsheet. -/
structure MachineRecord where
  manufacturer : Bool
  serialNumber : Bool
  machineType : Bool
  /-- State tax stamp serial number with year of expiration. -/
  stateStamp : Bool
  /-- Harris County tax stamp with year of expiration. -/
  countyStamp : Bool
  /-- Owners, profit takers and registrants with their interests. -/
  ownership : Bool
  deriving DecidableEq, Repr

/-- § 3.7(b)(3). -/
def MachineRecord.complete (m : MachineRecord) : Bool :=
  m.manufacturer && m.serialNumber && m.machineType && m.stateStamp && m.countyStamp && m.ownership

/-- § 3.7(c): the daily register is preserved "for 90 days after the date the
register was made". `age` in days. -/
def registerMustBeKept (age : Nat) : Bool := age ≤ 90

/-- § 3.7(d): "Each record ... that is missing and/or is deficient is ... a
separate violation. Each day the record is missing ... is ... a separate
violation." Read as one violation per record per day (cents). -/
def maxRecordPenalty (badRecords days : Nat) : Nat := badRecords * days * civilPenaltyCap

/-! ### § 3.10: memberships -/

/-- The facts § 3.10 asks about over a period of `days`. -/
structure Membership where
  /-- (c) patrons denied entry or participation for want of a membership. -/
  personsDenied : Nat := 0
  /-- (d) membership cards issued. -/
  cardsIssued : Nat := 0
  /-- (e) individuals subjected to a check-in procedure before entering or
  exiting. -/
  personsCheckedIn : Nat := 0
  /-- (b) any membership scheme at all, "for any purpose". -/
  hasMemberships : Bool := false
  deriving DecidableEq, Repr

/-- § 3.10(b)–(e). -/
def s3_10_violated (m : Membership) : Bool :=
  m.hasMemberships || 0 < m.personsDenied || 0 < m.cardsIssued || 0 < m.personsCheckedIn

/-- § 3.10(f): one violation per person denied, per card, per person checked
in; "Each day a violation occurs" is also a separate violation. Read as the
per-person count plus one per day of a continuing scheme. -/
def s3_10_violations (m : Membership) (days : Nat) : Nat :=
  m.personsDenied + m.cardsIssued + m.personsCheckedIn + (if s3_10_violated m then days else 0)

/-! ### § 3.12: illegal machines -/

/-- The facts § 3.12 asks about. -/
structure Gambling where
  /-- § 1.4(a)(1)–(2) machines in the Game Room. -/
  machines : Nat
  /-- Machines "being used and/or ... used for illegal gambling" (§ 3.12(b)). -/
  usedForGambling : Nat
  /-- (c) a law enforcement agency determined by investigation that the Game
  Room operated in violation of Penal Code ch. 47. -/
  leFinding : Bool
  deriving DecidableEq, Repr

/-- § 3.12(b)–(c): the machines in violation. After a law enforcement
finding, "every machine described in Subsection 1.4(a)(1)-(2) located in the
Game Room shall be considered in violation". -/
def machinesInViolation (g : Gambling) : Nat :=
  if g.leFinding then g.machines else min g.usedForGambling g.machines

/-- § 3.12(c): civil penalty up to $10,000 per machine, each day separate. -/
def maxGamblingPenalty (g : Gambling) (days : Nat) : Nat :=
  machinesInViolation g * days * civilPenaltyCap

/-- § 3.12(d): "grounds for mandatory denial and/or mandatory revocation" —
unlike §§ 3.3–3.10, where a violation is a ground for "denial, revocation, or
suspension". -/
inductive Sanction where
  | mandatoryDenialOrRevocation | denialRevocationOrSuspension
  deriving DecidableEq, Repr

/-- Which sanction a violation of a given Section 3 subsection carries. -/
def sanctionFor (subsection : Nat) : Sanction :=
  if subsection = 12 then .mandatoryDenialOrRevocation else .denialRevocationOrSuspension

/-- § 3.12(e): compliance with the regulations, including operating under a
permit, "is not a defense to prosecution" under Penal Code ch. 47. -/
def ch47Defense (_compliesWithRegulations _holdsPermit : Bool) : Bool := false

/-- Which subsections of Section 3 carry their own Class A misdemeanor clause
("A Person commits a Class A misdemeanor offense if ..."). § 3.12 has none,
though LG § 234.138 makes knowing operation in violation of any regulation
adopted under § 234.133 a Class A misdemeanor anyway. -/
def hasOwnClassAClause (subsection : Nat) : Bool :=
  1 ≤ subsection && subsection ≤ 11

/-! ### § 3.14: owners of an illegal Game Room -/

/-- § 3.14: "It is not a defense to prosecution ... if an individual does not
have the DBAs in his/her name and/or does not lease the property in his/her
name." The text says "under this Section" though § 3.14 defines no offense of
its own; read as prosecution under these Regulations. -/
def ownershipDefense (_dbaInOwnName _leaseInOwnName : Bool) : Bool := false

/-! ### § 3.15: injunction and expenses -/

/-- The expenses § 3.15 lets the County recover (cents). -/
structure Expenses where
  attorneyFees : Nat := 0
  courtCosts : Nat := 0
  mediationFees : Nat := 0
  investigatoryCosts : Nat := 0
  deriving DecidableEq, Repr

/-- § 3.15: "reasonable attorney's fees, court costs, mediation fees, and
investigatory costs". -/
def recoverableCounty (e : Expenses) : Nat :=
  e.attorneyFees + e.courtCosts + e.mediationFees + e.investigatoryCosts

/-- LG § 234.137(c), the statute § 3.15 restates: "reasonable attorney's fees,
court costs, and investigatory costs" — no mediation fees. -/
def recoverableStatute (e : Expenses) : Nat :=
  e.attorneyFees + e.courtCosts + e.investigatoryCosts

/-! ### Statements and proofs for Part 4 -/

/-- § 1.1: the regulations never make lawful what other law forbids. -/
theorem no_legalization (r : Bool) : lawfulOverall r false = false := by
  cases r <;> rfl

/-- § 1.3: coverage does not depend on being inside a city. -/
theorem city_enterprises_covered (c : Bool) : covered true c = true := rfl

/-- § 2.9: a permit never cures a breach of other law. -/
theorem permit_no_excuse : compliesWithOtherLaw true false = false := rfl

/-- § 2.4: an applicant who won a denial appeal before the hearing examiner
still may not operate while the matter is in district court, but a permit
holder who won a revocation appeal may (`denial_winner_cannot_operate`). -/
theorem denial_winner_cannot_operate :
    mayOperatePendingCourt .denial true = false ∧
    mayOperatePendingCourt .revocation true = true := ⟨rfl, rfl⟩

/-- § 2.4: losing before the examiner always stops operation. -/
theorem loser_never_operates (w : Appealed) : mayOperatePendingCourt w false = false := by
  cases w <;> rfl

/-- § 2.6(a): a timely renewal keeps the permit alive past expiry for as long
as the Administrator has not decided — the text sets no deadline for that
decision, so there is no bound. -/
theorem timely_renewal_unbounded (filed n : Nat) (h1 : 0 < filed) (h2 : filed ≤ 60) :
    permitInEffectAfterExpiry filed n false = true := by
  simp [permitInEffectAfterExpiry]; omega

/-- § 2.6(a): filing more than 60 days early does not trigger the carry-over. -/
theorem early_filing_no_carryover (n : Nat) (h : 0 < n) :
    permitInEffectAfterExpiry 61 n false = false := by
  simp [permitInEffectAfterExpiry]; omega

/-- § 3.3(e): an electronic lock alone is a violation. -/
theorem electronic_lock_violates : s3_3_complies { electronicLocks := true } = false := rfl

/-- § 3.7: every register field is an employee-record field, but the
register omits the address. -/
theorem register_fields_subset :
    registerFields.all (employeeFields.contains ·) = true ∧
    registerFields.contains .address = false := by decide

/-- § 3.7(d): a single missing employee record for 30 days exposes the Owner
to up to $300,000. -/
theorem one_record_month : maxRecordPenalty 1 30 = 300_000_00 := by decide

/-- § 3.10: issuing even one card is a violation. -/
theorem one_card_violates (m : Membership) (h : 0 < m.cardsIssued) : s3_10_violated m = true := by
  simp [s3_10_violated]; omega

/-- § 3.12(c): after a law enforcement finding, the penalty reaches every
machine, even ones never shown to have been used for gambling. -/
theorem finding_reaches_every_machine (g : Gambling) (h : g.leFinding = true) :
    machinesInViolation g = g.machines := by
  simp [machinesInViolation, h]

/-- § 3.12(c): the finding never lowers the count. -/
theorem finding_never_lowers (n u days : Nat) :
    maxGamblingPenalty ⟨n, u, false⟩ days ≤ maxGamblingPenalty ⟨n, u, true⟩ days := by
  simp only [maxGamblingPenalty, machinesInViolation]
  apply Nat.mul_le_mul_right; apply Nat.mul_le_mul_right; simp; exact Nat.min_le_right _ _

/-- § 3.12 is the only Section 3 subsection whose violation forces denial or
revocation, and it has no Class A clause of its own (§ 3.12 vs §§ 3.3–3.11). -/
theorem s3_12_differs :
    sanctionFor 12 = .mandatoryDenialOrRevocation ∧ hasOwnClassAClause 12 = false ∧
    sanctionFor 3 = .denialRevocationOrSuspension ∧ hasOwnClassAClause 3 = true := by decide

/-- § 3.12(e) and § 3.14: neither compliance, a permit, nor keeping the DBA
and lease out of one's own name is a defense. -/
theorem no_paper_defenses (a b : Bool) : ch47Defense a b = false ∧ ownershipDefense a b = false :=
  ⟨rfl, rfl⟩

/-- § 3.15 lets the County recover mediation fees, which LG § 234.137(c), the
statute it rests on, does not list: the county order reaches further than the
statute whenever there are mediation fees (`mediation_fees_beyond_statute`). -/
theorem mediation_fees_beyond_statute (e : Expenses) (h : 0 < e.mediationFees) :
    recoverableStatute e < recoverableCounty e := by
  simp [recoverableStatute, recoverableCounty]; omega

-- A display behind the cashier's controlled area does not comply.
example : s3_6_complies ⟨true, true, false⟩ = false := rfl
-- Ten machines, two seen in use, no finding, three days: 2 × 3 × $10,000.
example : maxGamblingPenalty ⟨10, 2, false⟩ 3 = 60_000_00 := by decide
-- The same after a law enforcement finding: 10 × 3 × $10,000.
example : maxGamblingPenalty ⟨10, 2, true⟩ 3 = 300_000_00 := by decide
-- An employee record without the I-9 is incomplete.
example : employeeRecordComplete [.name, .address, .dateOfBirth, .stateIdOrSsn,
    .jobFunction, .w2OrW4, .workApplication, .photograph] = false := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(28, "Sec_1_Generally_(Game_Room_Regulations)"),
   (28, "1.2_Administration,_Game_Room_Regulations"),
   (28, "1.4_Definitions"),
   (28, "2.1_Application,_Game_Rooms"),
   (28, "2.2_Grounds_For_Denial,_Revocation,_Or_Suspension_Of_A_Game_Room_Permit"),
   (28, "2.3_Appeal_Hearings"),
   (28, "2.5_Reapplication"),
   (28, "2.6_Permit_Renewal;_Permit_Fee\x2d\x2dLevied;_Amount;_Payment"),
   -- (`--` written as \x2d\x2d: tools/harris_coverage.py strips `--` comments)
   (28, "2.7_Contents_Of_A_Game_Room_Permit"),
   (28, "2.8_Penalty_For_Operating_Without_A_Game_Room_Permit"),
   (28, "3.1_Inspection_By_A_Peace_Officer"),
   (28, "3.2_Game_Room_Sign_Required"),
   (28, "3.4_Transparent_And_Uncovered_Windows_And_Doors_Required"),
   (28, "3.5_Hours_Of_Operation"),
   (28, "3.8_Prohibited_Employment"),
   (28, "3.9_Distancing_Restrictions"),
   (28, "3.11_Machines_Located_In_A_Game_Room"),
   (28, "3.13_Requirements_To_Qualify_For_Food_And_Beverage_Sales_Or_Charitable_Bingo_Exemptions"),
   (28, "1.1_Authority_To_Regulate_Game_Rooms"),
   (28, "1.3_Area_Covered_By_These_Regulations"),
   (28, "2.4_Game_Room_Operation_During_Pendency_Of_Appeals_To_District_Court"),
   (28, "2.9_Effect"),
   (28, "3.3_Fire_And_Life_Safety"),
   (28, "3.6_Display_Of_A_Game_Room_Permit"),
   (28, "3.7_Recordkeeping"),
   (28, "3.10_Game_Room_Memberships"),
   (28, "3.12_Illegal_Machines"),
   (28, "3.14_Owners_Of_An_Illegal_Game_Room"),
   (28, "3.15_Injunction_And_Civil_Penalty")]

#guard countyCitesExist countyCites

/-- State sections the regulations rest on or cite. -/
def cites : List (Code × String) :=
  [(.LG, "234.133"), (.LG, "234.137"), (.LG, "234.138"), (.PE, "47.01"), (.GV, "2001.174")]

#guard citesExist cites

-- § 2.3(i) cites "Section 2001.174 of the Texas Local Government Code"; the
-- corpus has § 2001.174 in the Government Code, not the Local Government Code.
#guard !citesExist [(.LG, "2001.174")]

end TxLaw.Harris.Rules.GameRooms
