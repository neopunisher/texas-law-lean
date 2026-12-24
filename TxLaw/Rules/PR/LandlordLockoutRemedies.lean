import TxLaw.Rules.Core

/-!
# Property Code § 92.0081: residential lockouts for unpaid rent

What one section says about when a landlord may change a delinquent tenant's
door locks, what the landlord must tell the tenant before and after, the key
the tenant must get back, and what a violation costs. Written from the official
text as downloaded (current through 2025), in three passes:

1. **Types** – the facts the section asks about.
2. **The text, clause by clause** – one definition per subdivision, named after
   it (`d3`, `e`, `k2`, `h2` ...). Subsection (e-1) is `e_1`.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents (`1_000_00` is $1,000). Days are calendar days (Core's
`Day`, written `date 2026 3 2`); the key-delivery time of (c)(1) is in minutes.

Modelled: (a) as a single test; (b) as a test of whether an exclusion is
excused; for a lock change under (b)(3), the notice timing and content of
(d)(1)–(3), the closed-office rule of (e), (e-1), (k)(1)–(2), the door notice
of (c), the key duty of (f), the arrival notice of (g); the civil penalties of
(h)(2) and (i) and the offset in (h)(2).

Stated rather than settled quietly:
* (d)(3)(A) makes the notice state "the earliest date that the landlord
  proposes to change the door locks". Whether a lock change before the stated
  date leaves (d)(3) unmet (the notice did not state the earliest proposed date)
  or is allowed once the lead time has run gives two answers
  (`stated_date_two_readings`). `lawful` takes the first, the same reasoning
  `c1` applies to the (c)(1) statement; `lawfulLoose` is the second.
* (f) sets no time for providing the key; the two hours appear only in what the
  (c)(1) door notice must say. Whether a late key is an (f) violation, and so
  earns the extra month's rent of (i), changes the recovery
  (`late_key_two_readings`).
* (g) covers a tenant who is away when the landlord arrives with the key, but
  says nothing of one who never collects it. Having arrived in time and left the
  (g) notice, the landlord is read as having done what (f) requires unless the
  tenant goes to the stated address, or calls the (c)(1) number again, and is
  not given the key (`gKept`).
* The offset "less any delinquent rent or other sums" sits inside (h)(2); (i)
  adds its penalty "in addition to the remedies provided by Subsection (h)".
  Whether the offset also reduces the (i) penalty matters only when (f) is
  violated, the tenant owes more than the (h)(2) amounts and the rent is
  positive (`offset_readings_differ_iff`, `offset_scope_differs`).

Not modelled: who is a landlord, tenant or dwelling (§ 92.001); what is
"bona fide", "promptly", "emergency", "abandoned" or "in a timely manner"; the
weekend and holiday extension of Government Code § 311.014(b), which does not
fit a deadline counted backward from the lock change; (h)(1) possession or
termination; what actual damages, court costs and reasonable attorney's fees
are; whether several violations earn several penalties; (j), which voids lease
waivers and appears here only as the absence of any waiver fact; (l) and
Chapter 24; the writ of reentry of § 92.009. Whatever the tenant still owes
after the offset is left to the landlord's other remedies and is not computed.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.LandlordLockoutRemedies

/-! ## 1. Types -/

/-- How the (d)(3) notice was given. -/
inductive Method where
  /-- "locally mailed" -/
  | mailed
  /-- "hand-delivered to the tenant" -/
  | handDelivered
  /-- "posted on the inside of the main entry door of the tenant's dwelling" -/
  | postedInside
  deriving DecidableEq, Repr

/-- The advance notice of (d)(3). -/
structure AdvanceNotice where
  /-- How it was given. (d)(3) -/
  method : Method
  /-- The day it was mailed, hand-delivered or posted. (d)(3) -/
  sentDay : Day
  /-- "the earliest date that the landlord proposes to change the door locks",
  if the notice states one. (d)(3)(A) -/
  statedEarliestDay : Option Day := none
  /-- "the amount of rent the tenant must pay to prevent changing of the door locks". (d)(3)(B) -/
  statesAmount : Bool := true
  /-- The name and street address of the individual, or the location of the
  on-site management office, where the rent may be discussed or paid. (d)(3)(C) -/
  statesWhereToPay : Bool := true
  /-- "in underlined or bold print, the tenant's right to receive a key to the
  new lock at any hour, regardless of whether the tenant pays". (d)(3)(D) -/
  statesKeyRightInBold : Bool := true
  deriving DecidableEq, Repr

