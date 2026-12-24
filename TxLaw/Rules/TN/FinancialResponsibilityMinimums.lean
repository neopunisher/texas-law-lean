import TxLaw.Rules.Core

/-!
# Transportation Code §§ 601.072, 601.191: the 30/60/25 minimums and the no-insurance fine

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – a liability policy (its limits and its exclusions), the bodily
   injury and property claims from one collision, and the facts § 601.191 asks
   about the driver.
2. **The text, clause by clause** – § 601.072(a-1)(1)–(3) and (b)(1)–(3);
   § 601.007; § 601.051 and § 601.191(a)–(d); § 12.41(3), Penal Code.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents: `30_000_00` is $30,000. Amounts are typed `Nat` rather
than Core's `Cents` (an abbreviation for `Nat`) because `omega` does not
treat `Cents`-typed atoms as natural numbers, and the proofs below rest on it.

What is modelled: whether a policy's limits and exclusions meet § 601.072; what
a policy pays for one collision, with the per-person limit inside the
per-collision limit; whether an operation is an offense under § 601.191(a),
read with the five means of § 601.051 and the government-vehicle and Chapter 643
exemptions of § 601.007; which fines § 601.191(b)–(d) allow.

What the text leaves open is stated rather than settled quietly:
* whether "the first $250 of liability" comes off the loss before the $30,000
  limit applies or off the $30,000 itself (`exclusion_readings_differ`);
* which injured persons' "first $250" make up the $500 of (b)(2) when three or
  more are hurt (`allocation_of_500_matters`);
* (d) lets the court go "less than $175" with no stated floor (`d_has_no_floor`);
* the ranges of (b) and (c) share the endpoint $350 (`ranges_meet_only_at_350`);
* § 601.007(a) removes the chapter from a government vehicle whoever drives it,
  which leaves (b), about employees on the job, nothing to add (`s007b_adds_nothing`).
None is announced as an error; where a definition must choose, it is marked
"A choice".

Not modelled: the rest of Subchapter D (§§ 601.071, 601.073–601.088), entered
as one yes/no fact; combining policies under § 601.079; good-faith settlements
deducted under § 601.073(e); interest and costs (§ 601.076(2)); the exceptions
of § 601.052 beyond a yes/no fact; the evidence, presumption and verification
rules of § 601.053 and § 601.191(e); the defenses of §§ 601.193–601.194;
§ 601.072(c) (the outreach program); what "economically unable to pay" means;
how a payment is divided among persons when the per-collision limit binds.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.FinancialResponsibilityMinimums

/-! ## 1. Types -/

/-- A motor vehicle liability policy's limits and exclusions, in cents. -/
structure Policy where
  /-- Limit "for bodily injury to or death of one person in one collision". § 601.072(a-1)(1) -/
  perPerson : Nat
  /-- Limit for "two or more persons in one collision". § 601.072(a-1)(2) -/
  perCollision : Nat
  /-- Limit for "damage to or destruction of property of others in one collision". § 601.072(a-1)(3) -/
  property : Nat
  /-- The excluded "first" part of liability for one person. § 601.072(b)(1) -/
  exclPerson : Nat := 0
  /-- The excluded "first" part of liability for two or more persons. § 601.072(b)(2) -/
  exclCollision : Nat := 0
  /-- The excluded "first" part of liability for property of others. § 601.072(b)(3) -/
  exclProperty : Nat := 0
  deriving DecidableEq, Repr

/-- The insured's liability from one collision, in cents. -/
structure Collision where
  /-- Liability for bodily injury to or death of each person, one entry per
  person. An entry of $0 is a person to whom the insured is not liable; it is
  not counted among the "persons" of (a-1)(2) and (b)(2) (see `injured`).
  § 601.072(a-1)(1)–(2), (b)(1)–(2) -/
  injuries : List Nat := []
  /-- Liability for damage to or destruction of property of others. § 601.072(a-1)(3), (b)(3) -/
  propertyDamage : Nat := 0
  deriving DecidableEq, Repr

