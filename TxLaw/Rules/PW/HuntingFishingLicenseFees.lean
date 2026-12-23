import TxLaw.Rules.Core

/-!
# Parks and Wildlife Code §§ 42.012, 42.0175, 46.004: license fees, waivers, the license year

Written from the official text (current through 2025).

Modelled, clause by clause:
* § 42.012(a): the resident hunting license fee, "$8 or an amount set by the
  commission, whichever amount is more".
* § 42.012(b): the commission *may* lower or waive the fee, or waive the license
  requirement, for a resident under 17, 65 or older, or in a department event;
  it *shall* waive the fee for a qualified veteran with a disability and for a
  resident on active duty in one of four named forces.
* § 42.012(c): "qualified veteran with a disability".
* § 46.004(a), (d), (e): the resident ($8), lifetime resident ($300) and
  nonresident ($15) fishing license fee floors.
* § 46.004(b)(1)–(4): the discretionary classes for fishing; § 46.004(c): the
  mandatory fishing waivers.
* § 42.0175(a): the yearly period (September 1 through August 31) and the
  early-issue rule; § 42.0175(b): a 16-year-old's license stays valid after 17.
* Residency, from § 42.001(1) (hunting) and § 46.0011(1) (fishing), because the
  waivers for active-duty members reach only a "resident".

Theorems: an ordinary fee is never below its floor or the commission's amount,
and rises with the commission's amount; a mandatory waiver yields $0 whatever
the commission does; the disability-rating test is exact at 50 percent; the
two readings of the compensation clause of § 42.012(c) differ; the mandatory
waiver of § 42.012(b) relieves the fee only, not the license requirement; the hunting
and fishing discretionary classes differ (blind and commercial fishermen only
for fishing, department events only for hunting); a member of the United States
forces on active duty is always waived, a Texas State Guard member only if
otherwise a resident; a license issued for the coming year is valid for more
than a year; and § 42.0175(b) reaches only 16-year-olds although an early-issued
license lets a 15-year-old reach 17 within its term.

Recorded choices, marked **A choice:** and listed in `CaseLaw`: a § 42.012(b) or
§ 46.004(b) "lower fee" may go below the (a) floor; the § 46.004(b)–(c) waivers
reach the annual resident and nonresident fees but not the lifetime fee of (d);
"United States military forces" read as the "United States armed forces" of the
residency definitions; the compensation condition of § 42.012(c) governs both
prongs; age in whole years, reached on the birthday; "more than six months" of
residence counted forward from the day residence began (Government Code
§ 311.014(c)).

Dates are `Day`s (`date 2025 8 15`). The year in which a license expires is
read off the year and month of issuance (`expiryYear`), so the statements about
every date of issuance are made on those.

Not modelled: commission-set dates other than September 1 / August 31 and the
transition-period fees and terms of § 42.0175(a); the lifetime resident hunting
license (§ 42.0121) and nonresident hunting licenses (§§ 42.0141, 42.0143);
collection and issuance fees (§ 46.004(f)); fishing license terms (§ 46.007);
license exemptions (§§ 42.002, 46.002); who must buy which license. Whether a
person is "blind as defined by Section 94.001, Human Resources Code"
(§ 46.004(b)(2)) is supplied as a fact: that section is not in the corpus.
Whether a veteran has "a service connected disability, as defined by the United
States Department of Veterans Affairs" is likewise a fact. Money is in cents.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PW.HuntingFishingLicenseFees

/-! ## 1. Types -/

/-- The forces named in § 42.012(b) and § 46.004(c): "the United States military
forces, the Texas Army National Guard, the Texas Air National Guard, or the
Texas State Guard". The model records one force per person. A Texas Army or Air
National Guard member on federal active duty is also a member of the United
States armed forces and should be entered as `usMilitary`, which also makes the
member a resident under §§ 42.001(1)(B), 46.0011(1)(B). `texasArmyGuard` and
`texasAirGuard` are for members not on federal active duty. -/
inductive Force where
  | usMilitary | texasArmyGuard | texasAirGuard | texasStateGuard
  deriving DecidableEq, Repr

/-- The licenses whose fees these sections fix. -/
inductive License where
  /-- § 42.012(a) -/
  | residentHunting
  /-- § 46.004(a) -/
  | residentFishing
  /-- § 46.004(d) -/
  | lifetimeResidentFishing
  /-- § 46.004(e) -/
  | nonresidentFishing
  deriving DecidableEq, Repr

/-- What the commission does for a person in a discretionary class
(§ 42.012(b) first sentence, § 46.004(b)): nothing, "a lower fee", "waive the
fee", or "waive the ... license requirement". -/
inductive Discretion where
  | none
  | lower (amount : Cents)
  | waiveFee
  | waiveRequirement
  deriving DecidableEq, Repr

