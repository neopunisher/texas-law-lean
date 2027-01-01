import TxLaw.Rules.Core

/-!
# Tax Code §§ 156.051, 156.052, 156.101, 156.103: the state hotel occupancy tax

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

Modelled: who is taxed and the $15-a-day threshold, § 156.051(a); what the
price of a room leaves out, § 156.051(b); the six percent rate, § 156.052; the
permanent-resident exception, § 156.101; and the government exceptions,
§ 156.103(a)–(d), with higher education carved out of (b) by (b) and (e).
Whether the building is a "hotel" (§ 156.001) and whether the payer is an
organization exempt under § 156.102 are taken as given (`isHotel`, `exempt102`).

Money is in cents. Tax is in **hundredths of a cent**, so six percent of any
whole number of cents is exact: six percent of `p` cents is `6 * p` hundredths
of a cent. No rounding rule appears in these sections, and none is modelled.

Things the text leaves open are stated, not settled quietly: whether the $15
threshold of § 156.051(a) is measured by the "price" of (b)
(`threshold_reading_matters`); and whether § 156.101 reaches a person whose
right to the room comes to 30 consecutive days only by extension (`s101`,
`extended_stay_exempt`). Both are recorded under `CaseLaw` at the end.

A state employee with a special reimbursement provision but no photo
identification is not a gap: (d)'s relief needs the identification, so the
general charge of § 156.051(a) applies and no subsection of § 156.103 grants a
refund (`special_provision_without_id_pays`).

Not modelled: rooms whose daily price varies, or that are priced by the week or
month (§ 156.051(a) speaks of a cost "each day"); what "interruption of
payment" means in § 156.101, beyond a yes/no fact; who "has the right" to the
room when one person pays for another's stay; the exemption certificate of
§ 156.104; the refund procedure of § 156.154 beyond who is entitled; collection
and reporting (§§ 156.053, 156.151 and following); local hotel taxes (Chapters
351 and 352). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.HotelOccupancyTax

/-! ## 1. Types -/

/-- A state officer or employee who pays for a room, § 156.103(c)–(d). -/
structure StateEmployee where
  /-- Is an officer or employee "of a state governmental entity described by
  Subsection (b)": the state or a state agency, institution, board or
  commission other than an institution of higher education. `false` for an
  employee of an institution of higher education. (c), (d) -/
  ofEntityInB : Bool := true
  /-- "is entitled to reimbursement for the cost of lodging". (c) -/
  lodgingReimbursable : Bool := true
  /-- "a special provision or exception to the general rate of reimbursement
  under the General Appropriations Act" applies to the person. (c), (d) -/
  specialProvision : Bool := false
  /-- "is provided with photo identification verifying the identity and exempt
  status of the person". (d) -/
  photoId : Bool := false
  deriving DecidableEq, Repr

/-- Who pays for the room, as § 156.103 sorts payers. -/
inductive Payer where
  /-- Anyone § 156.103 does not name. -/
  | other
  /-- "the United States". (a)(1) -/
  | unitedStates
  /-- "a governmental entity of the United States". (a)(2) -/
  | federalEntity
  /-- "an officer or employee of a governmental entity of the United States";
  the flag is whether the person is "traveling on or otherwise engaged in the
  course of official duties for the governmental entity". (a)(3) -/
  | federalEmployee (onOfficialDuty : Bool)
  /-- "This state, or an agency, institution, board, or commission of this
  state other than an institution of higher education". (b) -/
  | stateEntity
  /-- An institution of higher education as defined by Education Code
  § 61.003, which (b) leaves out. (b), (e) -/
  | higherEd
  /-- A state officer or employee. (c), (d) -/
  | stateEmployee (e : StateEmployee)
  deriving DecidableEq, Repr

/-- What § 156.103 does to a payer. -/
inductive Treatment where
  /-- "This chapter does not impose a tax on" the payer. (a) -/
  | notTaxed
  /-- Taxed, with no refund under § 156.103. -/
  | taxed
  /-- "shall pay the tax ... and is entitled to a refund". (b), (c) -/
  | taxedWithRefund
  /-- "is not required to pay the tax and is not entitled to a refund". (d) -/
  | notRequiredToPay
  deriving DecidableEq, Repr