/-- The person charged and the operation, for §§ 601.051 and 601.191. -/
structure Operation where
  /-- The person operates a motor vehicle in this state. § 601.051, § 601.191(a) -/
  operates : Bool := true
  /-- § 601.052 takes the operation outside § 601.051. Not modelled further.
  Not § 601.052(a)(3) (a volunteer fire department's vehicle), which by (b)
  "does not exempt ... a person who is operating" the vehicle, and the person
  charged under § 601.191(a) is always the operator. -/
  exempt : Bool := false
  /-- A liability policy covering the vehicle, if any. § 601.051(1) -/
  policy : Option Policy := none
  /-- The policy meets the rest of Subchapter D (§§ 601.071, 601.073–601.088). § 601.051(1) -/
  policyOtherwiseComplies : Bool := true
  /-- § 601.051(2): a surety bond filed under § 601.121. -/
  suretyBond : Bool := false
  /-- § 601.051(3)–(4): a deposit under § 601.122 or § 601.123. -/
  deposit : Bool := false
  /-- § 601.051(5): self-insurance under § 601.124. -/
  selfInsured : Bool := false
  /-- The vehicle is "owned by the United States, this state, or a political
  subdivision of this state". § 601.007(d) -/
  governmentVehicle : Bool := false
  /-- The operator is "an officer, agent, or employee" of one of those, operating
  "in the course of that person's employment". § 601.007(b) -/
  governmentEmployeeOnDuty : Bool := false
  /-- The vehicle "is subject to Chapter 643" (motor carrier registration). § 601.007(c) -/
  subjectTo643 : Bool := false
  deriving DecidableEq, Repr

/-- What § 601.191(c)–(d) ask about the defendant. -/
structure Defendant where
  /-- "Previously convicted of an offense under this section". § 601.191(c), (d) -/
  priorConviction : Bool := false
  /-- The court determines the person "is economically unable to pay the fine". § 601.191(d) -/
  unableToPay : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 601.072: minimum amounts and exclusions -/

/-- (a-1)(1): "$30,000 for bodily injury to or death of one person in one collision" -/
def a1_1 (p : Policy) : Bool := 30_000_00 ≤ p.perPerson

/-- (a-1)(2): "$60,000 for bodily injury to or death of two or more persons in
one collision, subject to the amount provided by Subdivision (1)". The
"subject to" is the per-person limit inside this one; see `paysBodily`. -/
def a1_2 (p : Policy) : Bool := 60_000_00 ≤ p.perCollision

/-- (a-1)(3): "$25,000 for damage to or destruction of property of others in one collision" -/
def a1_3 (p : Policy) : Bool := 25_000_00 ≤ p.property

/-- (b)(1): coverage "may exclude ... the first $250 of liability for bodily
injury to or death of one person". Excluding less is allowed. -/
def b1 (p : Policy) : Bool := p.exclPerson ≤ 250_00

/-- (b)(2): "the first $500 of liability for bodily injury to or death of two
or more persons, subject to the amount provided by Subdivision (1)". -/
def b2 (p : Policy) : Bool := p.exclCollision ≤ 500_00

/-- (b)(3): "the first $250 of liability for property damage to or destruction
of property of others". -/
def b3 (p : Policy) : Bool := p.exclProperty ≤ 250_00

/-- The policy meets every amount in § 601.072. -/
def meetsMinimums (p : Policy) : Bool := a1_1 p && a1_2 p && a1_3 p && b1 p && b2 p && b3 p

/-- The least policy the section allows: 30/60/25 with every exclusion taken. -/
def minimum : Policy :=
  { perPerson := 30_000_00, perCollision := 60_000_00, property := 25_000_00,
    exclPerson := 250_00, exclCollision := 500_00, exclProperty := 250_00 }

/-- Each person's liability, capped at the per-person limit, summed: what the
limits alone would pay, before any exclusion. -/
def sumCapped (limit : Nat) : List Nat → Nat
  | [] => 0
  | c :: cs => min c limit + sumCapped limit cs

/-- Bodily injury paid, person by person: from each person's liability the
excluded part is taken (at most `excl`, and at most what is left of the
collision-wide `budget`), then the per-person `limit` applies.

**A choice (1):** the exclusion comes off the *liability* and the limit applies
to what remains ("the first $250 of liability" is excluded; the $30,000 of
coverage is untouched). See `exclusion_readings_differ`.
**A choice (2):** when the $500 of (b)(2) cannot cover $250 for every person,
it is taken from the persons in the order listed. The text does not say whose
"first $250" it is; see `allocation_of_500_matters`. -/
def bodilyPaid (limit excl : Nat) : (budget : Nat) → List Nat → Nat
  | _, [] => 0
  | b, c :: cs =>
    let e := min (min c excl) b
    min (c - e) limit + bodilyPaid limit excl (b - e) cs

/-- How many persons the insured is liable to for bodily injury or death:
the entries above $0. -/
def injured (inj : List Nat) : Nat := (inj.filter (· != 0)).length

/-- Bodily injury paid for one collision. One person: (a-1)(1) and (b)(1) only.
Two or more: (a-1)(2) and (b)(2), each "subject to" Subdivision (1), so each
person's share is still capped and still excluded by at most the per-person amount.

**A choice (3):** "the amount provided by Subdivision (1)" is read as the
policy's own per-person limit and per-person exclusion, not the statutory
$30,000 and $250. For a policy at the minimums the two agree; for one above
them (say a $100,000 per-person limit, or no per-person exclusion) this reads
the policy as written. -/
def paysBodily (p : Policy) (inj : List Nat) : Nat :=
  if 2 ≤ injured inj then min (bodilyPaid p.perPerson p.exclPerson p.exclCollision inj) p.perCollision
  else bodilyPaid p.perPerson p.exclPerson p.exclPerson inj

/-- Property damage paid: (a-1)(3) and (b)(3), with choice (1) of `bodilyPaid`. -/
def paysProperty (p : Policy) (d : Nat) : Nat := min (d - min d p.exclProperty) p.property

/-- What the policy pays for one collision. -/
def pays (p : Policy) (c : Collision) : Nat := paysBodily p c.injuries + paysProperty p c.propertyDamage

/-- The other reading of (b)(1) for one person: the $250 comes off the $30,000
of coverage, so the most ever paid is $29,750. -/
def paysOnePersonOffLimit (p : Policy) (c : Nat) : Nat := min c p.perPerson - min c p.exclPerson

/-! ### § 601.007: vehicles the chapter does not reach -/

/-- § 601.007(a), with the definition of (d): "This chapter does not apply to a
government vehicle." **A choice:** read as written, the vehicle is outside the
chapter whoever drives it and why. A court could instead read (b) as limiting (a)
to employees on the job, so that (a) spares only the owning government. See
`CaseLaw.governmentVehicleOffDuty`. -/
def s007a (o : Operation) : Bool := o.governmentVehicle

/-- (b): not to an officer, agent, or employee "while operating a government
vehicle in the course of that person's employment". -/
def s007b (o : Operation) : Bool := o.governmentEmployeeOnDuty && o.governmentVehicle

/-- (c): the chapter, "other than Section 601.054" (an owner's evidence for
others), does not apply to "a motor vehicle that is subject to Chapter 643". -/
def s007c (o : Operation) : Bool := o.subjectTo643

/-- § 601.007 takes the operation outside §§ 601.051 and 601.191. -/
def s007 (o : Operation) : Bool := s007a o || s007b o || s007c o

/-! ### §§ 601.051, 601.191: the offense and the fine -/

/-- § 601.051: financial responsibility is established "through" one of (1)–(5).
(1) is a policy "that complies with Subchapter D", of which § 601.072 is part. -/
def s051 (o : Operation) : Bool :=
  (match o.policy with
   | some p => meetsMinimums p && o.policyOtherwiseComplies
   | none => false)
  || o.suretyBond || o.deposit || o.selfInsured

/-- § 601.191(a): "operates a motor vehicle in violation of Section 601.051",
where § 601.007 leaves the chapter applicable and § 601.052 makes no exception. -/
def a191 (o : Operation) : Bool := o.operates && !s007 o && !o.exempt && !s051 o

/-- § 601.191(b): "a fine of not less than $175 or more than $350". -/
def b191 (amt : Nat) : Bool := 175_00 ≤ amt && amt ≤ 350_00

/-- § 601.191(c): with a prior conviction, "not less than $350 or more than $1,000". -/
def c191 (amt : Nat) : Bool := 350_00 ≤ amt && amt ≤ 1_000_00

/-- § 601.191(d): a person "who has not been previously convicted" and is
"economically unable to pay": "the court may reduce the fine to less than $175".
**A choice:** no floor is stated, so any amount under $175, $0 included, is
within the words (`d_has_no_floor`). -/
def d191 (dft : Defendant) (amt : Nat) : Bool :=
  !dft.priorConviction && dft.unableToPay && amt < 175_00

/-- The fines § 601.191 allows: (c) with a prior; otherwise (b), or (d). -/
def fineAllowed (dft : Defendant) (amt : Nat) : Bool :=
  if dft.priorConviction then c191 amt else b191 amt || d191 dft amt

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "601.072"), (.TN, "601.191"), (.TN, "601.051"), (.TN, "601.052"), (.TN, "601.007"),
   (.TN, "601.054"),
   (.TN, "601.071"), (.TN, "601.073"), (.TN, "601.076"), (.TN, "601.077"),
   (.TN, "601.078"), (.TN, "601.079"), (.TN, "601.002"), (.TN, "601.008"),
   (.TN, "601.053"), (.TN, "601.193"), (.TN, "601.194"), (.TN, "601.195"),
   (.PE, "12.41"), (.PE, "12.03"), (.PE, "12.23")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The minimums -/

