import TxLaw.Rules.Core

/-!
# Property Code §§ 92.102–92.104, 92.107–92.109: residential security deposits

What a security deposit is (§ 92.102), when it must be refunded (§ 92.103),
what may be deducted and when a list is owed (§ 92.104), the forwarding address
(§ 92.107), the tenant who withholds the last month's rent (§ 92.108) and the
landlord's liability (§ 92.109). Written from the official text as downloaded
(current through 2025). Day 0 is the day the tenant surrenders the premises, so
"the 30th day after" it is day 30. When that day is a Saturday, Sunday or legal
holiday, the period is extended to the next day that is none of these (Gov't
Code § 311.014(b), which applies by Prop. Code § 1.002; `lastDay`). Weekdays are
known only from `Case.surrendered`; a case without it takes each day named as
the last day. Money is in cents. Liability is measured as of a day `today`, the
day the tenant sues.

Left open by the words, and stated as theorems instead of settled quietly:

* For an address given after the 30-day period no deadline is stated
  (`deadline_readings_agree_iff`, `dueBy_readings_agree_iff`).
* § 92.109(d) has no exception for § 92.107 (`d_text_has_no_address_exception`),
  and "fails either to return ... or to provide" reads two ways, each presuming
  bad faith in a landlord who did all §§ 92.103–92.104 ask
  (`either_presumes_after_full_refund`, `neither_presumes_under_c_exception`).
  Reading "fails" as failing a duty then owed resolves all three; that reading
  is computed and marked as a choice, not a defect.
* § 92.104(c)'s exception turns on rent alone but, as worded, excuses the list
  of every deduction, damage included (`c_exception_excuses_damage_list`).

Choices recorded with a witness of what each is worth: the balance "owed" is
the deposit less the deductions the landlord claims (`claimed_balance_choice`);
"wrongfully withheld" is measured as of `today`, so a late but complete refund
leaves nothing for § 92.109(a) (`late_full_refund_choice`); after a (b)(1)
forfeiture every portion held is wrongfully withheld, which (a)'s "in violation
of this subchapter" supports, since (b)(1) is in the subchapter (worked cases:
$3,100 against $1,300).

Not modelled: § 92.103(b)–(c); the refund right § 92.107(b) keeps for a tenant
who never gives an address; whether the deposit or rent is recovered on top of
the § 92.109(a) or § 92.108(b) sum; § 92.109(b)(1)'s bar on the landlord's suit
and (b)(2)'s fees; § 92.109(c) beyond taking what is deductible as given;
partial refunds; §§ 92.1031, 92.1041, 92.105, 92.106, 92.110–92.113; what fees
are reasonable. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.SecurityDeposit

/-! ## 1. Types -/

/-- A payment by the tenant, as § 92.102 asks about it. -/
structure Advance where
  /-- "any advance of money" -/
  money : Bool := true
  /-- "other than a rental application deposit" -/
  applicationDeposit : Bool := false
  /-- "or an advance payment of rent" -/
  advanceRent : Bool := false
  /-- "intended primarily to secure performance under a lease of a dwelling" -/
  securesPerformance : Bool := true
  /-- The lease "has been entered into by a landlord and a tenant". -/
  leaseEntered : Bool := true
  deriving DecidableEq, Repr

/-- One thing the landlord takes out of the deposit. -/
structure Deduction where
  /-- Amount taken, in cents. -/
  amount : Cents
  /-- "damages and charges for which the tenant is legally liable under the
  lease or as a result of breaching the lease". § 92.104(a) -/
  tenantLiable : Bool := true
  /-- Taken "to cover normal wear and tear" (§ 92.001(4)). § 92.104(b) -/
  normalWearAndTear : Bool := false
  /-- Taken for rent owed, not for damage or another charge. § 92.104(c)(1) -/
  forRent : Bool := false
  deriving DecidableEq, Repr

/-- A deposit after the tenant has surrendered the premises. -/
structure Case where
  /-- The security deposit, in cents. § 92.102 -/
  deposit : Cents
  /-- What the landlord takes out of it. § 92.104(a)–(b) -/
  deductions : List Deduction := []
  /-- "the tenant owes rent when he surrenders possession". § 92.104(c)(1) -/
  owesRent : Bool := false
  /-- "there is no controversy concerning the amount of rent owed". § 92.104(c)(2) -/
  rentUndisputed : Bool := false
  /-- Day the tenant gave "a written statement of the tenant's forwarding
  address": `some 0` if by surrender, `none` if never. § 92.107(a) -/
  address : Option Nat := some 0
  /-- Day the landlord returned the deposit, or the balance left after the
  deductions; `none` if he has not. §§ 92.103(a), 92.104(c), 92.109(d) -/
  returned : Option Nat := none
  /-- Day he gave the "written description and itemized list of all
  deductions"; `none` if he has not. §§ 92.104(c), 92.109(b), (d) -/
  itemized : Option Nat := none
  /-- The calendar date of day 0, "the date the tenant surrenders the premises".
  §§ 92.103(a), 92.109(d). It fixes the weekdays for `lastDay`; `none`: not
  given, and no day is moved. -/
  surrendered : Option Day := none
  /-- The "legal holiday"s that fall in the periods. Gov't Code § 311.014(b) -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-- Two ways to fill the silence about an address given after the 30-day