/-- One stay in one room. -/
structure Stay where
  /-- The building is a "hotel" as defined by § 156.001. -/
  isHotel : Bool := true
  /-- What is charged each day for the room, including "services related to
  cleaning and readying the room for use or possession", in cents. § 156.051(a)–(b) -/
  roomPerDay : Nat
  /-- What is charged each day for "food served by the hotel", in cents. § 156.051(b) -/
  foodPerDay : Nat := 0
  /-- What is charged each day for other "personal services performed by the
  hotel for the person", in cents. § 156.051(b) -/
  servicesPerDay : Nat := 0
  /-- Consecutive days the person "has the right to use or possess" the room,
  counted over the right as it actually ran. §§ 156.052, 156.101 -/
  days : Nat := 1
  /-- There was an "interruption of payment for the period". § 156.101 -/
  paymentInterrupted : Bool := false
  /-- Who pays. § 156.103 -/
  payer : Payer := .other
  /-- The payer is exempt under § 156.102 (religious, charitable or
  educational organization). Taken as given; not modelled. -/
  exempt102 : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 156.051(b): "The price of a room in a hotel does not include the cost of
food served by the hotel and the cost of personal services ... except for
those services related to cleaning and readying the room". The price per day
is the room charge alone, cleaning included. -/
def b (s : Stay) : Nat := s.roomPerDay

/-- Everything the hotel charges each day: room, food and other services. -/
def billedPerDay (s : Stay) : Nat := s.roomPerDay + s.foodPerDay + s.servicesPerDay

/-- § 156.051(a): a tax is imposed on a person who pays for "a room or space in
a hotel costing $15 or more each day".

**A choice:** "costing" is measured by the price as (b) limits it, so food and
non-cleaning services do not count toward the $15. (b) sits in § 156.051
itself, right after (a), and most naturally qualifies (a)'s "costing";
§ 156.052 computes the tax on the "price", and § 156.053 on "the amount paid
for a room". The other reading (`aBilled`) is kept because (a) says "costing",
not "price". See
`threshold_reading_matters` and `CaseLaw.thresholdUsesPrice`. -/
def a (s : Stay) : Bool := s.isHotel && 15_00 ≤ b s

/-- The other reading of (a): the $15 is measured by everything billed each day. -/
def aBilled (s : Stay) : Bool := s.isHotel && 15_00 ≤ billedPerDay s

/-- § 156.101: no tax on "a person who has the right to use or possess a room
in a hotel for at least 30 consecutive days, so long as there is no
interruption of payment for the period".

**A choice:** the whole stay is exempt once the right, as it actually ran,
reaches 30 consecutive days, even if it got there by extension. The text does
not say when the right must be held. See `CaseLaw.thirtyDaysByExtension`. -/
def s101 (s : Stay) : Bool := 30 ≤ s.days && !s.paymentInterrupted

/-- § 156.103(a)(1)–(3): the United States, its entities, and their officers
and employees "when traveling on or otherwise engaged in the course of
official duties". -/
def a103 : Payer → Bool
  | .unitedStates => true
  | .federalEntity => true
  | .federalEmployee onDuty => onDuty
  | _ => false

/-- § 156.103(b): the state or a state agency, institution, board or commission
"other than an institution of higher education shall pay the tax ... and is
entitled to a refund". -/
def b103 : Payer → Bool
  | .stateEntity => true
  | _ => false

/-- § 156.103(c): an officer or employee of a (b) entity "who is entitled to
reimbursement for the cost of lodging and for whom a special provision or
exception ... is not applicable shall pay the tax"; the entity gets the refund. -/
def c103 (e : StateEmployee) : Bool :=
  e.ofEntityInB && e.lodgingReimbursable && !e.specialProvision

/-- § 156.103(d): an officer or employee of a (b) entity "for whom a special
provision or exception ... applies and who is provided with photo
identification" is "not required to pay the tax and is not entitled to a
refund". (d) does not ask whether lodging is reimbursable. -/
def d103 (e : StateEmployee) : Bool :=
  e.ofEntityInB && e.specialProvision && e.photoId