/-- The least policy meets the section, and lowering any limit or raising any
exclusion by one cent breaks it. -/
theorem minimum_is_tight :
    meetsMinimums minimum = true ∧
    meetsMinimums { minimum with perPerson := 30_000_00 - 1 } = false ∧
    meetsMinimums { minimum with perCollision := 60_000_00 - 1 } = false ∧
    meetsMinimums { minimum with property := 25_000_00 - 1 } = false ∧
    meetsMinimums { minimum with exclPerson := 250_00 + 1 } = false ∧
    meetsMinimums { minimum with exclCollision := 500_00 + 1 } = false ∧
    meetsMinimums { minimum with exclProperty := 250_00 + 1 } = false := by
  simp [meetsMinimums, minimum, a1_1, a1_2, a1_3, b1, b2, b3]

/-- Exclusions never add to what is paid: each person's payment is at most
their liability capped at the per-person limit. -/
theorem bodilyPaid_le_sumCapped (L x b : Nat) (cs : List Nat) :
    bodilyPaid L x b cs ≤ sumCapped L cs := by
  induction cs generalizing b with
  | nil => simp [bodilyPaid, sumCapped]
  | cons c cs ih =>
    simp only [bodilyPaid, sumCapped]
    have := ih (b - min (min c x) b)
    omega