period: the refund is due that day, or 30 days later. -/
inductive LateAddress where
  | atOnce | thirtyMore
  deriving DecidableEq, Repr

/-- What the evidence shows about good or bad faith, apart from any presumption. -/
inductive Evidence where
  | silent | badFaith | goodFaith
  deriving DecidableEq, Repr

/-- A tenant who does not pay the last month's rent. § 92.108 -/
structure Withholding where
  /-- The portion of the last month's rent not paid, in cents. § 92.108(a) -/
  lastMonthRentWithheld : Cents
  /-- Withheld "on grounds that the security deposit is security for unpaid rent". § 92.108(a) -/
  onDepositGround : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Did it happen on or before day `d`? -/
def doneBy (e : Option Nat) (d : Nat) : Bool :=
  match e with
  | some k => decide (k ≤ d)
  | none => false

/-- § 92.102: "any advance of money, other than a rental application deposit
or an advance payment of rent, that is intended primarily to secure performance
under a lease of a dwelling that has been entered into". -/
def s102 (a : Advance) : Bool :=
  a.money && !a.applicationDeposit && !a.advanceRent && a.securesPerformance && a.leaseEntered

/-- § 92.104(a): the landlord "may deduct ... damages and charges for which the
tenant is legally liable". -/
def s104a (d : Deduction) : Bool := d.tenantLiable

/-- § 92.104(b): he "may not retain any portion of a security deposit to cover
normal wear and tear". `true` means (b) does not forbid the deduction. -/
def s104b (d : Deduction) : Bool := !d.normalWearAndTear

/-- Everything the landlord takes out. -/
def total : List Deduction → Cents
  | [] => 0
  | d :: ds => d.amount + total ds

/-- The part of it that § 92.104(a)–(b) allow. -/
def allowed : List Deduction → Cents
  | [] => 0
  | d :: ds => (if s104a d && s104b d then d.amount else 0) + allowed ds

/-- What the landlord retains by way of deductions: no more than the deposit. -/
def deducted (x : Case) : Cents := min (total x.deductions) x.deposit

/-- § 92.104(c): "the balance of the security deposit, if any". -/
def s104cBalance (x : Case) : Cents := x.deposit - total x.deductions

/-- § 92.104(c)(1): "the tenant owes rent when he surrenders possession". -/
def s104c1 (x : Case) : Bool := x.owesRent

/-- § 92.104(c)(2): "there is no controversy concerning the amount of rent owed". -/
def s104c2 (x : Case) : Bool := x.rentUndisputed

/-- § 92.104(c): a "written description and itemized list of all deductions" is
owed "[i]f the landlord retains all or part of a security deposit", except that
none is required "if" (1) "and" (2). The exception asks only about rent and
excuses "a description and itemized list of deductions" as a whole. -/
def s104cList (x : Case) : Bool := decide (0 < deducted x) && !(s104c1 x && s104c2 x)

/-- For comparison only, not the words: an exception that excuses the list only
when every deduction is for rent. -/
def s104cListRentOnly (x : Case) : Bool :=
  decide (0 < deducted x) && !(s104c1 x && s104c2 x && x.deductions.all (·.forRent))

/-- § 92.107(a): the landlord "is not obligated to return a tenant's security
deposit or give the tenant a written description ... until the tenant gives"
the forwarding address. `true`: it has been given by `day`. -/
def s107a (x : Case) (day : Nat) : Bool := doneBy x.address day

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day that is
not a Saturday, Sunday, or legal holiday." The last day, counted from surrender,
of a period that would end on day `n`. -/
def lastDay (x : Case) (n : Nat) : Nat :=
  match x.surrendered with
  | none => n
  | some d => daysBetween d ((d.plus n).rollPast
      (fun y => isWeekend y || x.holidays.contains y) (3 * x.holidays.length + 2))

/-- The day named for the refund when the address was given on day `k`.
§ 92.103(a): "on or before the 30th day after the date the tenant surrenders",
"[e]xcept as provided by Section 92.107". For `k ≤ 30` that is day 30. For
`k > 30` the text names no day, and the reading `r` supplies one. `dueBy` is
this day after § 311.014(b). -/
def deadline (r : LateAddress) (k : Nat) : Nat :=
  if k ≤ 30 then 30
  else match r with
    | .atOnce => k
    | .thirtyMore => k + 30

/-- The last day for the refund when the address was given on day `k`:
`deadline` with § 311.014(b). An address given by the extended 30th day leaves
that day as the last. After it, `.thirtyMore` runs a new 30-day period, extended
the same way; the day `.atOnce` supplies closes no period and is not moved. -/
def dueBy (r : LateAddress) (x : Case) (k : Nat) : Nat :=
  if k ≤ lastDay x 30 then lastDay x 30
  else match r with
    | .atOnce => k
    | .thirtyMore => lastDay x (k + 30)

/-- §§ 92.103(a), 92.107(a): an address was given and its deadline has passed. -/
def pastDeadline (r : LateAddress) (x : Case) (today : Nat) : Bool :=
  match x.address with
  | none => false
  | some k => decide (dueBy r x k < today)