/-- The facts about the person the sections ask about. -/
structure Person where
  /-- Age in whole years when the license is issued. §§ 42.012(b), 46.004(b)(3)–(4) -/
  age : Nat := 30
  /-- The day of "applying for a hunting license" or "a fishing license".
  §§ 42.001(1)(A), 46.0011(1)(A) -/
  applied : Day := date 2025 9 1
  /-- The day since which the individual "has resided continuously in this
  state", up to applying; `none` for one who does not reside here.
  §§ 42.001(1)(A), 46.0011(1)(A) -/
  residedSince : Option Day := some (date 2000 1 1)
  /-- "a dependent of a member of the United States armed forces on active duty".
  §§ 42.001(1)(C), 46.0011(1)(C) -/
  dependentOfActiveDuty : Bool := false
  /-- "a terminally ill individual". § 42.001(1)(D) (hunting only) -/
  terminallyIll : Bool := false
  /-- "participating in an event sponsored by a charitable nonprofit
  organization". § 42.001(1)(D) -/
  inCharitableNonprofitEvent : Bool := false
  /-- "if approved by the director". § 42.001(1)(D) -/
  directorApproved : Bool := false
  /-- "a member of the Kickapoo Traditional Tribe of Texas". § 42.001(1)(E)
  (hunting only) -/
  kickapooMember : Bool := false
  /-- "possesses documentation of membership sanctioned by the Bureau of Indian
  Affairs". § 42.001(1)(E) -/
  hasBiaSanctionedDocumentation : Bool := false
  /-- In a category the commission designates as residents. §§ 42.001(1)(F), 46.0011(1)(D) -/
  designatedResident : Bool := false
  /-- On active duty as a member of the named force, if any.
  §§ 42.012(b), 46.004(c); and, for `usMilitary`, §§ 42.001(1)(B), 46.0011(1)(B) -/
  activeDuty : Option Force := none
  /-- "participating in an event that is sponsored or co-sponsored by the
  department with the approval of the director". § 42.012(b) -/
  inDepartmentEvent : Bool := false
  /-- "has a general commercial fisherman's license of this state". § 46.004(b)(1) -/
  commercialFisherman : Bool := false
  /-- "blind as defined by Section 94.001, Human Resources Code" (supplied). § 46.004(b)(2) -/
  blind : Bool := false
  /-- A veteran with "a service connected disability, as defined by the United
  States Department of Veterans Affairs". § 42.012(c) -/
  serviceConnectedDisability : Bool := false
  /-- The disability consists of "the loss of the use of a lower extremity". § 42.012(c) -/
  lostUseOfLowerExtremity : Bool := false
  /-- The disability rating, in percent. § 42.012(c) -/
  disabilityRating : Nat := 0
  /-- "receiving compensation from the United States for the disability". § 42.012(c) -/
  receivingCompensation : Bool := false
  deriving DecidableEq, Repr

/-- How a license was issued, for § 42.0175(a). -/
structure Issue where
  /-- The date of issuance. -/
  on : Day
  /-- Issued before September 1 for the yearly period that begins that September 1
  (the third sentence of § 42.0175(a)). Ignored for licenses issued on or after
  September 1. -/
  forComingYear : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- §§ 42.001(1)(A), 46.0011(1)(A): "an individual who has resided continuously
in this state for more than six months immediately before applying".

**A choice:** the six months are counted forward from the day residence began,
as Government Code § 311.014(c) counts months ("the period ends on the same
numerical day in the concluding month ... unless there are not that many days",
which is `plusMonths`), and "more than" six months means applying after the day
that period ends. Counting back from the day of applying gives a different
answer only around the ends of months. See `CaseLaw.sixMonthsResidence`. -/
def residedMoreThanSixMonths (p : Person) : Bool :=
  p.residedSince.any fun since => plusMonths since 6 < p.applied

/-- § 42.001(1)(D): "if approved by the director, a terminally ill individual
who is participating in an event sponsored by a charitable nonprofit
organization". -/
def sec42_001_1D (p : Person) : Bool :=
  p.directorApproved && p.terminallyIll && p.inCharitableNonprofitEvent

/-- § 42.001(1)(E): "a member of the Kickapoo Traditional Tribe of Texas who
possesses documentation of membership sanctioned by the Bureau of Indian Affairs". -/
def sec42_001_1E (p : Person) : Bool := p.kickapooMember && p.hasBiaSanctionedDocumentation

/-- § 42.001(1)(A)–(F): "Resident" for chapter 42 (hunting).

**A choice:** (B) says "United States armed forces"; §§ 42.012(b) and 46.004(c)
say "United States military forces". Both are read as `Force.usMilitary`. -/
def sec42_001_1 (p : Person) : Bool :=
  residedMoreThanSixMonths p || p.activeDuty == some .usMilitary || p.dependentOfActiveDuty
    || sec42_001_1D p || sec42_001_1E p || p.designatedResident

/-- § 46.0011(1)(A)–(D): "Resident" for chapter 46 (fishing). It has no
counterpart to § 42.001(1)(D) or (E). Same choice as `sec42_001_1`. -/
def sec46_0011_1 (p : Person) : Bool :=
  residedMoreThanSixMonths p || p.activeDuty == some .usMilitary || p.dependentOfActiveDuty
    || p.designatedResident