/-- Where the (c)(1) door notice sends the tenant for the new key. -/
inductive KeyAccess where
  /-- "an on-site location where the tenant may go 24 hours a day" -/
  | onSite
  /-- "a telephone number that is answered 24 hours a day" -/
  | phone
  deriving DecidableEq, Repr

/-- The written notice placed on the tenant's front door after the lock change. (c) -/
structure DoorNotice where
  /-- (c)(1): the kind of access the notice gives. -/
  access : KeyAccess
  /-- (c)(1): the location is open, or the number answered, 24 hours a day. -/
  allDay : Bool := true
  /-- (c)(2): states that the landlord must provide the key at any hour,
  regardless of whether the tenant pays. -/
  statesKeyAnyHour : Bool := true
  /-- (c)(3): states the rent and other charges for which the tenant is delinquent. -/
  statesDelinquency : Bool := true
  deriving DecidableEq, Repr

/-- What happened about the new key. (c)(1), (f), (g) -/
structure KeyFacts where
  /-- The landlord provided the tenant a key to the changed lock. (f) -/
  provided : Bool := true
  /-- The landlord provided it only once the tenant paid some delinquent rent. (f) -/
  onlyAfterPayment : Bool := false
  /-- Under the telephone option, minutes from the tenant's call to delivery. (c)(1) -/
  minutesAfterCall : Nat := 0
  /-- The landlord arrived "in a timely manner" in response to the call. (g) -/
  arrivedTimely : Bool := false
  /-- The tenant was not present to receive the key. (g) -/
  tenantAbsent : Bool := false
  /-- The landlord left a notice on the front door with the arrival time and the
  street address where the key may be had. (g) -/
  leftArrivalNotice : Bool := false
  /-- The tenant went to that street address during office hours and was not
  given the key. (f), (g) -/
  refusedAtAddress : Bool := false
  /-- After the (g) notice the tenant called the (c)(1) number again and was not
  given the key. (c)(1)–(2), (f) -/
  refusedOnLaterCall : Bool := false
  deriving DecidableEq, Repr

/-- One calendar day, as (e) asks about it. -/
structure DayStatus where
  /-- "the landlord or other designated individual is not available ... for the
  tenant to tender the delinquent rent". (e) Taken as found. -/
  noOneToTender : Bool := false
  /-- "any on-site management office is not open" for the tenant to tender. (e) -/
  officeClosed : Bool := false
  deriving DecidableEq, Repr

/-- A lock change on the door of a tenant's dwelling for unpaid rent. The
defaults have neither the (d)(3) advance notice nor the (c) door notice; in
every other respect nothing is wrong with them. -/
structure Lockout where
  /-- The day the locks were changed. (d)(3), (e) -/
  day : Day
  /-- Rent the tenant is delinquent in, in cents. (b)(3), (d)(2) -/
  delinquentRent : Cents
  /-- The lock changed is on "the door to the tenant's individual unit". (b)(3) -/
  individualUnitDoor : Bool := true
  /-- "the landlord's right to change the locks because of a tenant's failure to
  timely pay rent is placed in the lease". (d)(1) -/
  rightInLease : Bool := true
  /-- The advance notice, if any. (d)(3) -/
  notice : Option AdvanceNotice := none
  /-- The landlord's and office's availability, day by day. (e) -/
  schedule : Day → DayStatus := fun _ => {}
  /-- "the tenant or any other legal occupant is in the dwelling". (k)(1) -/
  occupantInside : Bool := false
  /-- Earlier lock changes under (b)(3) in the same rental payment period. (k)(2) -/
  earlierThisPeriod : Nat := 0
  /-- The landlord also kept the tenant out of a common area. (e-1) -/
  commonAreaExcluded : Bool := false
  /-- The door notice of (c), if one was placed. -/
  doorNotice : Option DoorNotice := none
  /-- (c)(1), (f), (g) -/
  key : KeyFacts := {}

/-- What the tenant claims under (h)(2) and (i). -/
structure Claim where
  /-- "one month's rent", in cents. (h)(2), (i) -/
  monthlyRent : Cents
  /-- (h)(2) -/
  actualDamages : Cents := 0
  /-- (h)(2) -/
  courtCosts : Cents := 0
  /-- (h)(2) -/
  attorneyFees : Cents := 0
  /-- "any delinquent rent or other sums for which the tenant is liable to the
  landlord". (h)(2) -/
  owedToLandlord : Cents := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a): no removing doors, locks, furniture and the like "unless the landlord