/-- What § 156.103 does to a payer. A payer that (a) and (d) do not take out
is taxed under § 156.051(a); a refund is owed only where (b) or (c) grants one,
since § 156.154(a) refunds only to an entity "entitled under Section 156.103". -/
def treatment (p : Payer) : Treatment :=
  if a103 p then .notTaxed
  else if b103 p then .taxedWithRefund
  else match p with
    | .stateEmployee e =>
        if c103 e then .taxedWithRefund
        else if d103 e then .notRequiredToPay
        else .taxed
    | _ => .taxed

/-- Must the payer pay the tax? Yes when § 156.051(a) reaches the stay and none
of §§ 156.101, 156.102, 156.103(a) or (d) takes it out. -/
def payable (s : Stay) : Bool :=
  a s && !s101 s && !s.exempt102 &&
    (treatment s.payer == .taxed || treatment s.payer == .taxedWithRefund)

/-- § 156.052: "six percent of the price paid for a room in a hotel", in
hundredths of a cent, over the whole stay. -/
def taxDue (s : Stay) : Nat := if payable s then 6 * (b s * s.days) else 0

/-- The refund § 156.103(b)–(c) entitles a state entity to (through § 156.154):
the whole tax paid. -/
def refundDue (s : Stay) : Nat :=
  if treatment s.payer == .taxedWithRefund then taxDue s else 0

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "156.001"), (.TX, "156.051"), (.TX, "156.052"), (.TX, "156.053"),
   (.TX, "156.101"), (.TX, "156.102"), (.TX, "156.103"), (.TX, "156.104"),
   (.TX, "156.154")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The threshold and the rate -/

/-- Below $15 a day there is no tax, whoever pays and however long the stay. -/
theorem below_threshold_untaxed (s : Stay) (h : s.roomPerDay < 15_00) : taxDue s = 0 := by
  have hn : ¬ (15_00 ≤ s.roomPerDay) := by omega
  have : a s = false := by simp [a, b, hn]
  simp [taxDue, payable, this]

/-- **The threshold is a cliff.** Any stay that bears tax at all bears at least
90 cents a day (six percent of $15): there is no taxable day with less. -/
theorem taxed_day_bears_at_least_90_cents (s : Stay) (h : taxDue s ≠ 0) :
    9_000 * s.days ≤ taxDue s := by
  unfold taxDue at *
  split
  · rename_i hp
    have h15 : 15_00 ≤ s.roomPerDay := by
      cases ha : a s <;> simp [payable, ha] at hp
      simp [a, b] at ha
      exact of_decide_eq_true ha.2
    simp only [b]
    have := Nat.mul_le_mul_right s.days h15
    omega
  · simp_all

/-- Tax never falls as the room price rises, other facts held fixed. -/
theorem taxDue_monotone (s : Stay) (r₁ r₂ : Nat) (h : r₁ ≤ r₂) :
    taxDue { s with roomPerDay := r₁ } ≤ taxDue { s with roomPerDay := r₂ } := by
  have hm : r₁ * s.days ≤ r₂ * s.days := Nat.mul_le_mul_right _ h
  have key : payable { s with roomPerDay := r₁ } = true →
      payable { s with roomPerDay := r₂ } = true := by
    simp only [payable, a, b, Bool.and_eq_true]
    intro ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩
    have h2' := of_decide_eq_true h2
    exact ⟨⟨⟨⟨h1, decide_eq_true (by omega)⟩, h3⟩, h4⟩, h5⟩
  unfold taxDue
  by_cases p1 : payable { s with roomPerDay := r₁ } = true
  · simp only [p1, key p1, ite_true, b]
    omega
  · simp [p1]

/-- **(a) and (b) together leave a question.** A $12 room with a $5 breakfast
on the bill: $17 is billed each day, but the "price" of the room under (b) is
$12. Measured by the (b) price the stay is below the threshold; measured by
the bill it is above. -/
theorem threshold_reading_matters :
    ∃ s : Stay, a s = false ∧ aBilled s = true :=
  ⟨{ roomPerDay := 12_00, foodPerDay := 5_00 }, by decide⟩

/-! ### Permanent residents, § 156.101 -/