/-- § 42.012(a): "$8 or an amount set by the commission, whichever amount is more". -/
def sec42_012a (commission : Cents) : Cents := max 8_00 commission

/-- § 42.012(b), first sentence: the commission "may set a lower fee or waive the
fee or license requirement for a resident who is under 17 years old, 65 years
old or older, or participating in an event ..." -/
def sec42_012b_may (p : Person) : Bool :=
  sec42_001_1 p && (p.age < 17 || 65 ≤ p.age || p.inDepartmentEvent)

/-- § 42.012(c): a veteran with a service connected disability "consisting of the
loss of the use of a lower extremity or of a disability rating of 50 percent or
more and who is receiving compensation from the United States for the disability".

**A choice:** the sentence does not say whether "and who is receiving
compensation" governs both prongs or only the 50-percent-rating prong it
follows. It is read as governing both, since "who is" refers back to "a
veteran", not to a rating. The other reading is `sec42_012c_ratingOnly`; see
`compensation_reach_matters` and `CaseLaw.compensationReach`. -/
def sec42_012c (p : Person) : Bool :=
  p.serviceConnectedDisability && (p.lostUseOfLowerExtremity || 50 ≤ p.disabilityRating)
    && p.receivingCompensation

/-- The other reading of § 42.012(c): the compensation condition attaches only to
the "disability rating of 50 percent or more" prong. -/
def sec42_012c_ratingOnly (p : Person) : Bool :=
  p.serviceConnectedDisability
    && (p.lostUseOfLowerExtremity || (50 ≤ p.disabilityRating && p.receivingCompensation))

/-- § 42.012(b), second sentence: "shall waive the fee for a qualified veteran with
a disability and for a resident on active duty" in a named force. -/
def sec42_012b_shall (p : Person) : Bool :=
  sec42_012c p || (sec42_001_1 p && p.activeDuty.isSome)

/-- § 46.004(a): resident fishing, "$8 or an amount set by the commission,
whichever amount is more". -/
def sec46_004a (commission : Cents) : Cents := max 8_00 commission

/-- § 46.004(b)(1): "a resident who has a general commercial fisherman's license". -/
def sec46_004b1 (p : Person) : Bool := sec46_0011_1 p && p.commercialFisherman

/-- § 46.004(b)(2): "a resident who is blind". -/
def sec46_004b2 (p : Person) : Bool := sec46_0011_1 p && p.blind

/-- § 46.004(b)(3): "a resident or nonresident who is under 17 years old". -/
def sec46_004b3 (p : Person) : Bool := p.age < 17

/-- § 46.004(b)(4): "a resident or nonresident who is 65 years old or over". -/
def sec46_004b4 (p : Person) : Bool := 65 ≤ p.age

/-- § 46.004(c): "shall waive the fee for a qualified veteran with a disability as
defined by Section 42.012 and for a resident on active duty" in a named force.
The veteran clause, unlike the active-duty clause, does not say "resident". -/
def sec46_004c (p : Person) : Bool :=
  sec42_012c p || (sec46_0011_1 p && p.activeDuty.isSome)

/-- § 46.004(d): lifetime resident fishing, "$300 or an amount set by the
commission, whichever amount is more". -/
def sec46_004d (commission : Cents) : Cents := max 300_00 commission

/-- § 46.004(e): nonresident fishing, "$15 or an amount set by the commission,
whichever amount is more". -/
def sec46_004e (commission : Cents) : Cents := max 15_00 commission

/-- The statutory floor of each fee. -/
def floor : License → Cents
  | .residentHunting => 8_00 | .residentFishing => 8_00
  | .lifetimeResidentFishing => 300_00 | .nonresidentFishing => 15_00

/-- The fee before any waiver, given the commission's amount. -/
def statutoryFee : License → Cents → Cents
  | .residentHunting, c => sec42_012a c
  | .residentFishing, c => sec46_004a c
  | .lifetimeResidentFishing, c => sec46_004d c
  | .nonresidentFishing, c => sec46_004e c

/-- The person is in a class the commission *may* relieve.

**A choice:** "the fee" in § 46.004(b) and (c) is read as the annual license fee
of (a) or (e), not the lifetime fee of (d) nor the collection and issuance fees
of (f). Reaching (e) but not (d) is the recorded choice
(`CaseLaw.fishingWaiverReach`). For (b), reaching (e) is supported by (b)(3)–(4),
which name nonresidents; for (c), only by its veteran clause lacking the word
"resident". Nothing in the text tells (d) apart from (e) here; leaving (d) out
is the choice itself. See `lifetime_reach_matters`. -/
def discretionary : License → Person → Bool
  | .residentHunting, p => sec42_012b_may p
  | .residentFishing, p | .nonresidentFishing, p =>
      sec46_004b1 p || sec46_004b2 p || sec46_004b3 p || sec46_004b4 p
  | .lifetimeResidentFishing, _ => false

/-- The person is in a class the commission *shall* relieve of the fee.
Same choice as `discretionary` on the reach of § 46.004(c). -/
def mandatory : License → Person → Bool
  | .residentHunting, p => sec42_012b_shall p
  | .residentFishing, p | .nonresidentFishing, p => sec46_004c p
  | .lifetimeResidentFishing, _ => false