removes the item for a bona fide repair or replacement", which "must be promptly
performed". True when (a) is violated. -/
def a (removed bonaFide prompt : Bool) : Bool := removed && (!bonaFide || !prompt)

/-- (b)(3): "changing the door locks on the door to the tenant's individual unit
of a tenant who is delinquent in paying at least part of the rent". -/
def b3 (x : Lockout) : Bool := x.individualUnitDoor && 0 < x.delinquentRent

/-- (d)(1): the right to change the locks "is placed in the lease". -/
def d1 (x : Lockout) : Bool := x.rightInLease

/-- (d)(2): "the tenant is delinquent in paying all or part of the rent". -/
def d2 (x : Lockout) : Bool := 0 < x.delinquentRent

/-- Days of lead time (d)(3) requires: "the fifth calendar day before" for a
mailed notice, "the third calendar day before" for one hand-delivered or posted. -/
def lead : Method → Nat
  | .mailed => 5
  | .handDelivered | .postedInside => 3

/-- "the `n`th calendar day before" day `L`; none if the calendar does not reach
back that far. -/
def dayBefore (n : Nat) (L : Day) : Option Day := if n ≤ L.n then some (L.minus n) else none

/-- (d)(3), timing: the notice was given "not later than" the `lead` day before
the date on which the door locks are changed. -/
def d3Timely (m : Method) (sent L : Day) : Bool :=
  match dayBefore (lead m) L with
  | some d => sent ≤ d
  | none => false

/-- (d)(3)(A): the notice states "the earliest date that the landlord proposes to
change the door locks", for a lock change on day `L`. **A choice:** a change
before the stated date is read as showing that the notice did not state the
earliest proposed date, so (A) is not met. This is the reasoning `c1` applies to
the (c)(1) statement: a statement the landlord's own conduct makes untrue does
not satisfy the subdivision that requires it. `d3ALoose` is the other reading. -/
def d3A (n : AdvanceNotice) (L : Day) : Bool :=
  match n.statedEarliestDay with
  | some s => s ≤ L
  | none => false

/-- The other reading of (d)(3)(A): a date is stated; the day of the change is
not compared with it. -/
def d3ALoose (n : AdvanceNotice) : Bool := n.statedEarliestDay.isSome

/-- (d)(3)(B)–(D): what else the notice states. -/
def d3BCD (n : AdvanceNotice) : Bool :=
  n.statesAmount && n.statesWhereToPay && n.statesKeyRightInBold

/-- (d)(3): a timely notice with the contents of (A)–(D). -/
def d3 (x : Lockout) : Bool :=
  match x.notice with
  | some n => d3Timely n.method n.sentDay x.day && d3A n x.day && d3BCD n
  | none => false

/-- (d)(3) under the reading `d3ALoose`. -/
def d3Loose (x : Lockout) : Bool :=
  match x.notice with
  | some n => d3Timely n.method n.sentDay x.day && d3ALoose n && d3BCD n
  | none => false

/-- A day on which (e) counts the landlord as unavailable or the office as closed. -/
def DayStatus.closed (s : DayStatus) : Bool := s.noOneToTender || s.officeClosed

/-- (e): no lock change "on a day, or on a day immediately before a day," on
which no one is available or an on-site office is not open for the tenant to
tender the rent. True when day `L` is allowed. -/
def e (sched : Day → DayStatus) (L : Day) : Bool :=
  !(sched L).closed && !(sched (L.plus 1)).closed

/-- (e-1): the landlord "may not ... prevent a tenant from entering a common area". -/
def e_1 (x : Lockout) : Bool := !x.commonAreaExcluded

/-- (k)(1): not "when the tenant or any other legal occupant is in the dwelling". -/
def k1 (x : Lockout) : Bool := !x.occupantInside

/-- (k)(2): not "more than once during a rental payment period". -/
def k2 (x : Lockout) : Bool := x.earlierThisPeriod == 0

/-- (c)(1): an on-site location open 24 hours a day, or a number answered 24
hours a day that the tenant "may call to have a key delivered within two hours
after calling". **A choice:** a delivery later than two hours is read as making
the notice's (c)(1) statement untrue, so (c) is not complied with (the same
reasoning as `d3A`); see `fStrict` for the reading under which it is also an
(f) violation. A delivery made late because the tenant was not there when the
landlord arrived in time, the case (g) provides for, does not make the statement
untrue. -/
def c1 (n : DoorNotice) (k : KeyFacts) : Bool :=
  n.allDay && match n.access with
    | .onSite => true
    | .phone => k.minutesAfterCall ≤ 120 || (k.arrivedTimely && k.tenantAbsent)