/-- Thirty consecutive days is the line: 29 days are taxed, 30 are not. -/
theorem thirty_day_line :
    taxDue { roomPerDay := 100_00, days := 29 } = 6 * (100_00 * 29) ∧
    taxDue { roomPerDay := 100_00, days := 30 } = 0 := by
  constructor <;> rfl

/-- **The 30 days are not enough alone.** A 45-day stay is exempt only "so long
as there is no interruption of payment for the period"; with an interruption,
every day is taxed. -/
theorem interruption_defeats_exemption :
    taxDue { roomPerDay := 100_00, days := 45 } = 0 ∧
    taxDue { roomPerDay := 100_00, days := 45, paymentInterrupted := true }
      = 6 * (100_00 * 45) := by
  constructor <;> rfl

/-- The permanent-resident exception reaches every room price and every payer:
whoever holds the right for 30 days without a break in payment owes nothing. -/
theorem permanent_resident_owes_nothing (s : Stay) (h₁ : 30 ≤ s.days)
    (h₂ : s.paymentInterrupted = false) : taxDue s = 0 := by
  have : s101 s = true := by simp [s101, h₂]; omega
  simp [taxDue, payable, this]

/-- **A choice, shown at work** (`CaseLaw.thirtyDaysByExtension`): `days` counts
the right as it actually ran. A guest who booked 20 nights and extended by 10,
paying throughout, has a right that ran 30 consecutive days, and under `s101`
owes nothing for any of them; had the right stopped at 29 days, all 29 would be
taxed. -/
theorem extended_stay_exempt :
    taxDue { roomPerDay := 100_00, days := 20 + 10 } = 0 ∧
    taxDue { roomPerDay := 100_00, days := 20 + 9 } = 6 * (100_00 * 29) := by
  constructor <;> rfl

/-! ### Federal and state government, § 156.103 -/

/-- **Federal versus state.** For the same taxable room, a federal entity owes
nothing (a)(2), while a state agency pays the full six percent (b) and is then
owed it all back. Both end at zero; only the state pays first. -/
theorem federal_exempt_state_refunded (s : Stay) (h : payable { s with payer := .stateEntity } = true) :
    taxDue { s with payer := .federalEntity } = 0 ∧
    refundDue { s with payer := .federalEntity } = 0 ∧
    taxDue { s with payer := .stateEntity } = 6 * (b s * s.days) ∧
    refundDue { s with payer := .stateEntity } = taxDue { s with payer := .stateEntity } := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [taxDue, payable, treatment, a103]
  · simp [refundDue, treatment, a103]
  · simp [taxDue, h, b]
  · simp [refundDue, treatment, a103, b103]

/-- A federal employee is exempt only on official duty: the same room on a
personal trip is taxed. (a)(3) -/
theorem federal_employee_needs_official_duty :
    taxDue { roomPerDay := 100_00, payer := .federalEmployee true } = 0 ∧
    taxDue { roomPerDay := 100_00, payer := .federalEmployee false } = 6_00_00 := by
  constructor <;> rfl

/-- **Higher education is carved out of (b), not exempted by § 156.103.** An
institution of higher education gets neither the exemption of (a) nor the
refund of (b). § 156.102(b)(2) addresses institutions of higher education by
the same Education Code § 61.003 definition that § 156.103(e) uses, so whether
a university actually pays turns on § 156.102 (`exempt102`), which this file
takes as given and does not model; hence the hypothesis `h102`. -/
theorem higher_ed_gets_no_103_relief (s : Stay) (hp : s.payer = .higherEd)
    (h : a s = true) (h101 : s101 s = false) (h102 : s.exempt102 = false) :
    taxDue s = 6 * (b s * s.days) ∧ refundDue s = 0 := by
  constructor
  · simp [taxDue, payable, h, h101, h102, hp, treatment, a103, b103]
  · simp [refundDue, hp, treatment, a103, b103]

/-- **(d) reaches only employees of (b) entities.** An employee of an
institution of higher education who has a special provision and photo
identification still pays the full tax, and no refund is owed: (c) and (d)
both speak of "a state governmental entity described by Subsection (b)", and
(b) leaves out institutions of higher education. -/
theorem higher_ed_employee_with_id_pays :
    let e : StateEmployee := { ofEntityInB := false, specialProvision := true, photoId := true }
    taxDue { roomPerDay := 100_00, payer := .stateEmployee e } = 6_00_00 ∧
    refundDue { roomPerDay := 100_00, payer := .stateEmployee e } = 0 := by
  constructor <;> rfl