/-- The fee the person pays.

**A choice:** § 42.012(a) and § 46.004(a) say the fee is the floor "or" the
commission's amount, "whichever amount is more"; (b) of each lets the commission
"set a lower fee". (b) is the narrower provision, and because its "waive the
fee" already reaches $0, its "lower fee" is read as not bounded by the (a)
floor. This is not settled by Government Code § 311.026 (applied to this code by
§ 1.002): its subsection (a) asks first for a reading giving effect to both, and
one exists (a lower fee of at least $8 but below a commission amount above $8);
the exception rule of its subsection (b) applies only to an irreconcilable
conflict. See `CaseLaw.lowerFeeBelowFloor`.
A "lower" amount above the ordinary fee is not lower, so it is capped there. -/
def fee (l : License) (p : Person) (commission : Cents) (act : Discretion) : Cents :=
  if mandatory l p then 0
  else if discretionary l p then
    match act with
    | .none => statutoryFee l commission
    | .lower n => min n (statutoryFee l commission)
    | .waiveFee | .waiveRequirement => 0
  else statutoryFee l commission

/-- Whether the license requirement survives the powers of § 42.012(b) and
§ 46.004(b)–(c). Only the discretionary power reaches "the ... license
requirement"; the mandatory waivers say "the fee". Exemptions elsewhere
(§§ 42.002, 46.002, e.g. § 42.002(d) for a resident veteran acting under
§ 11.208) are not modelled, so `true` does not mean the person must buy one. -/
def licenseRequired (l : License) (p : Person) (act : Discretion) : Bool :=
  !(discretionary l p && act == .waiveRequirement)

/-- The other reading of § 46.004(c): it also waives the lifetime fee of (d). -/
def lifetimeFeeIfCReachesD (p : Person) (commission : Cents) : Cents :=
  if sec46_004c p then 0 else sec46_004d commission

/-- § 42.0175(a): the last day of validity. With the commission's default dates,
each yearly period runs September 1 through August 31 of the next year. A
license issued on or after September 1 expires the next August 31; one issued
before September 1 for the coming period is "valid from the date of issuance
through August 31 of the following year"; any other expires this August 31.
This is the year of that August 31, from the year and month of issuance. -/
def expiryYear (y m : Nat) (forComingYear : Bool) : Nat :=
  if 9 ≤ m || forComingYear then y + 1 else y

/-- § 42.0175(a): the last day of validity, August 31 of `expiryYear`. -/
def sec42_0175a_expiry (i : Issue) : Day :=
  date (expiryYear i.on.ymd.1 i.on.ymd.2.1 i.forComingYear) 8 31

/-- § 42.0175(a): valid on date `x` — from issuance through expiry. -/
def validOn (i : Issue) (x : Day) : Bool := i.on ≤ x && x ≤ sec42_0175a_expiry i

/-- Age in whole years on a date.

**A choice:** a person is `n` years of age on the `n`th anniversary of birth
(not on the day before). -/
def ageOn (birth x : Day) : Nat :=
  x.ymd.1 - birth.ymd.1 -
    (if x.ymd.2.1 < birth.ymd.2.1 || (x.ymd.2.1 == birth.ymd.2.1 && x.ymd.2.2 < birth.ymd.2.2)
     then 1 else 0)

/-- § 42.0175(b): "A license issued under Section 42.012(b) ... to a person who is
16 years of age at the time the license is issued, but reaches the age of 17
during the term of the license, is valid for the entire term". True when (b)
applies: issued under § 42.012(b), 16 at issuance, and 17 on or before the last
day of the term (`sec42_0175a_expiry`). -/
def sec42_0175b (birth : Day) (i : Issue) (issuedUnder42012b : Bool) : Bool :=
  issuedUnder42012b && ageOn birth i.on == 16 && 17 ≤ ageOn birth (sec42_0175a_expiry i)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. §§ 42.0121, 42.002, 42.022, 46.002 and 46.007