/-- § 92.103(a) with § 92.107(a): the deadline has passed, and a balance was
owed and not returned by it. **A choice:** the balance is the deposit less the
deductions the landlord claims, whether or not § 92.104(a)–(b) allow them; a
forbidden deduction is reached through § 92.109(a) instead. -/
def s103aLate (r : LateAddress) (x : Case) (today : Nat) : Bool :=
  match x.address with
  | none => false
  | some k => decide (dueBy r x k < today) && decide (0 < s104cBalance x)
      && !doneBy x.returned (dueBy r x k)

/-- § 92.104(c) with § 92.107(a): a list was owed and not given in time.
**A choice:** (c) names no day for the list, which goes "together with" the
balance; this uses the refund deadline, the day § 92.109(d) names. -/
def s104cLate (r : LateAddress) (x : Case) (today : Nat) : Bool :=
  match x.address with
  | none => false
  | some k => decide (dueBy r x k < today) && s104cList x
      && !doneBy x.itemized (dueBy r x k)

/-- § 92.109(d), word for word, one way: the landlord "fails either to return a
security deposit or to provide a written description and itemization of
deductions on or before the 30th day" — one or the other is undone. The 30th
day is extended by § 311.014(b) (`lastDay`). -/
def s109dEither (x : Case) (today : Nat) : Bool :=
  decide (lastDay x 30 < today) &&
    (!doneBy x.returned (lastDay x 30) || !doneBy x.itemized (lastDay x 30))

/-- § 92.109(d), word for word, the other way: he has done neither. -/
def s109dNeither (x : Case) (today : Nat) : Bool :=
  decide (lastDay x 30 < today) &&
    (!doneBy x.returned (lastDay x 30) && !doneBy x.itemized (lastDay x 30))

/-- § 92.109(d): the landlord "is presumed to have acted in bad faith".
**A choice:** "fails" is read as failing what §§ 92.103, 92.104 and 92.107 then
required: a balance owed and not returned, or a list owed and not given. The
balance is the one his own deductions leave (see `s103aLate`). -/
def s109d (r : LateAddress) (x : Case) (today : Nat) : Bool :=
  s103aLate r x today || s104cLate r x today

/-- Bad faith as found. "Is presumed" (§§ 92.108(b), 92.109(d)) is read as
rebuttable; the text does not say "conclusively", and Shamoun v. Shough, 377
S.W.3d 63, 72 (Tex. App.—Dallas 2012, pet. denied) so holds for both sections
(`CaseLaw.presumptionRebuttable_ruling`). The presumption decides only when the
evidence does not. -/
def actedInBadFaith (presumed : Bool) : Evidence → Bool
  | .silent => presumed
  | .badFaith => true
  | .goodFaith => false

/-- § 92.109(b)(1): a landlord who "in bad faith does not provide" the list "in
violation of this subchapter ... forfeits the right to withhold any portion of
the security deposit". -/
def s109b1 (badFaith listLate : Bool) : Bool := badFaith && listLate

/-- The landlord has settled what he keeps: he has returned the balance or given
the list, or his time has run out. **A choice:** before that nothing he holds
is yet retained "in violation of this subchapter", since § 92.103(a) gives him
until the deadline and § 92.107(a) suspends it until the address. -/
def settled (r : LateAddress) (x : Case) (today : Nat) : Bool :=
  doneBy x.returned today || doneBy x.itemized today || pastDeadline r x today

/-- The balance still held on `today` after the § 92.103(a) deadline. -/
def lateBalance (r : LateAddress) (x : Case) (today : Nat) : Cents :=
  if s103aLate r x today && !doneBy x.returned today then s104cBalance x else 0

/-- "the portion of the deposit wrongfully withheld", § 92.109(a), as of `today`:
settled deductions beyond what § 92.104(a)–(b) allow, plus a balance still held
after the deadline. **A choice:** measured as of `today`, so a late but complete
refund leaves nothing wrongfully withheld (`late_full_refund_choice`).
**A choice:** after a (b)(1) forfeiture every deduction kept counts, since no
right to withhold "any portion" is left and (a) reaches retention "in violation
of this subchapter". -/
def wrongfullyWithheld (r : LateAddress) (x : Case) (today : Nat) (forfeited : Bool) : Cents :=
  (if settled r x today then
    (if forfeited then deducted x else deducted x - allowed x.deductions) else 0)
  + lateBalance r x today

/-- § 92.109(a): a landlord who "in bad faith retains a security deposit in
violation of this subchapter is liable for an amount equal to the sum of $100,
three times the portion of the deposit wrongfully withheld, and the tenant's
reasonable attorney's fees". With no such portion the sum is not owed. -/
def s109a (badFaith : Bool) (w fees : Cents) : Cents :=
  if badFaith && decide (0 < w) then 100_00 + 3 * w + fees else 0

/-- § 92.109(a), (b)(1) and (d) put together for one case as of `today`. -/
def landlordOwes (r : LateAddress) (x : Case) (today : Nat) (e : Evidence) (fees : Cents) : Cents :=
  let badFaith := actedInBadFaith (s109d r x today) e
  let forfeited := s109b1 badFaith (s104cLate r x today)
  s109a badFaith (wrongfullyWithheld r x today forfeited) fees