/-- **The per-person cap binds inside the per-collision cap.** However large
the per-collision limit, no collision pays more than the per-person limit
times the number of persons hurt. -/
theorem bodilyPaid_le_per_person (L x b : Nat) (cs : List Nat) :
    bodilyPaid L x b cs ≤ L * cs.length := by
  induction cs generalizing b with
  | nil => simp [bodilyPaid]
  | cons c cs ih =>
    simp only [bodilyPaid, List.length_cons, Nat.mul_succ]
    have := ih (b - min (min c x) b)
    omega

/-- Lemma: one listed person is never "two or more persons", so only
(a-1)(1) and (b)(1) apply. -/
theorem paysBodily_one (p : Policy) (c : Nat) :
    paysBodily p [c] = min (c - min c p.exclPerson) p.perPerson := by
  by_cases h : c = 0 <;> simp [paysBodily, injured, bodilyPaid, h]

/-- So under the minimum policy one injured person never gets more than
$30,000, though the collision limit is $60,000. -/
theorem one_person_capped (c : Nat) : paysBodily minimum [c] ≤ 30_000_00 := by
  simp only [paysBodily_one, minimum]
  omega

/-- And two persons reach the $60,000 only if each, alone, would be paid the
full $30,000. -/
theorem two_reach_60k_only_at_30k_each (c₁ c₂ : Nat)
    (h : paysBodily minimum [c₁, c₂] = 60_000_00) :
    paysBodily minimum [c₁] = 30_000_00 ∧ paysBodily minimum [c₂] = 30_000_00 := by
  simp only [paysBodily_one]
  by_cases h1 : c₁ = 0 <;> by_cases h2 : c₂ = 0 <;>
    simp_all [paysBodily, injured, bodilyPaid, minimum] <;> omega