were read for context (lifetime hunting fee, exemptions, the § 42.022 license
year, fishing license terms) and are not modelled. -/
def cites : List (Code × String) :=
  [(.PW, "42.012"), (.PW, "42.0175"), (.PW, "46.004"), (.PW, "42.001"), (.PW, "46.0011"),
   (.PW, "42.0121"), (.PW, "42.002"), (.PW, "42.022"), (.PW, "46.002"), (.PW, "46.007"),
   (.PW, "1.002"), (.GV, "311.026"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Fees and floors -/

/-- Outside every waiver class, the fee is never below the statutory floor. -/
theorem fee_at_least_floor (l : License) (p : Person) (c : Cents) (act : Discretion)
    (hm : mandatory l p = false) (hd : discretionary l p = false) :
    floor l ≤ fee l p c act := by
  simp only [fee, hm, hd, Bool.false_eq_true, ite_false]
  cases l <;> simp only [statutoryFee, floor, sec42_012a, sec46_004a, sec46_004d,
    sec46_004e, Cents] <;> omega

/-- Outside every waiver class, the fee is never below the commission's amount. -/
theorem fee_at_least_commission (l : License) (p : Person) (c : Cents) (act : Discretion)
    (hm : mandatory l p = false) (hd : discretionary l p = false) :
    c ≤ fee l p c act := by
  simp only [fee, hm, hd, Bool.false_eq_true, ite_false]
  cases l <;> simp only [statutoryFee, sec42_012a, sec46_004a, sec46_004d,
    sec46_004e, Cents] <;> omega

/-- A higher commission amount never lowers anyone's fee, whatever the commission
does for the discretionary classes. -/
theorem fee_monotone (l : License) (p : Person) (act : Discretion) (c c' : Nat)
    (h : c ≤ c') : fee l p c act ≤ fee l p c' act := by
  unfold fee
  split
  · exact Nat.le_refl _
  · split
    · cases act <;> cases l <;>
        simp only [statutoryFee, sec42_012a, sec46_004a, sec46_004d, sec46_004e,
          Cents] <;> omega
    · cases l <;> simp only [statutoryFee, sec42_012a, sec46_004a, sec46_004d, sec46_004e,
        Cents] <;> omega

-- With no commission amount, each fee is its floor: $8, $8, $300, $15.
example :
    statutoryFee .residentHunting 0 = 8_00 ∧ statutoryFee .residentFishing 0 = 8_00 ∧
    statutoryFee .lifetimeResidentFishing 0 = 300_00 ∧ statutoryFee .nonresidentFishing 0 = 15_00 := by
  decide

/-- Under the choice recorded on `fee` (not a consequence of the text alone), the
floor of § 42.012(a) gives way to (b): a resident child's fee may be set below $8. -/
theorem floor_yields_to_b :
    ∃ (p : Person) (act : Discretion), fee .residentHunting p 0 act < floor .residentHunting :=
  ⟨{ age := 10 }, .lower 2_00, by decide⟩

/-! ### Mandatory waivers -/

/-- Mandatory waivers dominate: a person in a mandatory class pays nothing,
whatever amount the commission sets and whatever it does for discretionary
classes the person is also in. -/
theorem mandatory_dominates (l : License) (p : Person) (h : mandatory l p = true) :
    ∀ (c : Cents) (act : Discretion), fee l p c act = 0 := by
  intro c act
  simp [fee, h]

/-- The disability-rating test is exact at 50 percent: for a compensated veteran
with a service connected disability and the use of both lower extremities, the
veteran qualifies exactly when the rating is 50 or more. -/
theorem veteran_exact_at_50 (r : Nat) :
    sec42_012c { serviceConnectedDisability := true, receivingCompensation := true,
                 disabilityRating := r } = decide (50 ≤ r) := by
  simp [sec42_012c]

example : sec42_012c
    { serviceConnectedDisability := true, receivingCompensation := true,
      disabilityRating := 49 } = false := by decide

/-- Loss of the use of a lower extremity qualifies with no rating at all; a
100 percent rating does not qualify without compensation from the United States. -/
theorem veteran_prongs :
    sec42_012c { serviceConnectedDisability := true, receivingCompensation := true,
                 lostUseOfLowerExtremity := true } = true ∧
    sec42_012c { serviceConnectedDisability := true, receivingCompensation := false,
                 disabilityRating := 100 } = false := by decide

/-- **The reach of the compensation clause matters.** A veteran who has lost the
use of a lower extremity but receives no compensation qualifies under one
reading of § 42.012(c) and not the other; with a 50 percent rating and no
compensation the readings agree. -/
theorem compensation_reach_matters :
    let v : Person := { serviceConnectedDisability := true, lostUseOfLowerExtremity := true,
                        receivingCompensation := false }
    sec42_012c v = false ∧ sec42_012c_ratingOnly v = true ∧
    sec42_012c { v with lostUseOfLowerExtremity := false, disabilityRating := 50 } =
      sec42_012c_ratingOnly { v with lostUseOfLowerExtremity := false, disabilityRating := 50 } := by
  decide

/-- The mandatory waiver of § 42.012(b) relieves only the fee. A 40-year-old
qualified veteran pays nothing, but nothing the commission does under
§ 42.012(b) lifts the license requirement; a 10-year-old can be relieved of the
requirement itself. The requirement may still be lifted by another provision
(e.g. § 42.002(d) for a resident veteran acting under § 11.208), not modelled. -/
theorem mandatory_waiver_is_fee_only :
    let vet : Person := { age := 40, serviceConnectedDisability := true,
                          receivingCompensation := true, disabilityRating := 70 }
    (∀ act, fee .residentHunting vet 0 act = 0 ∧ licenseRequired .residentHunting vet act = true) ∧
    licenseRequired .residentHunting { age := 10 } .waiveRequirement = false := by
  refine ⟨fun act => ?_, by decide⟩
  cases act <;> simp [fee, licenseRequired, mandatory, sec42_012b_shall, sec42_012c,
    discretionary, sec42_012b_may]

/-- A member of the United States forces on active duty is always waived for the
resident hunting and resident fishing licenses, however briefly the member has
lived in Texas: §§ 42.001(1)(B) and 46.0011(1)(B) make the member a resident
(under the choice recorded on `sec42_001_1`). -/
theorem us_active_duty_always_waived (p : Person) (h : p.activeDuty = some .usMilitary) :
    mandatory .residentHunting p = true ∧ mandatory .residentFishing p = true := by
  simp [mandatory, sec42_012b_shall, sec46_004c, sec42_001_1, sec46_0011_1, h]

/-- A Texas State Guard member on active duty is not made a resident by
§ 42.001(1) or § 46.0011(1); without six months' residence (or another prong) the
mandatory waiver does not reach the member. Here the member moved to Texas on
June 1, 2025 and applies on September 1, 2025; a year later the waiver applies. -/
theorem state_guard_needs_residence :
    let newcomer : Person := { activeDuty := some .texasStateGuard,
                               residedSince := some (date 2025 6 1), applied := date 2025 9 1 }
    mandatory .residentHunting newcomer = false ∧ mandatory .residentFishing newcomer = false ∧
    mandatory .residentHunting { newcomer with applied := date 2026 9 1 } = true := by
  decide

/-- "More than six months": residence begun March 1, 2025 is six months old on
September 1 and more than six months old on September 2. Begun August 31, the
six months end on the last day of February (Government Code § 311.014(c)). One
who does not reside here is not a resident under (A). -/
example :
    residedMoreThanSixMonths { residedSince := some (date 2025 3 1), applied := date 2025 9 1 } = false ∧
    residedMoreThanSixMonths { residedSince := some (date 2025 3 1), applied := date 2025 9 2 } = true ∧
    residedMoreThanSixMonths { residedSince := some (date 2025 8 31), applied := date 2026 2 28 } = false ∧
    residedMoreThanSixMonths { residedSince := some (date 2025 8 31), applied := date 2026 3 1 } = true ∧
    residedMoreThanSixMonths { residedSince := none } = false := by decide

/-- § 42.001(1)(D) and (E) each need every element: a terminally ill individual
in a charitable event is a resident for hunting only "if approved by the
director", and a Kickapoo member only with the documentation. Neither is a
resident for fishing. -/
example :
    let p : Person := { residedSince := none, terminallyIll := true, inCharitableNonprofitEvent := true }
    let k : Person := { residedSince := none, kickapooMember := true }
    sec42_001_1 p = false ∧ sec42_001_1 { p with directorApproved := true } = true ∧
    sec46_0011_1 { p with directorApproved := true } = false ∧
    sec42_001_1 k = false ∧ sec42_001_1 { k with hasBiaSanctionedDocumentation := true } = true ∧
    sec46_0011_1 { k with hasBiaSanctionedDocumentation := true } = false := by decide

/-- § 46.004(c)'s veteran clause has no residence condition: a nonresident
qualified veteran pays no nonresident fishing fee (under the choice recorded on
`discretionary` that (c) reaches (e)). A nonresident on active duty in the Texas
State Guard does pay it. -/
theorem nonresident_veteran_fishing :
    fee .nonresidentFishing
      { residedSince := none, serviceConnectedDisability := true,
        receivingCompensation := true, disabilityRating := 50 } 0 .none = 0 ∧
    fee .nonresidentFishing
      { residedSince := none, activeDuty := some .texasStateGuard } 0 .none
      = 15_00 := by
  decide

/-! ### Discretionary classes -/

/-- For an otherwise ordinary resident, the hunting discretion reaches exactly
those under 17 or 65 and over: no gap at 17 or at 65. -/
theorem hunting_age_band (a : Nat) :
    discretionary .residentHunting { age := a } = true ↔ (a < 17 ∨ 65 ≤ a) := by
  have h : plusMonths (date 2000 1 1) 6 < date 2025 9 1 := by decide
  simp [discretionary, sec42_012b_may, sec42_001_1, residedMoreThanSixMonths, h]

/-- The two discretionary lists differ. A blind resident or a resident commercial
fisherman, aged 30, may be relieved for fishing but not for hunting; a resident
in a department event may be relieved for hunting but not under § 46.004(b). -/
theorem hunting_and_fishing_classes_differ :
    discretionary .residentFishing { blind := true } = true ∧
    discretionary .residentHunting { blind := true } = false ∧
    discretionary .residentFishing { commercialFisherman := true } = true ∧
    discretionary .residentHunting { commercialFisherman := true } = false ∧
    discretionary .residentHunting { inDepartmentEvent := true } = true ∧
    discretionary .residentFishing { inDepartmentEvent := true } = false := by
  decide

/-- Age reaches nonresidents under § 46.004(b)(3)–(4); blindness does not. -/
theorem nonresident_age_not_blindness :
    discretionary .nonresidentFishing { age := 10, residedSince := none } = true ∧
    discretionary .nonresidentFishing { blind := true, residedSince := none } = false := by
  decide

/-- **Where the waivers reach matters.** If § 46.004(c) also reached the lifetime
fee of (d), a qualified veteran would pay $0 for it rather than $300. -/
theorem lifetime_reach_matters :
    ∃ p : Person, fee .lifetimeResidentFishing p 0 .none = 300_00 ∧ lifetimeFeeIfCReachesD p 0 = 0 :=
  ⟨{ serviceConnectedDisability := true, receivingCompensation := true, disabilityRating := 60 },
   by decide⟩

/-! ### The license year -/

/-- The expiry is August 31 of `expiryYear`, read off the day of issuance. -/
theorem expiry_is_august_31 (i : Issue) :
    sec42_0175a_expiry i = date (expiryYear i.on.ymd.1 i.on.ymd.2.1 i.forComingYear) 8 31 := rfl

/-- A license is never issued after its own expiry. -/
theorem issued_before_expiry (i : Issue) : i.on ≤ sec42_0175a_expiry i := by
  obtain ⟨hv, hn, hx⟩ := Date.ofDay_spec i.on
  have hv' := (Date.valid_iff _).1 hv
  have hd := (daysInMonth_bounds (Date.ofDay i.on).year (Date.ofDay i.on).month).2
  let e : Date := ⟨expiryYear i.on.ymd.1 i.on.ymd.2.1 i.forComingYear, 8, 31⟩
  have he : e.valid = true := by simp [e, Date.valid, daysInMonth]
  have key : (Date.ofDay i.on).toDay ≤ e.toDay :=
    (Date.toDay_le_iff hv he hn (Or.inr (by simp [e]))).2 <| by
      rw [Date.le_iff]
      simp only [e, expiryYear, Date.ofDay] at hv' hd ⊢
      split <;> simp_all <;> omega
  rw [hx] at key
  exact key

-- The same on dated licenses: issued August 31, 2025 (its last day), September 1,
-- 2025, and August 15, 2025 for the coming year.
example :
    date 2025 8 31 ≤ sec42_0175a_expiry { on := date 2025 8 31 } ∧
    sec42_0175a_expiry { on := date 2025 8 31 } = date 2025 8 31 ∧
    sec42_0175a_expiry { on := date 2025 9 1 } = date 2026 8 31 ∧
    sec42_0175a_expiry { on := date 2025 8 15, forComingYear := true } = date 2026 8 31 := by
  decide

/-- "Without regard to the date on which a license is acquired": a license
bought in the September of year `Y` and one bought (not for the coming year) in
the August of `Y + 1` belong to the same yearly period and expire together. -/
theorem same_period_same_expiry (i j : Issue) (Y : Nat)
    (hi : i.on.ymd.1 = Y ∧ 9 ≤ i.on.ymd.2.1)
    (hj : j.on.ymd.1 = Y + 1 ∧ j.on.ymd.2.1 < 9 ∧ j.forComingYear = false) :
    sec42_0175a_expiry i = sec42_0175a_expiry j := by
  obtain ⟨hy, hm⟩ := hi
  obtain ⟨hy', hm', hf⟩ := hj
  have h2 : ¬ 9 ≤ j.on.ymd.2.1 := by omega
  simp [sec42_0175a_expiry, expiryYear, hm, h2, hf, hy, hy']

/-- A license issued on August 15, 2025 for the coming period is valid on that
day and through August 31, 2026: its term is longer than a year. -/
example : validOn { on := date 2025 8 15, forComingYear := true } (date 2025 8 15) = true ∧
    validOn { on := date 2025 8 15, forComingYear := true } (date 2026 8 31) = true ∧
    validOn { on := date 2025 8 15, forComingYear := true } (date 2026 9 1) = false := by decide

/-- § 42.0175(b) covers a 16-year-old: born August 14, 2009, issued a youth
license August 15, 2025. -/
example : sec42_0175b (date 2009 8 14) { on := date 2025 8 15, forComingYear := true } true = true := by
  decide

/-- § 42.0175(b) needs the holder to reach 17 within the term: born September 10,
2008, issued a youth license September 12, 2024, the holder is 16 at issuance
and still 16 on August 31, 2025, when the license expires. -/
example : sec42_0175b (date 2008 9 10) { on := date 2024 9 12 } true = false := by
  decide

/-- **§ 42.0175(b) stops at 16, but the early-issue rule lets a 15-year-old reach
17 within the term.** Born August 17, 2009 and issued a license on August 15,
2025 for the coming period, the holder is 15 at issuance (under either way of
reckoning age, see `CaseLaw.ageReckoning`) and 17 on August 17, 2026, a day on
which (a) makes the license valid; (b) does not speak to this holder. In this
model validity (`validOn`) does not depend on age at all, so "(a) keeps it
valid" is partly by construction: nothing in these sections says a § 42.012(b)
license ends at 17, and what (b) protects 16-year-olds against is not found here. -/
theorem fifteen_reaches_17_outside_b :
    ∃ (birth : Day) (i : Issue) (x : Day),
      ageOn birth i.on = 15 ∧ validOn i x = true ∧ ageOn birth x = 17 ∧
      sec42_0175b birth i true = false :=
  ⟨date 2009 8 17, { on := date 2025 8 15, forComingYear := true }, date 2026 8 17, by decide⟩

/-! ### Worked cases -/

-- A 30-year-old resident; the commission sets $25 for hunting: $25.
example : fee .residentHunting {} 25_00 .none = 25_00 := by decide
-- A 70-year-old resident for whom the commission sets $7 fishing: $7.
example : fee .residentFishing { age := 70 } 30_00 (.lower 7_00) = 7_00 := by decide
-- A 70-year-old qualified veteran: $0, whatever the commission chose for seniors.
example : fee .residentFishing
    { age := 70, serviceConnectedDisability := true,
      receivingCompensation := true, lostUseOfLowerExtremity := true } 30_00 (.lower 7_00) = 0 := by
  decide
-- A 30-year-old nonresident, commission silent: $15.
example : fee .nonresidentFishing { residedSince := none } 0 .none = 15_00 := by decide

/-! ### Questions for case law

Each answer above that needed a choice. Proved by `sorry` on purpose: see
`OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `fee`, `floor_yields_to_b`. -/
def lowerFeeBelowFloor : OpenQuestion where
  sections := [(.PW, "42.012"), (.PW, "46.004")]
  question := "May a 'lower fee' set under § 42.012(b) or § 46.004(b) fall below the $8 \
    that § 42.012(a) and § 46.004(a) make the fee 'whichever amount is more'?"
  assumed := "Yes: (b) is the narrower provision and its 'waive the fee' already reaches $0, \
    so its 'lower fee' is read as unbounded by the (a) floor (`fee`). Gov't Code § 311.026(a) \
    would also allow a bounded reading ($8 at most up to the commission's amount)."

/-- `discretionary`, `mandatory`, `nonresident_veteran_fishing`, `lifetime_reach_matters`. -/
def fishingWaiverReach : OpenQuestion where
  sections := [(.PW, "46.004")]
  question := "Which fees does 'the fee' in § 46.004(b) and (c) mean: the resident fee of (a), \
    the nonresident fee of (e), the lifetime fee of (d), the collection and issuance fees of (f)? \
    In particular, does (c) waive the nonresident fee for a nonresident qualified veteran, and \
    the lifetime fee?"
  assumed := "The annual fees of (a) and (e), including for a nonresident qualified veteran; \
    not (d) or (f) (`discretionary`, `mandatory`)."

/-- `sec42_001_1`, `sec46_0011_1`, `us_active_duty_always_waived`. -/
def militaryForcesMeaning : OpenQuestion where
  sections := [(.PW, "42.012"), (.PW, "46.004"), (.PW, "42.001"), (.PW, "46.0011")]
  question := "Are 'the United States military forces' of §§ 42.012(b) and 46.004(c) the same \
    persons as 'the United States armed forces' of §§ 42.001(1)(B) and 46.0011(1)(B)?"
  assumed := "Yes; both are `Force.usMilitary` (`sec42_001_1`, `sec46_0011_1`)."

/-- `sec42_012c`, `sec42_012b_shall`, `sec46_004c`, `compensation_reach_matters`. -/
def compensationReach : OpenQuestion where
  sections := [(.PW, "42.012"), (.PW, "46.004")]
  question := "In § 42.012(c), does 'and who is receiving compensation from the United States \
    for the disability' govern both the loss-of-use-of-a-lower-extremity prong and the \
    50-percent-rating prong, or only the rating prong it follows?"
  assumed := "Both prongs: a veteran who lost the use of a lower extremity must also be \
    receiving compensation (`sec42_012c`)."

/-- `ageOn`, `sec42_0175b`; ages in §§ 42.012(b) and 46.004(b). -/
def ageReckoning : OpenQuestion where
  sections := [(.PW, "42.0175"), (.PW, "42.012"), (.PW, "46.004")]
  question := "On what day does a person become 16, 17 or 65 for §§ 42.012(b), 42.0175(b) \
    and 46.004(b): on the birthday or on the day before?"
  assumed := "On the birthday (`ageOn`)."

/-- `residedMoreThanSixMonths`. -/
def sixMonthsResidence : OpenQuestion where
  sections := [(.PW, "42.001"), (.PW, "46.0011"), (.GV, "311.014")]
  question := "How are the 'more than six months immediately before applying' of \
    §§ 42.001(1)(A) and 46.0011(1)(A) counted: forward from the day residence began, as \
    Gov't Code § 311.014(c) counts months, or back from the day of applying? The two differ \
    around the ends of months."
  assumed := "Forward from the day residence began; the individual is a resident when \
    applying after the day the six months end (`residedMoreThanSixMonths`)."

theorem lowerFeeBelowFloor_settled : Settled lowerFeeBelowFloor := sorry
theorem fishingWaiverReach_settled : Settled fishingWaiverReach := sorry
theorem militaryForcesMeaning_settled : Settled militaryForcesMeaning := sorry
theorem compensationReach_settled : Settled compensationReach := sorry
theorem ageReckoning_settled : Settled ageReckoning := sorry
theorem sixMonthsResidence_settled : Settled sixMonthsResidence := sorry

end CaseLaw

end TxLaw.Rules.PW.HuntingFishingLicenseFees