/-- **Without the photo identification, the employee pays.** A state employee
whose reimbursement is under a special provision but who has no photo
identification is outside (d), whose relief needs the identification, and
outside (c), which needs the special provision not to apply. So the general
charge of § 156.051(a) applies, and no subsection of § 156.103 grants a refund
(§ 156.154(a) refunds only an entity "entitled under Section 156.103"). -/
theorem special_provision_without_id_pays :
    let e : StateEmployee := { specialProvision := true, photoId := false }
    c103 e = false ∧ d103 e = false ∧
    taxDue { roomPerDay := 100_00, payer := .stateEmployee e } = 6_00_00 ∧
    refundDue { roomPerDay := 100_00, payer := .stateEmployee e } = 0 := by
  refine ⟨rfl, rfl, rfl, rfl⟩

/-- The employee of `special_provision_without_id_pays`, now with photo identification. -/
def dEmployee : StateEmployee := { specialProvision := true, photoId := true }

/-- With the photo identification the same employee pays nothing and no refund
is owed: (d) "not required to pay the tax and is not entitled to a refund". -/
theorem d_employee_pays_nothing :
    taxDue { roomPerDay := 100_00, payer := .stateEmployee dEmployee } = 0 ∧
    refundDue { roomPerDay := 100_00, payer := .stateEmployee dEmployee } = 0 := by
  constructor <;> rfl

/-! ### Worked cases -/

-- $14.99 a night: no tax. $15.00 a night: 90 cents (9,000 hundredths of a cent).
example : taxDue { roomPerDay := 14_99 } = 0 := rfl
example : taxDue { roomPerDay := 15_00 } = 9_000 := rfl
-- Three nights at $120, with $20 of room service a night: tax on $360 only, $21.60.
example : taxDue { roomPerDay := 120_00, foodPerDay := 20_00, days := 3 } = 21_60_00 := rfl
-- A state agency, same three nights: pays $21.60, owed $21.60 back.
example : refundDue { roomPerDay := 120_00, days := 3, payer := .stateEntity } = 21_60_00 := rfl
-- A state employee under (c), reimbursed at the general rate: pays; agency is refunded.
example : refundDue { roomPerDay := 120_00, payer := .stateEmployee {} } = 7_20_00 := rfl

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `a`, `threshold_reading_matters`, and through them every result on taxable stays. -/
def thresholdUsesPrice : OpenQuestion where
  sections := [(.TX, "156.051"), (.TX, "156.052")]
  question := "Is a room 'costing $15 or more each day' under § 156.051(a) measured by the \
    price as § 156.051(b) limits it (leaving out food and non-cleaning personal services), \
    or by everything the hotel bills each day?"
  assumed := "By the (b) price (`a`), not the whole bill (`aBilled`)."

/-- `s101`, `thirty_day_line`, `permanent_resident_owes_nothing`, `extended_stay_exempt`. -/
def thirtyDaysByExtension : OpenQuestion where
  sections := [(.TX, "156.101")]
  question := "Under § 156.101, when a right to a room reaches 30 consecutive days only by \
    extension, are the days before the 30th exempt, or only stays for which the right to \
    30 days existed from the start?"
  assumed := "The whole stay is exempt once the right, as it actually ran, reaches 30 \
    consecutive days with no interruption of payment (`s101`)."

def thresholdUsesPrice_statute : StatuteAnswer thresholdUsesPrice where
  citation := "Tex. Tax Code § 156.051(a)-(b)"
  code := .TX
  sect := "156.051"
  words := "(b) The price of a room in a hotel does not include the cost of food served by the hotel \
    and the cost of personal services performed by the hotel for the person except for those \
    services related to cleaning"
  holding := "By the (b) price. What a room costs each day is its price, and the same section says that \
    price leaves out food and personal services other than cleaning and readying the room."
  changed := false

theorem thirtyDaysByExtension_settled : Settled thirtyDaysByExtension := sorry

end CaseLaw

end TxLaw.Rules.TX.HotelOccupancyTax