/-- Lemma: what the exclusions take is at most the budget. -/
theorem sumCapped_le_bodilyPaid_add (L x b : Nat) (cs : List Nat) :
    sumCapped L cs ≤ bodilyPaid L x b cs + b := by
  induction cs generalizing b with
  | nil => simp [bodilyPaid, sumCapped]
  | cons c cs ih =>
    simp only [bodilyPaid, sumCapped]
    have := ih (b - min (min c x) b)
    omega

/-- Lemma: a higher per-person limit never pays less before exclusions. -/
theorem sumCapped_mono (L L' : Nat) (h : L ≤ L') (cs : List Nat) :
    sumCapped L cs ≤ sumCapped L' cs := by
  induction cs with
  | nil => simp [sumCapped]
  | cons c cs ih => simp only [sumCapped]; omega

/-- **The exclusions never push the payment below the cap minus the exclusion.**
For any policy that meets § 601.072, the bodily injury paid for a collision is
at least what the 30/60 limits alone would pay, less $500. -/
theorem compliant_pays_at_least_floor (p : Policy) (hp : meetsMinimums p = true)
    (inj : List Nat) :
    min (sumCapped 30_000_00 inj) 60_000_00 ≤ paysBodily p inj + 500_00 := by
  simp only [meetsMinimums, a1_1, a1_2, a1_3, b1, b2, b3, Bool.and_eq_true,
    decide_eq_true_eq] at hp
  have hm := sumCapped_mono 30_000_00 p.perPerson hp.1.1.1.1.1 inj
  unfold paysBodily
  split
  · have := sumCapped_le_bodilyPaid_add p.perPerson p.exclPerson p.exclCollision inj
    omega
  · have := sumCapped_le_bodilyPaid_add p.perPerson p.exclPerson p.exclPerson inj
    omega

/-- The same for one injured person, with $250 (§ 601.072(a-1)(1), (b)(1)). -/
theorem compliant_one_person_floor (p : Policy) (hp : meetsMinimums p = true) (c : Nat) :
    min c 30_000_00 ≤ paysBodily p [c] + 250_00 := by
  simp only [meetsMinimums, a1_1, a1_2, a1_3, b1, b2, b3, Bool.and_eq_true,
    decide_eq_true_eq] at hp
  simp only [paysBodily_one]
  omega

/-- The same for property of others, with $250 (§ 601.072(a-1)(3), (b)(3)). -/
theorem compliant_property_floor (p : Policy) (hp : meetsMinimums p = true) (d : Nat) :
    min d 25_000_00 ≤ paysProperty p d + 250_00 := by
  simp only [meetsMinimums, a1_1, a1_2, a1_3, b1, b2, b3, Bool.and_eq_true,
    decide_eq_true_eq] at hp
  simp only [paysProperty]
  omega