/-- (c): a written notice on the front door with the contents of (c)(1)–(3). -/
def c (x : Lockout) : Bool :=
  match x.doorNotice with
  | some n => c1 n x.key && n.statesKeyAnyHour && n.statesDelinquency
  | none => false

/-- The landlord arrived in time, found the tenant absent and left the (g)
notice, and has not since turned the tenant away, at the address it names or on a
further call ((c)(2): the key is owed "at any hour", and (g) does not say the
notice ends that). **A choice:** a key the tenant then never asks for again is not
one the landlord failed to provide; (g) sends the tenant to get it. -/
def gKept (k : KeyFacts) : Bool :=
  k.arrivedTimely && k.tenantAbsent && k.leftArrivalNotice && !k.refusedAtAddress &&
    !k.refusedOnLaterCall

/-- (f): the landlord "must provide the tenant with a key to the changed lock ...
without regard to whether the tenant pays the delinquent rent". True when (f)
is violated: no key (unless `gKept`), or a key only on payment. (f) states no
time limit. -/
def f (k : KeyFacts) : Bool := (!k.provided && !gKept k) || k.onlyAfterPayment

/-- The other reading of (f): a key delivered later than the two hours of
(c)(1), under the telephone option, is also not "provided" as (f) requires. -/
def fStrict (x : Lockout) : Bool :=
  f x.key || match x.doorNotice with
    | some n => n.access == .phone && 120 < x.key.minutesAfterCall &&
        !(x.key.arrivedTimely && x.key.tenantAbsent)
    | none => false

/-- (g): arriving "in a timely manner in response to a tenant's telephone call to
the number contained in the notice as described by Subsection (c)(1)" to find
the tenant absent, the landlord "shall leave a notice on the front door". Applies
only when the door notice gave the telephone option; `arrivedTimely` records an
arrival in response to the tenant's call. True when (g) is violated. -/
def g (x : Lockout) : Bool :=
  (match x.doorNotice with
   | some n => n.access == .phone
   | none => false) &&
  x.key.arrivedTimely && x.key.tenantAbsent && !x.key.leftArrivalNotice

/-- A lock change the text permits: (b)(3) with (d)(1)–(3), (e), (k)(1) and
(k)(2). (d)(3)(A) is read as in `d3A` (**a choice**, see there). -/
def lawful (x : Lockout) : Bool :=
  b3 x && d1 x && d2 x && d3 x && e x.schedule x.day && k1 x && k2 x

/-- `lawful` under the other reading of (d)(3)(A), `d3ALoose`. -/
def lawfulLoose (x : Lockout) : Bool :=
  b3 x && d1 x && d2 x && d3Loose x && e x.schedule x.day && k1 x && k2 x

/-- (b): an intentional exclusion is excused only by judicial process, (b)(1),
(b)(2), or a lock change permitted under (b)(3). True when (b) is violated. -/
def b (intentional judicial b1 b2 lockLawful : Bool) : Bool :=
  intentional && !judicial && !b1 && !b2 && !lockLawful

/-- "If a landlord violates this section", for a lock change: the change itself
was not permitted, or (c), (e-1), (f) or (g) was not complied with. -/
def violated (x : Lockout) : Bool := !lawful x || !c x || !e_1 x || f x.key || g x

/-- (h)(2): "a civil penalty of one month's rent plus $1,000". -/
def h2Penalty (cl : Claim) : Cents := cl.monthlyRent + 1_000_00

/-- (h)(2) before the offset: penalty, actual damages, court costs, attorney's fees. -/
def h2Gross (cl : Claim) : Cents :=
  h2Penalty cl + cl.actualDamages + cl.courtCosts + cl.attorneyFees

/-- (h)(2) after "less any delinquent rent or other sums for which the tenant is
liable". What is still owed beyond the gross is not computed here. -/
def h2 (cl : Claim) : Cents := h2Gross cl - cl.owedToLandlord

/-- (i): "an additional civil penalty of one month's rent" for violating (f). -/
def i (cl : Claim) (fViolated : Bool) : Cents := if fViolated then cl.monthlyRent else 0