/-- § 92.108(a): "The tenant may not withhold payment of any portion of the
last month's rent on grounds that the security deposit is security for unpaid
rent." `true`: the tenant has done so. -/
def s108a (w : Withholding) : Bool := decide (0 < w.lastMonthRentWithheld) && w.onDepositGround

/-- § 92.108(b): such a tenant "is presumed to have acted in bad faith", and one
who does so in bad faith "is liable to the landlord for an amount equal to three
times the rent wrongfully withheld and the landlord's reasonable attorney's fees". -/
def s108b (w : Withholding) (e : Evidence) (fees : Cents) : Cents :=
  if s108a w && actedInBadFaith (s108a w) e then 3 * w.lastMonthRentWithheld + fees else 0

/-! ## 3. Statements and proofs -/

/-- `omega`, after reading `Cents` as the `Nat` it abbreviates. -/
local macro "cents_omega" : tactic => `(tactic| ((try simp only [Cents] at *); omega))

/-! ### Deductions and the list (§ 92.104) -/

/-- A deduction for normal wear and tear adds nothing to what may be kept,
even one the lease makes the tenant liable for. (b) cuts into (a). -/
theorem wear_and_tear_adds_nothing (d : Deduction) (ds : List Deduction)
    (h : d.normalWearAndTear = true) : allowed (d :: ds) = allowed ds := by
  simp [allowed, s104b, h]

/-- **The exception turns on rent but excuses the whole list.** $1,000 deposit;
the tenant owes $50 of rent, undisputed; the landlord keeps $50 for it and $900
for damage. As worded, (c) requires no list at all; an exception confined to
rent would require one. With the rent disputed, a list is owed. -/
theorem c_exception_excuses_damage_list :
    ∃ x : Case, s104cList x = false ∧ s104cListRentOnly x = true ∧
      s104cList { x with rentUndisputed := false } = true :=
  ⟨{ deposit := 1_000_00, deductions := [{ amount := 50_00, forRent := true }, { amount := 900_00 }],
     owesRent := true, rentUndisputed := true }, by decide⟩

/-! ### The deadline (§§ 92.103(a), 92.107) -/

/-- § 311.014(b) never moves a last day earlier. -/
theorem le_lastDay (x : Case) (n : Nat) : n ≤ lastDay x n := by
  unfold lastDay
  cases x.surrendered with
  | none => exact Nat.le_refl _
  | some d =>
    have := Day.le_rollPast (fun y => isWeekend y || x.holidays.contains y) (d.plus n)
      (3 * x.holidays.length + 2)
    simp only [daysBetween, Day.le_def, Day.plus] at *
    omega

/-- With no date for the surrender, the last day is the day named. -/
theorem dueBy_of_no_date (r : LateAddress) (x : Case) (k : Nat) (h : x.surrendered = none) :
    dueBy r x k = deadline r k := by
  simp [dueBy, deadline, lastDay, h]

/-- The last day for the refund is no earlier than the extended 30th day or the
day the address is given. -/
theorem dueBy_bounds (r : LateAddress) (x : Case) (k : Nat) :
    lastDay x 30 ≤ dueBy r x k ∧ k ≤ dueBy r x k := by
  unfold dueBy
  split
  · cents_omega
  · cases r
    · simp; cents_omega
    · have := le_lastDay x (k + 30)
      simp; cents_omega

/-- Under either reading the deadline is no earlier than day 30 or the day the
address is given, and no later than 30 days after that day. -/
theorem deadline_bounds (r : LateAddress) (k : Nat) :
    30 ≤ deadline r k ∧ k ≤ deadline r k ∧ deadline r k ≤ k + 30 := by
  unfold deadline
  split
  · cents_omega
  · cases r <;> simp <;> cents_omega

/-- What was done by a day was done by every later day. -/
theorem doneBy_mono {e : Option Nat} {d d' : Nat} (h : d ≤ d') (hd : doneBy e d = true) :
    doneBy e d' = true := by
  cases e <;> simp_all [doneBy]
  cents_omega

/-- **No deadline is stated for an address given after day 30.** § 92.107(a)
lifts the duty "until" the address is given; the 30 days of § 92.103(a) run
from surrender. The days the two readings name agree exactly when the address
came by day 30; for an address on day 45 they name day 45 and day 75. -/
theorem deadline_readings_agree_iff (k : Nat) :
    deadline .atOnce k = deadline .thirtyMore k ↔ k ≤ 30 := by
  unfold deadline
  split <;> simp <;> cents_omega

/-- After § 311.014(b) the two readings agree exactly when the address came within
the period as extended. -/
theorem dueBy_readings_agree_iff (x : Case) (k : Nat) :
    dueBy .atOnce x k = dueBy .thirtyMore x k ↔ k ≤ lastDay x 30 := by
  have := le_lastDay x (k + 30)
  by_cases h : k ≤ lastDay x 30
  · simp [dueBy, h]
  · simp [dueBy, h]; cents_omega

/-- Until the address is given no deadline has passed, nothing is late and
nothing is presumed, under either reading. § 92.107(a) -/
theorem nothing_late_before_address (r : LateAddress) (x : Case) (today : Nat)
    (h : s107a x today = false) :
    pastDeadline r x today = false ∧ s103aLate r x today = false ∧
      s104cLate r x today = false ∧ s109d r x today = false := by
  cases ha : x.address with
  | none => simp [pastDeadline, s109d, s103aLate, s104cLate, ha]
  | some k =>
    have hk := (dueBy_bounds r x k).2
    simp [s107a, doneBy, ha] at h
    have hlt : ¬ dueBy r x k < today := by cents_omega
    simp [pastDeadline, s109d, s103aLate, s104cLate, ha, hlt]

/-! ### The presumption of bad faith (§ 92.109(d)) -/

/-- The duty reading presumes nothing the "one or the other" reading does not. -/
theorem s109d_within_either (r : LateAddress) (x : Case) (today : Nat)
    (h : s109d r x today = true) : s109dEither x today = true := by
  cases ha : x.address with
  | none => simp [s109d, s103aLate, s104cLate, ha] at h
  | some k =>
    have h30 := (dueBy_bounds r x k).1
    have hr := @doneBy_mono x.returned (lastDay x 30) (dueBy r x k) h30
    have hi := @doneBy_mono x.itemized (lastDay x 30) (dueBy r x k) h30
    simp [s109d, s103aLate, s104cLate, ha] at h
    simp only [s109dEither, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
    constructor
    · cents_omega
    · cases h1 : doneBy x.returned (lastDay x 30) <;>
        cases h2 : doneBy x.itemized (lastDay x 30) <;> simp_all

/-- **(d) has no exception for § 92.107.** No address is given and the landlord
does nothing. On day 31 both word-for-word readings of (d) presume bad faith,
though § 92.107(a) says he is "not obligated" to do either thing yet.
§ 92.103(a) opens "Except as provided by Section 92.107"; (d) does not. Reading
"fails" as failing a duty resolves it, which is the choice made in `s109d`. -/
theorem d_text_has_no_address_exception :
    ∃ (x : Case) (today : Nat), s109dEither x today = true ∧ s109dNeither x today = true ∧
      ∀ r, s109d r x today = false :=
  ⟨{ deposit := 1_000_00, address := none }, 31, by decide, by decide,
    by intro r; cases r <;> decide⟩

/-- **Read as one or the other, (d) presumes bad faith after a full refund.**
The whole deposit goes back on day 10; no list is owed because nothing was
deducted; the landlord has still not "provide[d] a written description". -/
theorem either_presumes_after_full_refund :
    ∃ x : Case, s104cList x = false ∧ s104cBalance x = x.deposit ∧
      s109dEither x 31 = true ∧ ∀ r, s109d r x 31 = false :=
  ⟨{ deposit := 1_000_00, returned := some 10 }, by decide, by decide, by decide,
    by intro r; cases r <;> decide⟩

/-- **Read as neither, it presumes bad faith where § 92.104(c) asks nothing.**
The tenant owes undisputed rent of more than the deposit and the landlord keeps
the deposit against it: no balance, no list required, yet neither was given. -/
theorem neither_presumes_under_c_exception :
    ∃ x : Case, s104cList x = false ∧ s104cBalance x = 0 ∧
      s109dNeither x 31 = true ∧ ∀ r, s109d r x 31 = false :=
  ⟨{ deposit := 1_000_00, deductions := [{ amount := 1_200_00, forRent := true }],
     owesRent := true, rentUndisputed := true }, by decide, by decide, by decide,
    by intro r; cases r <;> decide⟩

/-- And read as neither, it misses the landlord who returns a balance on time
but never gives the list § 92.104(c) requires. -/
theorem neither_misses_a_missing_list :
    ∃ x : Case, s104cList x = true ∧ s109dNeither x 31 = false ∧ ∀ r, s109d r x 31 = true :=
  ⟨{ deposit := 1_000_00, deductions := [{ amount := 400_00 }], returned := some 10 },
    by decide, by decide, by intro r; cases r <;> decide⟩

/-- **What measuring the balance by the landlord's own deductions is worth.**
$1,000 deposit, all kept as "wear and tear", list on day 5. By his reckoning no
balance is left, so the duty reading presumes nothing on day 40 while the "one
or the other" reading does. Bad faith must then be proved; once it is, the whole
$1,000 is wrongfully withheld under § 92.104(b). -/
theorem claimed_balance_choice (r : LateAddress) :
    ∃ x : Case, s109dEither x 40 = true ∧ s109d r x 40 = false ∧
      landlordOwes r x 40 .silent 0 = 0 ∧ landlordOwes r x 40 .badFaith 0 = 3_100_00 :=
  ⟨{ deposit := 1_000_00, deductions := [{ amount := 1_000_00, normalWearAndTear := true }],
     itemized := some 5 }, by cases r <;> decide⟩

/-- A landlord who does nothing, with an address in hand within the period and no
(c) exception, is presumed in bad faith exactly from the day after its last day:
day 31, or later when day 30 is a weekend or holiday (§ 311.014(b)). -/
theorem silent_landlord_presumed_iff (r : LateAddress) (x : Case) (k today : Nat)
    (ha : x.address = some k) (hk : k ≤ lastDay x 30) (hd : 0 < x.deposit)
    (he : (s104c1 x && s104c2 x) = false) (hr : x.returned = none) (hi : x.itemized = none) :
    s109d r x today = true ↔ lastDay x 30 < today := by
  have hdl : dueBy r x k = lastDay x 30 := by simp [dueBy, hk]
  simp [s109d, s103aLate, s104cLate, ha, hdl, hr, hi, doneBy, s104cList, he]
  simp only [deducted, s104cBalance]
  cents_omega

/-- Returning the balance within the 30-day period as extended, with the list
where one is owed, always avoids the presumption, whenever the address came. -/
theorem timely_no_presumption (r : LateAddress) (x : Case) (today : Nat)
    (hr : doneBy x.returned (lastDay x 30) = true)
    (hi : s104cList x = false ∨ doneBy x.itemized (lastDay x 30) = true) :
    s109d r x today = false := by
  cases ha : x.address with
  | none => simp [s109d, s103aLate, s104cLate, ha]
  | some k =>
    have h30 := (dueBy_bounds r x k).1
    cases hi with
    | inl hl => simp [s109d, s103aLate, s104cLate, ha, doneBy_mono h30 hr, hl]
    | inr hi => simp [s109d, s103aLate, s104cLate, ha, doneBy_mono h30 hr, doneBy_mono h30 hi]

/-! ### Liability (§§ 92.108, 92.109) -/

/-- **Nothing is owed while the landlord's time runs.** If he has neither
returned anything nor given a list, and either no address has been given
(§ 92.107(a)) or the deadline has not passed (§ 92.103(a)), no § 92.109(a) sum
is owed, whatever the evidence of bad faith. -/
theorem nothing_owed_while_time_runs (r : LateAddress) (x : Case) (today : Nat)
    (e : Evidence) (fees : Cents)
    (hr : doneBy x.returned today = false) (hi : doneBy x.itemized today = false)
    (hp : s107a x today = false ∨ pastDeadline r x today = false) :
    landlordOwes r x today e fees = 0 := by
  have hp' : pastDeadline r x today = false := by
    rcases hp with h | h
    · exact (nothing_late_before_address r x today h).1
    · exact h
  have hl : s103aLate r x today = false := by
    cases ha : x.address with
    | none => simp [s103aLate, ha]
    | some k =>
      simp [pastDeadline, ha] at hp'
      simp [s103aLate, ha]
      intro h; cents_omega
  simp [landlordOwes, wrongfullyWithheld, settled, lateBalance, hr, hi, hp', hl, s109a]

/-- **What measuring "wrongfully withheld" as of `today` is worth.** $1,000
deposit, address at surrender, all of it refunded on day 40. Bad faith is
presumed from day 31 and stays presumed. Sued on day 39, a landlord shown to
have acted in bad faith owes $3,100; sued on day 50, nothing under (a). -/
theorem late_full_refund_choice (r : LateAddress) :
    ∃ x : Case, s109d r x 50 = true ∧
      landlordOwes r x 39 .badFaith 0 = 3_100_00 ∧ landlordOwes r x 50 .badFaith 0 = 0 :=
  ⟨{ deposit := 1_000_00, returned := some 40 }, by cases r <;> decide⟩

/-- Bad-faith liability under (a) is more than three times what was wrongfully
withheld, and so more than the amount itself. -/
theorem s109a_more_than_triple (w fees : Cents) (h : 0 < w) :
    3 * w < s109a true w fees ∧ w < s109a true w fees := by
  simp [s109a, h]
  cents_omega

/-! ### Worked cases -/

-- Prepaid last month's rent is not a security deposit. § 92.102
example : s102 { advanceRent := true } = false := by decide
-- $1,000 deposit, nothing done, address on file. Day 10, even with bad faith
-- proved: nothing. Day 31: presumed, $100 + 3 × $1,000 + $500 fees; with good
-- faith shown, nothing. No address ever given: nothing on day 100. § 92.107(a)
example : landlordOwes .atOnce { deposit := 1_000_00 } 10 .badFaith 500_00 = 0 := by decide
example : landlordOwes .atOnce { deposit := 1_000_00 } 31 .silent 500_00 = 3_600_00 := by decide
example : landlordOwes .atOnce { deposit := 1_000_00 } 31 .goodFaith 500_00 = 0 := by decide
example : landlordOwes .atOnce { deposit := 1_000_00, address := none } 100 .badFaith 0 = 0 := by
  decide
-- Balance and list on day 20, but $200 of the $500 kept was for wear and tear,
-- and bad faith is proved: $100 + 3 × $200.
example : landlordOwes .atOnce
    { deposit := 1_000_00, returned := some 20, itemized := some 20,
      deductions := [{ amount := 300_00 }, { amount := 200_00, normalWearAndTear := true }] }
    60 .badFaith 0 = 700_00 := by decide
-- $600 of real damage, nothing returned, bad faith proved, day 31. With no list,
-- (b)(1) forfeits the $600 too: $100 + 3 × $1,000. With the list on day 20 only
-- the $400 balance is wrongfully withheld: $100 + 3 × $400.
example : landlordOwes .atOnce { deposit := 1_000_00, deductions := [{ amount := 600_00 }] }
    31 .badFaith 0 = 3_100_00 := by decide
example : landlordOwes .atOnce
    { deposit := 1_000_00, deductions := [{ amount := 600_00 }], itemized := some 20 }
    31 .badFaith 0 = 1_300_00 := by decide
-- Address on day 45, nothing done by day 60: presumed under one reading, not the other.
example : s109d .atOnce { deposit := 1_000_00, address := some 45 } 60 = true := by decide
example : s109d .thirtyMore { deposit := 1_000_00, address := some 45 } 60 = false := by decide
-- A tenant keeps back $900 of the last month's rent "because you have my deposit":
-- 3 × $900; withheld on another ground, nothing under § 92.108(b).
example : s108b { lastMonthRentWithheld := 900_00 } .silent 0 = 2_700_00 := by decide
example : s108b { lastMonthRentWithheld := 900_00, onDepositGround := false } .badFaith 0 = 0 := by
  decide

-- Surrender on Thursday 3 December 2026: day 30 is Saturday 2 January 2027, so
-- the period runs through Monday the 4th, day 32 (§ 311.014(b)). A lawful $600
-- deduction, list and $400 balance that Monday: in time, nothing presumed or owed.
example : landlordOwes .atOnce
    { deposit := 1_000_00, deductions := [{ amount := 600_00 }], returned := some 32,
      itemized := some 32, surrendered := some (date 2026 12 3) } 60 .silent 0 = 0 := by decide
-- Nothing done: not yet presumed on Monday the 4th, presumed on Tuesday the 5th.
example : landlordOwes .atOnce
    { deposit := 1_000_00, surrendered := some (date 2026 12 3) } 32 .silent 0 = 0 := by decide
example : landlordOwes .atOnce
    { deposit := 1_000_00, surrendered := some (date 2026 12 3) } 33 .silent 0 = 3_100_00 := by
  decide
-- Were Monday the 4th a legal holiday, the period would run through day 33.
#guard lastDay
  { deposit := 1_000_00, surrendered := some (date 2026 12 3), holidays := [date 2027 1 4] }
  30 == 33
-- Address on Sunday 3 January, day 31, within the extended period: due day 32
-- under both readings.
#guard [LateAddress.atOnce, .thirtyMore].all fun r =>
  dueBy r { deposit := 1_000_00, surrendered := some (date 2026 12 3) } 31 == 32

/-! ### Citations -/

/-- Every section read for this file. Of the six in this block only § 92.103(a)
names another section by number, § 92.107, which is listed here. Gov't Code
§ 311.014(b) reaches them by Prop. Code § 1.002. -/
def cites : List (Code × String) :=
  [(.PR, "92.102"), (.PR, "92.103"), (.PR, "92.104"), (.PR, "92.107"), (.PR, "92.108"),
   (.PR, "92.109"), (.PR, "92.001"), (.PR, "92.006"), (.PR, "92.101"), (.PR, "92.1031"),
   (.PR, "92.1041"), (.PR, "92.105"), (.PR, "92.106"), (.PR, "92.110"), (.PR, "92.111"),
   (.PR, "92.112"), (.PR, "92.113"), (.PR, "1.002"), (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

namespace CaseLaw

/-- `s109d`, `landlordOwes`; witnesses `d_text_has_no_address_exception`, `either_presumes_after_full_refund`, `neither_presumes_under_c_exception`. -/
def whatFailsMeans : OpenQuestion where
  sections := [(.PR, "92.109"), (.PR, "92.103"), (.PR, "92.104"), (.PR, "92.107")]
  question := "Does § 92.109(d)'s presumption arise whenever, by day 30, the landlord has not \
    returned the deposit or not given a written description (word for word, either one), or \
    only when he has failed a duty §§ 92.103(a), 92.104(c) and 92.107(a) then imposed?"
  assumed := "Only on failing a duty then owed: a balance owed and not returned, or a list \
    owed and not given, each by the deadline, and nothing before a forwarding address is \
    given (`s109d`, `s103aLate`, `s104cLate`)."

/-- `s103aLate`, `lateBalance`, `s109d`; witness `claimed_balance_choice`. -/
def balanceOwed : OpenQuestion where
  sections := [(.PR, "92.103"), (.PR, "92.104"), (.PR, "92.109")]
  question := "For whether the landlord failed to refund under §§ 92.103(a) and 92.109(d), is \
    the balance he owes the deposit less the deductions he claims, or less only the deductions \
    § 92.104(a)-(b) allow?"
  assumed := "Less the deductions he claims, lawful or not; a forbidden deduction is reached \
    through § 92.109(a) instead (`s104cBalance`, `s103aLate`)."

/-- `s104cLate`, and through it `s109d` and the (b)(1) forfeiture in `landlordOwes`. -/
def listDeadline : OpenQuestion where
  sections := [(.PR, "92.104"), (.PR, "92.103"), (.PR, "92.109")]
  question := "§ 92.104(c) names no day for the written description and itemized list, which \
    goes 'together with' the balance. By what day is it owed?"
  assumed := "The § 92.103(a) refund deadline (day 30, extended past a weekend or holiday, \
    when the address was given by then), the day § 92.109(d) names (`s104cLate`)."

/-- `actedInBadFaith`, used by `landlordOwes` and `s108b`. -/
def presumptionRebuttable : OpenQuestion where
  sections := [(.PR, "92.109"), (.PR, "92.108")]
  question := "Is the bad-faith presumption of §§ 92.108(b) and 92.109(d) rebuttable by \
    evidence of good faith, or conclusive?"
  assumed := "Rebuttable: it decides only when the evidence is silent (`actedInBadFaith`)."

/-- `settled`, `wrongfullyWithheld`; theorem `nothing_owed_while_time_runs`. -/
def whenRetentionViolates : OpenQuestion where
  sections := [(.PR, "92.109"), (.PR, "92.103"), (.PR, "92.107")]
  question := "When does a landlord first 'retain a security deposit in violation of this \
    subchapter' (§ 92.109(a)): only once he has returned the balance, given the list, or let \
    the § 92.103(a) deadline pass after a forwarding address (§ 92.107(a)), or earlier?"
  assumed := "Only then; before it nothing he holds is wrongfully withheld (`settled`, \
    `wrongfullyWithheld`)."

/-- `wrongfullyWithheld`, `landlordOwes`; witness `late_full_refund_choice`. -/
def withheldMeasuredWhen : OpenQuestion where
  sections := [(.PR, "92.109"), (.PR, "92.103")]
  question := "Is 'the portion of the deposit wrongfully withheld' (§ 92.109(a)) measured as \
    of suit, so that a late but complete refund leaves nothing, or as of the § 92.103(a) \
    deadline, so that the late-refunded balance still counts?"
  assumed := "As of the day of suit (`wrongfullyWithheld` with `lateBalance`): a late full \
    refund leaves no portion wrongfully withheld."

/-- `wrongfullyWithheld` with `forfeited`; worked cases of $3,100 against $1,300. -/
def forfeitureMakesAllWrongful : OpenQuestion where
  sections := [(.PR, "92.109"), (.PR, "92.104")]
  question := "After a § 92.109(b)(1) forfeiture of 'the right to withhold any portion of the \
    security deposit', is every deduction the landlord keeps, including lawful ones under \
    § 92.104(a), part of 'the portion of the deposit wrongfully withheld' trebled under (a)?"
  assumed := "Yes: with `forfeited` every deduction kept counts (`wrongfullyWithheld`)."

/-- `s109a`, and through it `landlordOwes`. -/
def sumNeedsAPortion : OpenQuestion where
  sections := [(.PR, "92.109")]
  question := "Is the § 92.109(a) sum ($100, three times the portion wrongfully withheld, and \
    fees) owed when the portion wrongfully withheld is zero, for example after a late but \
    complete refund?"
  assumed := "No: with no portion wrongfully withheld nothing is owed under (a) (`s109a`)."

theorem whatFailsMeans_settled : Settled whatFailsMeans := sorry
theorem balanceOwed_settled : Settled balanceOwed := sorry

def listDeadline_statute : StatuteAnswer listDeadline where
  citation := "Tex. Prop. Code § 92.109(d)"
  code := .PR
  sect := "92.109"
  words := "A landlord who fails either to return a security deposit or to provide a written \
    description and itemization of deductions on or before the 30th day after the date the \
    tenant surrenders possession is presumed to have acted in bad faith."
  holding := "Where the tenant has given a forwarding address by then, the list is due by the 30th day \
    after surrender. Section 92.104(c) sends the list together with the balance that § \
    92.103(a) makes due by that day, and § 92.109(d) names the same day for the description \
    and itemization. A weekend or holiday 30th day carries to the next business day (Gov't \
    Code § 311.014(b), applied by Prop. Code § 1.002). Section 92.107(a) suspends both duties \
    until the address is given, and the sections name no day for an address given later."
  changed := false

theorem whenRetentionViolates_settled : Settled whenRetentionViolates := sorry
theorem withheldMeasuredWhen_settled : Settled withheldMeasuredWhen := sorry
theorem forfeitureMakesAllWrongful_settled : Settled forfeitureMakesAllWrongful := sorry
theorem sumNeedsAPortion_settled : Settled sumNeedsAPortion := sorry

def presumptionRebuttable_ruling : Ruling presumptionRebuttable where
  citation := "Shamoun v. Shough, 377 S.W.3d 63, 72 (Tex. App.—Dallas 2012, pet. denied)"
  opinion := 5110766
  court := .appeals
  words := "we noted that to defeat the statutory presumption of bad faith in section 92.109(d), the “landlord must prove his good faith, i.e., honesty in fact in the conduct or transaction concerned.” Similarly, to overcome the statutory presumption of bad faith in section 92.108(b), the tenant must prove her good faith and “honesty in fact in the conduct or transaction concerned.”"
  holding := "Both presumptions are rebuttable: the landlord under § 92.109(d), and the tenant \
    under § 92.108(b), may overcome the presumed bad faith by proving good faith. The court \
    upheld a finding that the landlord, presumed in bad faith for not returning the deposit, had \
    not acted in bad faith, and treated the tenant's rebuttal under § 92.108(b) as a fact \
    question for the jury."
  changed := false
  currency := "None. Sections 92.108 and 92.109 have not been amended since they took effect on \
    January 1, 1984 (results/section-amendments.csv); the current § 92.108(b) and § 92.109(d) \
    still say only that the party \"is presumed to have acted in bad faith\", the words the \
    court read."

end CaseLaw

end TxLaw.Rules.PR.SecurityDeposit