/-! ### What the text leaves open -/

/-- **Two readings of "exclude ... the first $250 of liability".** A person
hurt for $40,000: taking the $250 off the loss and then applying the limit pays
$30,000 (`paysBodily`); taking it off the $30,000 of coverage pays $29,750. The
section does not say which. The gap is never more than the exclusion itself
(`readings_close`). -/
theorem exclusion_readings_differ :
    paysBodily minimum [40_000_00] = 30_000_00 ∧
    paysOnePersonOffLimit minimum 40_000_00 = 29_750_00 := by
  simp [paysBodily_one, paysOnePersonOffLimit, minimum]

/-- For one person, under any policy that meets § 601.072, the two readings
of (b)(1) differ by at most the per-person exclusion, and `paysBodily` is never
the lower of the two. -/
theorem readings_close (p : Policy) (hp : meetsMinimums p = true) (c : Nat) :
    paysOnePersonOffLimit p c ≤ paysBodily p [c] ∧
    paysBodily p [c] ≤ paysOnePersonOffLimit p c + p.exclPerson := by
  simp only [meetsMinimums, a1_1, a1_2, a1_3, b1, b2, b3, Bool.and_eq_true,
    decide_eq_true_eq] at hp
  simp only [paysBodily_one, paysOnePersonOffLimit]
  omega

/-- **Whose "first $250" makes up the $500 is not said.** Three persons hurt for
$50,000, $1,000 and $1,000. If the $500 is taken from the first two, the large
claim still reaches its $30,000 cap and the total is $31,750; if from the two
small claims, $31,500. Under choice (1) of `bodilyPaid` the order matters. -/
theorem allocation_of_500_matters :
    paysBodily minimum [50_000_00, 1_000_00, 1_000_00] = 31_750_00 ∧
    paysBodily minimum [1_000_00, 1_000_00, 50_000_00] = 31_500_00 := by
  simp [paysBodily, injured, bodilyPaid, minimum]

/-- With only two persons under the minimum policy the question does not
arise: $500 covers $250 for each, and the order is irrelevant. -/
theorem two_persons_order_irrelevant (c₁ c₂ : Nat) :
    paysBodily minimum [c₁, c₂] = paysBodily minimum [c₂, c₁] := by
  by_cases h1 : c₁ = 0 <;> by_cases h2 : c₂ = 0 <;>
    simp_all [paysBodily, injured, bodilyPaid, minimum] <;> omega

/-! ### The offense -/

/-- A policy below the minimums is not a policy "that complies with Subchapter
D", so a driver whose only cover is such a policy commits the offense. -/
theorem underinsured_is_offense (p : Policy) (h : meetsMinimums p = false) :
    a191 { policy := some p } = true := by
  simp [a191, s007, s007a, s007b, s007c, s051, h]

/-- § 601.191 is headed "liability insurance requirement", but (a) incorporates
all of § 601.051: a surety bond, a deposit or self-insurance, with no policy at
all, is no offense. This records the encoding of § 601.051(2)–(5) in `s051`. -/
theorem other_means_suffice :
    a191 { suretyBond := true } = false ∧ a191 { deposit := true } = false ∧
    a191 { selfInsured := true } = false := by decide

/-- (b) is within (a): every operation (b) excuses is of a government vehicle,
which (a) already excuses. This follows from the choice on `s007a`. -/
theorem s007b_adds_nothing (o : Operation) (h : s007b o = true) : s007a o = true := by
  simp only [s007b, Bool.and_eq_true] at h
  exact h.2

/-- No offense with a government vehicle or a Chapter 643 vehicle, whatever
cover it has or lacks. -/
theorem s007_no_offense (o : Operation)
    (h : o.governmentVehicle = true ∨ o.subjectTo643 = true) : a191 o = false := by
  rcases h with h | h <;> simp [a191, s007, s007a, s007c, h]