/-- What the tenant recovers. **A choice:** the offset of (h)(2) reduces only
the (h)(2) amounts; the (i) penalty comes "in addition to" them, untouched. -/
def recovery (cl : Claim) (sectionViolated fViolated : Bool) : Cents :=
  if sectionViolated || fViolated then h2 cl + i cl fViolated else 0

/-- The other reading: the offset comes off the (h)(2) amounts and the (i) penalty together. -/
def recoveryOffsetAll (cl : Claim) (sectionViolated fViolated : Bool) : Cents :=
  if sectionViolated || fViolated then (h2Gross cl + i cl fViolated) - cl.owedToLandlord else 0

/-- First day from `start` on (looking at most `fuel` days ahead) on which `p`
holds; `none` if there is none. The search is Core's `Day.rollPast`. -/
def firstFrom (p : Day → Bool) (start : Day) (fuel : Nat) : Option Day :=
  let d := start.rollPast (fun x => !p x) fuel
  if p d then some d else none

/-- The earliest day the locks may be changed after a notice given by `m` on
day `sent`, as far as (d)(3) and (e) go, looking two weeks ahead. -/
def earliestLockout (sched : Day → DayStatus) (m : Method) (sent : Day) : Option Day :=
  firstFrom (fun L => d3Timely m sent L && e sched L) sent 14

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.PR, "92.0081"), (.PR, "92.001"), (.GV, "311.014")]

#guard citesExist cites

/-- (d)(3) read off the words "not later than the fifth (third) calendar day
before" is the same as: the lock change comes at least five (three) days after
the notice. -/
theorem d3Timely_iff (m : Method) (sent L : Day) :
    d3Timely m sent L = true ↔ sent.plus (lead m) ≤ L := by
  have hm : (L.minus (lead m)).n = L.n - lead m := rfl
  have hp : (sent.plus (lead m)).n = sent.n + lead m := rfl
  simp only [d3Timely, dayBefore]
  by_cases h : lead m ≤ L.n
  · simp only [h, ↓reduceIte, decide_eq_true_eq, Day.le_def, hm, hp]
    omega
  · simp only [h, ↓reduceIte, Day.le_def, hp]
    constructor
    · intro h'; cases h'
    · intro h'; omega

/-- A mailed notice needs exactly two more days than a hand-delivered or posted
one: a mailed notice permits a lock change on day `L` just when a notice handed
over on the same day permits one on day `L - 2`. -/
theorem mailing_costs_two_days (sent L : Day) :
    d3Timely .mailed sent (L.plus 2) = d3Timely .handDelivered sent L := by
  apply Bool.eq_iff_iff.mpr
  rw [d3Timely_iff, d3Timely_iff]
  simp only [lead, Day.le_def, Day.plus]
  omega

/-- (e) bars two days for each closure: the closed day and the day before it. -/
theorem e_bars_day_before (sched : Day → DayStatus) (L : Day)
    (h : (sched (L.plus 1)).closed = true) : e sched L = false ∧ e sched (L.plus 1) = false := by
  simp [e, h]

/-- (k)(2): a second lock change in a rental payment period is never permitted,
however well everything else is done. -/
theorem second_lockout_barred (x : Lockout) (h : 1 ≤ x.earlierThisPeriod) : lawful x = false := by
  have : (x.earlierThisPeriod == 0) = false := by
    simp; omega
  simp [lawful, k2, this]

/-- The (b)(3) exception is narrower than it reads alone: a tenant $1 behind,
given no notice, meets (b)(3) and still may not be locked out, by (d)(3). -/
theorem b3_not_enough : ∃ x : Lockout, b3 x = true ∧ lawful x = false :=
  ⟨{ day := date 2026 3 12, delinquentRent := 1_00 }, by decide⟩

/-- Notice mailed 2 March 2026, locks changed on the 7th, the fifth day after;
key given only on payment. -/
def keyOnPaymentCase : Lockout where
  day := date 2026 3 7
  delinquentRent := 1_200_00
  notice := some { method := .mailed, sentDay := date 2026 3 2
                   statedEarliestDay := some (date 2026 3 7) }
  doorNotice := some { access := .onSite }
  key := { onlyAfterPayment := true }

/-- Paying is never a condition of the key: a landlord who carries out a fully
permitted lock change, with a proper door notice, but gives the key only after
the tenant pays, violates the section, and the (i) month's rent is added: rent
$1,200, one month owed, recovery $2,200. -/
theorem key_not_conditioned_on_payment :
    lawful keyOnPaymentCase = true ∧ c keyOnPaymentCase = true ∧
      violated keyOnPaymentCase = true ∧
      recovery { monthlyRent := 1_200_00, owedToLandlord := 1_200_00 }
        (violated keyOnPaymentCase) (f keyOnPaymentCase.key) = 2_200_00 := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  simp [recovery, h2, h2Gross, h2Penalty, i, violated, f, keyOnPaymentCase]