-- A city employee on the job in a city truck, and a Chapter 643 carrier's truck,
-- with no policy, bond, deposit or self-insurance: no offense. An employee on the
-- job in his own uninsured car commits it.
example : a191 { governmentVehicle := true, governmentEmployeeOnDuty := true } = false ∧
    a191 { subjectTo643 := true } = false ∧
    a191 { governmentEmployeeOnDuty := true } = true := by decide

/-! ### The fine -/

/-- **The ranges of (b) and (c) meet only at $350**, a shared endpoint: the
worst first offense and the mildest repeat offense can draw the same fine.
Because `fineAllowed` picks the range by the prior conviction, no choice is
needed between them. -/
theorem ranges_meet_only_at_350 (a : Nat) : (b191 a && c191 a) = true ↔ a = 350_00 := by
  simp [b191, c191]
  omega

/-- Together (b) and (c) cover $175 to $1,000 with no gap. -/
theorem ranges_leave_no_gap (a : Nat) (h₁ : 175_00 ≤ a) (h₂ : a ≤ 1_000_00) :
    b191 a = true ∨ c191 a = true := by
  simp [b191, c191]
  omega

/-- With a prior conviction, nothing under $350 is allowed, inability to pay or not. -/
theorem prior_floor (dft : Defendant) (h : dft.priorConviction = true) (a : Nat)
    (ha : fineAllowed dft a = true) : 350_00 ≤ a := by
  simp [fineAllowed, h, c191] at ha
  omega

/-- For a first offender the court finds unable to pay, (b) and (d) together
allow exactly the fines from $0 to $350: (d) runs below $175 with no floor and
meets (b) there, leaving no gap. -/
theorem unable_first_offender_allowed_iff (a : Nat) :
    fineAllowed { unableToPay := true } a = true ↔ a ≤ 350_00 := by
  simp [fineAllowed, b191, d191]
  omega

/-- A first offender who can pay gets no less than $175. -/
theorem able_first_offender_floor (a : Nat)
    (ha : fineAllowed {} a = true) : 175_00 ≤ a := by
  simp [fineAllowed, b191, d191] at ha
  omega

/-- **(d) states no floor.** "Reduce the fine to less than $175" admits $0.
This records the encoding of (d) (see the choice on `d191`); it is the $0 case
of `unable_first_offender_allowed_iff`. -/
theorem d_has_no_floor : fineAllowed { unableToPay := true } 0 = true :=
  (unable_first_offender_allowed_iff 0).2 (by omega)

/-- § 12.41(3), Penal Code: an offense "punishable by fine only" is classified
Class C, but only "for purposes of this subchapter" (enhancement). The fine
itself is set by § 601.191(c), and its top exceeds the Class C maximum of
§ 12.23. Not a conflict: § 12.41 does not set the punishment. This records
the encoding of (c) against Core's `maxFine` (in dollars, hence `* 100`). -/
theorem c_exceeds_class_C_fine :
    c191 1_000_00 = true ∧ maxFine .classC * 100 < 1_000_00 := by decide

/-! ### Worked cases -/

-- One person hurt for $100,000, $8,000 of property damage, minimum policy:
-- $30,000 for the person, $7,750 for the property.
example : pays minimum { injuries := [100_000_00], propertyDamage := 8_000_00 }
    = 37_750_00 := by simp [pays, paysBodily, bodilyPaid, paysProperty, minimum]
-- Three persons hurt for $40,000 each: each capped at $30,000, the collision at $60,000.
example : paysBodily minimum [40_000_00, 40_000_00, 40_000_00] = 60_000_00 := by
  simp [paysBodily, injured, bodilyPaid, minimum]
-- A listed person to whom nothing is owed is not a second injured person:
-- [$40,000, $0] is paid as one person, with the $250 of (b)(1).
example : paysBodily minimum [40_000_00, 0] = 30_000_00 := by
  simp [paysBodily, injured, bodilyPaid, minimum]
-- A $200 fender-bender falls wholly inside the $250 exclusion.
example : paysProperty minimum 200_00 = 0 := by simp [paysProperty, minimum]
-- A 25/50/25 policy does not meet (a-1).
example : meetsMinimums
    { perPerson := 25_000_00, perCollision := 50_000_00, property := 25_000_00 } = false := by
  simp [meetsMinimums, a1_1]
-- A repeat offender: $300 is not allowed, $350 is.
example : fineAllowed { priorConviction := true } 300_00 = false ∧
    fineAllowed { priorConviction := true } 350_00 = true := by decide

namespace CaseLaw

/-- Choice (1): `bodilyPaid`, `paysBodily`, `paysProperty`; compared in `exclusion_readings_differ`, `readings_close`. -/
def exclusionOffLiabilityOrLimit : OpenQuestion where
  sections := [(.TN, "601.072")]
  question := "When a policy excludes 'the first $250 of liability' under § 601.072(b)(1) or (b)(3) \
    (or the first $500 under (b)(2)), is that amount taken off the insured's liability before the \
    (a-1) limit applies, or off the limit itself (so a minimum policy pays at most $29,750 for one person)?"
  assumed := "Off the liability; the limit then applies to what remains, so the full $30,000 / $60,000 / \
    $25,000 can still be paid (`bodilyPaid`, `paysBodily`, `paysProperty`), not `paysOnePersonOffLimit`."

/-- Choice (2): `bodilyPaid`; shown to matter in `allocation_of_500_matters`. -/
def allocationOf500 : OpenQuestion where
  sections := [(.TN, "601.072")]
  question := "When three or more persons are injured in one collision, whose 'first $250' makes up the \
    $500 that § 601.072(b)(2) lets the policy exclude, subject to (b)(1)?"
  assumed := "The $500 is taken from the persons in the order listed, at most $250 (the per-person \
    exclusion) from each, until it is used up (`bodilyPaid`)."

/-- Choice (3): `paysBodily` (and so `pays`, `compliant_pays_at_least_floor`). -/
def subdivisionOneAmount : OpenQuestion where
  sections := [(.TN, "601.072")]
  question := "In § 601.072(a-1)(2) and (b)(2), does 'subject to the amount provided by Subdivision (1)' \
    mean the statutory $30,000 and $250, or the per-person limit and exclusion the policy actually carries?"
  assumed := "The policy's own per-person limit and per-person exclusion (`paysBodily` passes \
    `p.perPerson` and `p.exclPerson`); for a policy at the minimums the two agree."

/-- `d191` and so `fineAllowed`, `unable_first_offender_allowed_iff`, `d_has_no_floor`. -/
def reducedFineFloor : OpenQuestion where
  sections := [(.TN, "601.191")]
  question := "Under § 601.191(d), may the court 'reduce the fine to less than $175' all the way to $0, \
    or is there a floor (some fine must still be imposed)?"
  assumed := "No floor: any amount under $175, $0 included, is allowed (`d191`)."

/-- `s007a`, and so `a191` and `s007_no_offense`. -/
def governmentVehicleOffDuty : OpenQuestion where
  sections := [(.TN, "601.007")]
  question := "Does § 601.007(a), 'This chapter does not apply to a government vehicle', excuse \
    anyone who operates such a vehicle, or only, as (b) suggests for officers, agents and \
    employees, operation in the course of government employment?"
  assumed := "Anyone who operates it (`s007a`), so (b) adds nothing."

theorem exclusionOffLiabilityOrLimit_settled : Settled exclusionOffLiabilityOrLimit := sorry
theorem allocationOf500_settled : Settled allocationOf500 := sorry
theorem subdivisionOneAmount_settled : Settled subdivisionOneAmount := sorry
theorem reducedFineFloor_settled : Settled reducedFineFloor := sorry
theorem governmentVehicleOffDuty_settled : Settled governmentVehicleOffDuty := sorry

end CaseLaw

end TxLaw.Rules.TN.FinancialResponsibilityMinimums