/-- `omega` does not look through the `Cents` abbreviation, so unfold it first. -/
local macro "cents_omega" : tactic => `(tactic| ((try unfold Cents at *); omega))

/-- The penalty arithmetic: with nothing to offset and no other sums, (h)(2)
gives one month's rent plus $1,000, and an (f) violation adds a month. -/
theorem penalty_amounts (rent : Cents) :
    recovery { monthlyRent := rent } true false = rent + 1_000_00 ∧
    recovery { monthlyRent := rent } true true = 2 * rent + 1_000_00 := by
  simp only [recovery, h2, h2Gross, h2Penalty, i, Bool.true_or, ↓reduceIte,
    Bool.false_eq_true]
  constructor <;> cents_omega

/-- The more the tenant owes the landlord, the less the tenant recovers; never more. -/
theorem offset_antitone (cl : Claim) (v fv : Bool) (o o' : Cents) (h : o ≤ o') :
    recovery { cl with owedToLandlord := o' } v fv ≤ recovery { cl with owedToLandlord := o } v fv := by
  cases v <;> cases fv <;> simp [recovery, h2, h2Gross, h2Penalty, i] <;> cents_omega

/-- The two readings of the offset part exactly when (f) is violated, the tenant
owes the landlord more than the (h)(2) amounts, and the rent is positive. Without
an (f) violation they agree whatever the debt. -/
theorem offset_readings_differ_iff (cl : Claim) (v fv : Bool) :
    recovery cl v fv ≠ recoveryOffsetAll cl v fv ↔
      fv = true ∧ h2Gross cl < cl.owedToLandlord ∧ 0 < cl.monthlyRent := by
  cases v <;> cases fv <;> simp [recovery, recoveryOffsetAll, h2, h2Gross, h2Penalty, i] <;>
    cents_omega

/-- **The text does not say whether the offset reaches the (i) penalty.** Rent
of $1,000, $3,000 owed, key withheld: the tenant recovers $1,000 if the offset
stays inside (h)(2), nothing if it reaches (i). -/
theorem offset_scope_differs :
    ∃ cl : Claim, recovery cl true true = 1_000_00 ∧ recoveryOffsetAll cl true true = 0 :=
  ⟨{ monthlyRent := 1_000_00, owedToLandlord := 3_000_00 },
   by simp [recovery, recoveryOffsetAll, h2, h2Gross, h2Penalty, i]⟩

/-- Notice posted on 2 March 2026 naming the 12th; locks changed on the 5th. -/
def earlyCase : Lockout where
  day := date 2026 3 5
  delinquentRent := 500_00
  notice := some { method := .postedInside, sentDay := date 2026 3 2
                   statedEarliestDay := some (date 2026 3 12) }

/-- **(d)(3)(A) gives two answers for a change before the stated date.** A
notice posted on 2 March stating the 12th as the earliest date, followed by a
lock change on the 5th (after the three-day lead time): permitted if (A) asks only that
a date be stated, not permitted if a change before it shows the notice did not
state the earliest proposed date. -/
theorem stated_date_two_readings :
    lawfulLoose earlyCase = true ∧ lawful earlyCase = false := by decide

/-- The reading chosen in `lawful` is the narrower one: whatever it permits, the
other reading permits too. -/
theorem lawful_le_loose (x : Lockout) (h : lawful x = true) : lawfulLoose x = true := by
  simp only [lawful, lawfulLoose, d3, d3Loose, Bool.and_eq_true] at *
  refine ⟨⟨⟨⟨⟨⟨h.1.1.1.1.1.1, h.1.1.1.1.1.2⟩, h.1.1.1.1.2⟩, ?_⟩, h.1.1.2⟩, h.1.2⟩, h.2⟩
  have h3 := h.1.1.1.2
  revert h3
  cases x.notice with
  | none => simp
  | some n =>
    simp only [d3A, d3ALoose, Bool.and_eq_true]
    cases n.statedEarliestDay <;> simp_all

/-- A permitted lock change; the key arrives 180 minutes after the tenant's call. -/
def lateKeyCase : Lockout where
  day := date 2026 3 7
  delinquentRent := 800_00
  notice := some { method := .mailed, sentDay := date 2026 3 2
                   statedEarliestDay := some (date 2026 3 7) }
  doorNotice := some { access := .phone }
  key := { minutesAfterCall := 180 }

/-- **(f) sets no time for the key.** A key delivered three hours after the
call, under the telephone option: the door notice fails (c)(1), so the section
is violated, but whether (f) is also violated, adding the (i) month's rent,
turns on the reading. -/
theorem late_key_two_readings :
    lawful lateKeyCase = true ∧ c lateKeyCase = false ∧
      recovery { monthlyRent := 800_00 } (violated lateKeyCase) (f lateKeyCase.key) = 1_800_00 ∧
      recovery { monthlyRent := 800_00 } (violated lateKeyCase) (fStrict lateKeyCase)
        = 2_600_00 := by
  have hv : violated lateKeyCase = true := by decide
  have hf : f lateKeyCase.key = false := by decide
  have hs : fStrict lateKeyCase = true := by decide
  refine ⟨by decide, by decide, ?_, ?_⟩ <;>
    simp [recovery, h2, h2Gross, h2Penalty, i, hv, hf, hs]

-- (g): the landlord arrived in time, the tenant was away, the notice was left.
-- Whether the tenant collects the key next morning or never does, nothing is
-- violated and nothing is recovered.
#guard
  let away : KeyFacts :=
    { minutesAfterCall := 900, arrivedTimely := true, tenantAbsent := true,
      leftArrivalNotice := true }
  [away, { away with provided := false }].all fun k =>
    let x := { lateKeyCase with key := k }
    c x && !violated x && !fStrict x &&
      recovery { monthlyRent := 800_00 } (violated x) (f x.key) == 0

-- Turned away at the address or on a further call, or given no (g) notice and no
-- key: (f) is violated and the (i) month's rent is added.
#guard
  let away : KeyFacts :=
    { provided := false, arrivedTimely := true, tenantAbsent := true, leftArrivalNotice := true }
  [{ away with refusedAtAddress := true }, { away with refusedOnLaterCall := true },
      { away with leftArrivalNotice := false }].all fun k =>
    let x := { lateKeyCase with key := k }
    f x.key && recovery { monthlyRent := 800_00 } (violated x) (f x.key) == 2_600_00

/-- If `firstFrom` finds a day, `p` holds on it and it is no earlier than the start. -/
theorem firstFrom_sound (p : Day → Bool) (start : Day) (fuel : Nat) (L : Day)
    (h : firstFrom p start fuel = some L) : p L = true ∧ start ≤ L := by
  simp only [firstFrom] at h
  split at h
  · rename_i hp
    cases h
    exact ⟨hp, Day.le_rollPast _ _ _⟩
  · cases h

/-- The day `earliestLockout` gives meets both (d)(3) and (e). -/
theorem earliestLockout_lawful (sched : Day → DayStatus) (m : Method) (sent L : Day)
    (h : earliestLockout sched m sent = some L) :
    sent.plus (lead m) ≤ L ∧ e sched L = true := by
  have := (firstFrom_sound _ _ _ _ h).1
  simp only [Bool.and_eq_true] at this
  exact ⟨(d3Timely_iff m sent L).mp this.1, this.2⟩

/-- If `firstFrom` finds day `L`, `p` fails on every day from the start up to `L`. -/
theorem firstFrom_least (p : Day → Bool) (start : Day) (fuel : Nat) (L L' : Day)
    (h : firstFrom p start fuel = some L) (h1 : start ≤ L') (h2 : L' < L) : p L' = false := by
  simp only [firstFrom] at h
  split at h
  · cases h
    simpa using Day.rollPast_skips_closed (fun x => !p x) fuel start L' h1 h2
  · cases h

/-- No day between the notice and the day `earliestLockout` gives meets both
(d)(3) and (e): it is the earliest. -/
theorem earliestLockout_least (sched : Day → DayStatus) (m : Method) (sent L L' : Day)
    (h : earliestLockout sched m sent = some L) (h1 : sent ≤ L') (h2 : L' < L) :
    (d3Timely m sent L' && e sched L') = false :=
  firstFrom_least _ _ _ _ _ h h1 h2

/-! ### Worked cases

2 March 2026 is a Monday; the office is closed on Saturdays and Sundays. -/

/-- An office closed on weekends. -/
def weekendClosed (d : Day) : DayStatus := { officeClosed := isWeekend d }

example : (date 2026 3 2).weekday = 0 := by decide
-- Friday, Saturday and Sunday are all barred by (e); Thursday is not.
example : e weekendClosed (date 2026 3 5) = true ∧ e weekendClosed (date 2026 3 6) = false ∧
    e weekendClosed (date 2026 3 7) = false ∧ e weekendClosed (date 2026 3 8) = false := by decide
-- Notice posted Monday: earliest lock change Thursday the 5th.
example : earliestLockout weekendClosed .postedInside (date 2026 3 2) = some (date 2026 3 5) := by
  decide
-- The lead time to the day: posted Monday, a change on Wednesday is a day early.
example : d3Timely .postedInside (date 2026 3 2) (date 2026 3 4) = false ∧
    d3Timely .postedInside (date 2026 3 2) (date 2026 3 5) = true ∧
    d3Timely .mailed (date 2026 3 2) (date 2026 3 6) = false ∧
    d3Timely .mailed (date 2026 3 2) (date 2026 3 7) = true := by decide
-- Notice mailed Monday: the fifth day is a Saturday, so the next Monday, the 9th.
example : earliestLockout weekendClosed .mailed (date 2026 3 2) = some (date 2026 3 9) := by decide
-- Notice posted Tuesday: the third day is a Friday before a closed Saturday, so Monday too.
example : earliestLockout weekendClosed .postedInside (date 2026 3 3) = some (date 2026 3 9) := by
  decide
-- With an office open every day, the bare lead times: 5 and 3 days.
example : earliestLockout (fun _ => {}) .mailed (date 2026 3 4) = some (date 2026 3 9) ∧
    earliestLockout (fun _ => {}) .handDelivered (date 2026 3 4) = some (date 2026 3 7) := by decide
-- (a): a lock removed for a bona fide repair that is not promptly performed.
example : a true true false = true := by decide
-- (b): an exclusion for an emergency under (b)(1) is excused.
example : b true false true false false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `d3A`, `d3`, `lawful`, `violated` and `stated_date_two_readings` depend on this. -/
def statedDateBinds : OpenQuestion where
  sections := [(.PR, "92.0081")]
  question := "Must a lock change under § 92.0081(b)(3) come on or after the earliest date \
    the (d)(3)(A) notice states, or may it come earlier once the (d)(3) lead time has run?"
  assumed := "It must: a change before the stated date means the notice did not state the \
    earliest proposed date, so (d)(3) is unmet (`d3A`, `lawful`), not as in `lawfulLoose`."

theorem statedDateBinds_settled : Settled statedDateBinds := sorry

/-- `c1`, `f`, `violated` and `late_key_two_readings` depend on this. -/
def lateKeyViolatesF : OpenQuestion where
  sections := [(.PR, "92.0081")]
  question := "Is a key delivered more than two hours after the tenant's call to the (c)(1) \
    number a violation of § 92.0081(f), earning the additional penalty of (i), or only a \
    failure of the (c)(1) notice?"
  assumed := "Only a failure of (c)(1) (`c1`); (f) is violated only if no key is provided or \
    it is provided only on payment (`f`), not as in `fStrict`."

theorem lateKeyViolatesF_settled : Settled lateKeyViolatesF := sorry

/-- `gKept`, and through it `f` and `violated`. -/
def uncollectedKeyViolatesF : OpenQuestion where
  sections := [(.PR, "92.0081")]
  question := "A landlord arrives in time with the new key, finds the tenant absent and leaves \
    the § 92.0081(g) notice, and the tenant never collects the key. Has the landlord failed to \
    provide it under (f), earning the additional penalty of (i)?"
  assumed := "No: unless the tenant goes to the stated address, or calls the (c)(1) number \
    again, and is not given the key, the landlord has done what (f) requires (`gKept`, `f`)."

theorem uncollectedKeyViolatesF_settled : Settled uncollectedKeyViolatesF := sorry

/-- `recovery` and `offset_scope_differs` depend on this. -/
def offsetReachesI : OpenQuestion where
  sections := [(.PR, "92.0081")]
  question := "Does the § 92.0081(h)(2) deduction of 'any delinquent rent or other sums for \
    which the tenant is liable' also reduce the additional civil penalty of (i)?"
  assumed := "No: the deduction reduces only the (h)(2) amounts (`recovery`), not as in \
    `recoveryOffsetAll`."

theorem offsetReachesI_settled : Settled offsetReachesI := sorry

end CaseLaw

end TxLaw.Rules.PR.LandlordLockoutRemedies
