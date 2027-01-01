import TxLaw.Rules.Core

/-!
# Parks and Wildlife Code §§ 76.006, 76.007, 76.017, 76.018, 76.022(b): private oyster bed locations

Written from the official text (current through 2025). Modelled, clause by
clause: who may apply for a certificate of location and the application fee
("$20 or an amount set by the commission, whichever amount is more",
§ 76.006(a), (c)); the 100-acre cap on one location and the 300-acre cap on one
person, with the agent proviso (§ 76.007(a)–(b)); the rent of $6 per acre per
year or a greater amount the commission sets (§ 76.017(a)); the March 1 due
date, the 10 percent late penalty, and termination for failure to pay within 90
days (§ 76.017(b)–(d)); the 15-year term and the $200 renewal fee
(§ 76.018(a), (b)(2)); and, because § 76.017(c)–(d) name it, the $200 sale or
transfer fee of § 76.019(1).

None of §§ 76.006, 76.007, 76.017, 76.018 and 76.019 applies to the program of
certificates of location "for the restoration of natural oyster beds"
(§ 76.022(a)–(b)). `mayTakeLocation` and `RentYear` take that as a fact; every
other definition here speaks only of certificates outside that program.

Days are counted under the Code Construction Act, which § 1.002 applies to this
code: "the first day is excluded and the last day is included", and a period
whose last day is a Saturday, Sunday or legal holiday runs to the next day that
is none of these (Gov't Code § 311.014(a)–(b)). Which days are closed is an
input (`Closed`); this file does not decide which days are legal holidays.

Theorems: a location may be 100 acres but not 101; a person holding 300 acres
cannot take another location of any size outside the restoration program; a
person over that cap may act as agent only for principals holding 300 acres or
less in the aggregate; more than 200 acres needs at least three locations; if a principal's acreage counted as
the agent's own "control", the agent proviso could never apply to the agency it
describes; the proviso never lets an agent take more for himself; the rent is
never below $6 an acre and grows with acreage; for whole-acre locations at the
statutory rate a late year costs exactly $6.60 an acre; an unpaid fee never
ends the lease on or before day 90 after the due date; March 1 plus 90 days is
May 30 in leap and common years alike; in 2026 that day is a Saturday and the
period runs to Monday, June 1; and in 2026, whether rent paid on Monday, March
2 owes a penalty, and with it whether the lease can end, turns on whether the
due date is carried past Sunday, March 1.

Recorded choices, marked **A choice:** below and listed in `CaseLaw`: a fee due
"by March 1" is not carried past a weekend or holiday (§ 311.014(b) speaks of
periods, not due dates; `march1_2026_two_answers`); the late penalty's 90 days
run from the due date of the fee it is charged on (§ 76.017(d) gives the
penalty no due date of its own; `penalty_due_date_matters`); a commission
figure that is not greater than $6 an acre does not displace the $6 rate
(`a17_rent`); the proviso's "300 acres of land" is the same measure as the
first sentence's (`b7_withinCap`); the proviso bars an agent over 300 acres
only for principals holding more than 300 (`b7_mayActAsAgent`); acreage under a
restoration certificate does not count toward a person's 300 acres or his
principals' aggregate (`Holder`); and 10
percent of an amount that is not a whole number of cents is rounded down to the
cent (`c17_lateFee`).

Not modelled: the restoration program's own fees, approval, lease terms, areas
and siting, which commission rules may set (§ 76.022(c)–(d)); the contents of the
application and the survey (§§ 76.006(b), 76.009); the commission's renewal and
auction procedures beyond the $200 fee (§ 76.018(b)(1), (3)–(4), (c));
fractional acres (acreage is in whole acres, though a surveyed location under
§ 76.009 need not be); partial payment; whether a given day is a legal holiday;
who is a "person" or what "control" means beyond the agent proviso. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.PW.OysterLocationLeases

/-! ## 1. Types -/

/-- Who files an application under § 76.006(a). -/
inductive Applicant where
  /-- "Any citizen of the United States" -/
  | citizen
  /-- "any domestic corporation"; § 76.008 also allows only corporations
  "incorporated under the laws of this state" to lease or control. -/
  | domesticCorporation
  /-- Barred by § 76.008 and not named in § 76.006(a). -/
  | foreignCorporation
  /-- Anyone else (for example a person who is not a citizen). -/
  | other
  deriving DecidableEq, Repr

/-- A person's acreage, for § 76.007(b). -/
structure Holder where
  /-- Acres of land covered by water that the person owns, leases, or controls
  "under certificates of location", in the person's own right. (b), first sentence.
  **A choice:** acreage under a restoration certificate is left out, because
  § 76.022(b) says § 76.007 does not apply to that program; see
  `CaseLaw.restorationAcreage`. -/
  ownAcres : Nat := 0
  /-- The aggregate acreage of the persons for whom this person acts as agent.
  (b), second sentence. **A choice:** counted as `ownAcres` is, so restoration
  acreage is left out; see `CaseLaw.restorationAcreage`. -/
  principalsAcres : Nat := 0
  deriving DecidableEq, Repr

/-- The fees § 76.017(c)–(d) name. -/
inductive FeeKind where
  /-- § 76.017(a) -/
  | rental
  /-- § 76.019(1): "transfer" -/
  | transfer
  /-- § 76.019(1): "sale" -/
  | sale
  /-- § 76.018(b)(2) -/
  | renewal
  /-- § 76.017(c) itself; named in (d) but not in (c). -/
  | latePenalty
  deriving DecidableEq, Repr

/-- Which days are a Saturday, Sunday, or legal holiday. Gov't Code § 311.014(b). -/
abbrev Closed := Day → Bool

/-- No day closed: the plain count of § 311.014(a). -/
def noneClosed : Closed := fun _ => false

/-- One year's rent on one location. -/
structure RentYear where
  /-- The year the rent is due in. § 76.017(b) -/
  year : Nat
  /-- Acres "of location". § 76.017(a) -/
  acres : Nat
  /-- An annual payment the commission has set for this location "in lieu of"
  the $6 rate; it governs only if "greater". § 76.017(a) -/
  commissionRent : Option Cents := none
  /-- The due date: "annually by March 1". § 76.017(b) -/
  due : Day := date year 3 1
  /-- The day the rent was paid, if it was. § 76.017(c)–(d) -/
  rentPaid : Option Day := none
  /-- The day the late penalty was paid, if it was. § 76.017(d) -/
  penaltyPaid : Option Day := none
  /-- The certificate is one issued under the program "for the restoration of
  natural oyster beds", to which § 76.017 does not apply. § 76.022(a)–(b) -/
  restoration : Bool := false
  deriving DecidableEq, Repr

/-- March 1, the rental due date of § 76.017(b). -/
def march1 (year : Nat) : Day := date year 3 1

/-! ## 2. The text, clause by clause

`$6` is `6_00` cents. -/

/-- § 76.006(a): "Any citizen of the United States or any domestic corporation
may file a written application". -/
def a6_mayApply : Applicant → Bool
  | .citizen | .domesticCorporation => true
  | _ => false

/-- § 76.006(c): the fee is "$20 or an amount set by the commission, whichever
amount is more". -/
def c6_applicationFee (commission : Option Cents) : Cents :=
  max 20_00 (commission.getD 0)

/-- § 76.007(a): no certificate "for a location that includes more than 100
acres". -/
def a7_mayIssue (acres : Nat) : Bool := acres ≤ 100

/-- § 76.007(b), first sentence: a person "may not own, lease, or control more
than 300 acres ... under certificates of location". Counts the person's own
acreage only; see `b7_mayActAsAgent` and `counting_agency_empties_proviso`. -/
def b7_withinCap (h : Holder) : Bool := h.ownAcres ≤ 300

/-- § 76.007(b), second sentence: "A person who does not own, lease, or control
more than 300 acres of land may act as an agent for persons who, in the
aggregate, own, lease, or control more than 300 acres". The sentence is a
permission about one agency, for principals whose aggregate is over 300 acres.
**A choice:** for that agency its condition is read to bar, by implication, an
agent who himself holds more than 300 acres. For principals holding 300 acres or
less in the aggregate the sentence says nothing, and the agency is not barred,
whatever the agent holds (his own excess is still outside the first sentence,
`b7_withinCap`). See `CaseLaw.overCapAgent`.
**A choice:** the proviso's condition says "300 acres of land", without the
first sentence's "covered by water under certificates of location". It is read
as the same measure, because the proviso qualifies the cap the first sentence
sets; read literally it could count dry land, which nothing else in the section
concerns. See `CaseLaw.provisoAcreage`. -/
def b7_mayActAsAgent (h : Holder) : Bool := h.principalsAcres ≤ 300 || b7_withinCap h

/-- The proviso's condition under the other reading of "control": an agent
controls what his principals hold, so it counts toward his own 300 acres. Used
only to show that this reading leaves the proviso nothing to apply to. -/
def b7_mayActAsAgentCounting (h : Holder) : Bool := h.ownAcres + h.principalsAcres ≤ 300

/-- May this person be issued a new location of `acres`, so far as § 76.007 goes?
(a) for the location, (b) for the person's holdings after it. `restoration`: the
certificate applied for is under the § 76.022 program, to which "Sections ...
76.007 ... do not apply" (§ 76.022(b)), so neither cap stands in the way; limits
the commission's rules under § 76.022(c) may set are not modelled. -/
def mayTakeLocation (h : Holder) (acres : Nat) (restoration : Bool := false) : Bool :=
  restoration ||
    (a7_mayIssue acres && b7_withinCap { h with ownAcres := h.ownAcres + acres })

/-- § 76.017(a): "$6 per acre of location per year", or, "in lieu of that
payment", a "greater amount" the commission sets. The commission's figure is
taken as an annual total for the location; a per-acre rate the commission sets
is represented by multiplying it out, so this is a matter of representation.
**A choice:** a commission figure that is not greater than $6 times the
acreage does not displace the $6 rate (hence `max`). The text lets the
commission set the payment only "in a greater amount"; it does not say what
happens when a figure set for many locations (for example one flat amount) is
lower for some location. Here the $6 rate stands for that location: $500 for a
100-acre location leaves the rent at $600 (see the worked cases).
See `CaseLaw.lowerCommissionFigure`. -/
def a17_rent (acres : Nat) (commission : Option Cents) : Cents :=
  max (6_00 * acres) (commission.getD 0)

/-- § 76.017(b)–(c): rent is due "annually by March 1", and a fee is "not paid
when due" if it was paid after the due day or, still unpaid, once `today` is
past that day. A fee not yet due is not late. **A choice:** the due day is not
carried past a weekend or holiday; Gov't Code § 311.014(b) extends "the last
day of any period", and "by March 1" is a date, not a period. See
`march1_2026_two_answers`. -/
def b17_late (due : Day) (paid : Option Day) (today : Day) : Bool :=
  match paid with
  | none => due < today
  | some p => due < p

/-- § 76.017(c) reaches "any rental, transfer, sale, or renewal fee"; the late
penalty itself is not on the list, so no penalty is charged on a penalty. -/
def c17_bearsPenalty : FeeKind → Bool
  | .latePenalty => false
  | _ => true

/-- § 76.017(c): "a late penalty fee equal to 10 percent of the amount due".
**A choice:** where 10 percent is not a whole number of cents, this rounds down.
The text does not say how to round. For whole-acre locations at the statutory
rate, and for the $200 fees, the amount is a multiple of 10 cents and the
choice never comes into play (`late_rent_exact`). It does for a commission-set
amount, and for a location of fractional acreage (not modelled): 10.01 acres
at $6 is $60.06, and 10 percent of that is 600.6 cents.
See `CaseLaw.lateFeeRounding`. -/
def c17_lateFee (k : FeeKind) (amount : Cents) : Cents :=
  if c17_bearsPenalty k then amount / 10 else 0

/-- What is owed on a fee of kind `k`, with the penalty if it is late. -/
def c17_owed (k : FeeKind) (amount : Cents) (late : Bool) : Cents :=
  amount + (if late then c17_lateFee k amount else 0)

/-- What § 76.017 charges for the year in `y`, as of `today`: the (a) rent for its
acreage and any commission figure, plus the (c) penalty if it was "not paid when
due" (`b17_late`). Nothing on a restoration certificate (§ 76.022(b)): `0` there
says § 76.017 charges nothing, not that the rules under § 76.022(c) set no fee. -/
def rentOwed (y : RentYear) (today : Day) : Cents :=
  if y.restoration then 0
  else c17_owed .rental (a17_rent y.acres y.commissionRent) (b17_late y.due y.rentPaid today)

/-- § 76.017(d) "within 90 days of the due date", counted under § 311.014:
the due date is excluded, day 90 is included, and a closed last day carries
the period to the next open day (Core's `Day.rollPast`). -/
def d17_lastDay (closed : Closed) (due : Day) : Day := (due.plus 90).rollPast closed

/-- § 76.017(d): "The failure to pay ... within 90 days of the due date
terminates the lease": as of `today`, the period has run and the fee was not
paid within it. -/
def d17_unpaidPast (closed : Closed) (due : Day) (paid : Option Day) (today : Day) : Bool :=
  d17_lastDay closed due < today &&
    match paid with
    | none => true
    | some p => d17_lastDay closed due < p

/-- § 76.017(d) for one year's rent, with the late penalty's own due date given
as `penaltyDue`. The text names the penalty in (d) but never says when it is due.
§ 76.017 does not apply to a restoration certificate (§ 76.022(b)). -/
def d17_terminatedWith (closed : Closed) (y : RentYear) (penaltyDue today : Day) : Bool :=
  !y.restoration &&
    (d17_unpaidPast closed y.due y.rentPaid today ||
      (b17_late y.due y.rentPaid today &&
        d17_unpaidPast closed penaltyDue y.penaltyPaid today))

/-- § 76.017(d) for one year's rent. **A choice:** the late penalty's 90 days
run from the due date of the rent it is charged on. See `penalty_due_date_matters`. -/
def d17_terminated (closed : Closed) (y : RentYear) (today : Day) : Bool :=
  d17_terminatedWith closed y y.due today

/-- § 76.018(a): "The term of a rental lease ... is 15 years." -/
def a18_termYears : Nat := 15

/-- § 76.018(b)(2): "payment of a $200 fee due on renewal of the lease". -/
def b2_18_renewalFee : Cents := 200_00

/-- § 76.019(1): "a $200 fee due on the sale or transfer of the lease unless
the lease is inherited". -/
def s19_transferFee (inherited : Bool) : Cents := if inherited then 0 else 200_00

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PW, "76.006"), (.PW, "76.007"), (.PW, "76.008"), (.PW, "76.009"), (.PW, "76.017"),
   (.PW, "76.018"), (.PW, "76.019"), (.PW, "76.022"), (.PW, "1.002"), (.GV, "311.014"),
   (.GV, "662.003")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Fees on application -/

/-- The application fee is never below $20, and a commission figure above $20
is the fee. § 76.006(c). -/
theorem application_fee_floor (c : Option Cents) :
    20_00 ≤ c6_applicationFee c ∧ ∀ x, 20_00 ≤ x → c6_applicationFee (some x) = x := by
  refine ⟨Nat.le_max_left _ _, fun x hx => ?_⟩
  exact Nat.max_eq_right hx

/-! ### Acreage -/

/-- "More than 100 acres" is the bar: 100 acres may be issued, 101 may not. -/
theorem location_cap_edge : a7_mayIssue 100 = true ∧ a7_mayIssue 101 = false := by decide

/-- A person who already holds 300 acres cannot take another location of any
size, however small, outside the § 76.022 restoration program (`restoration`
left at `false`). §§ 76.007(b), 76.022(b). -/
theorem full_holder_cannot_take_more (h : Holder) (acres : Nat)
    (hfull : 300 ≤ h.ownAcres) (hpos : 1 ≤ acres) : mayTakeLocation h acres = false := by
  simp [mayTakeLocation, a7_mayIssue, b7_withinCap]
  omega

/-- A person holding 201 acres can take a 99-acre location but not a 100-acre one. -/
theorem room_left_at_201 :
    mayTakeLocation { ownAcres := 201 } 99 = true ∧
    mayTakeLocation { ownAcres := 201 } 100 = false := by decide

/-- Locations each within (a) hold at most 100 acres apiece. -/
theorem locations_total_le (ls : List Nat) (h : ls.all a7_mayIssue = true) :
    ls.sum ≤ 100 * ls.length := by
  induction ls with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, a7_mayIssue, decide_eq_true_eq] at h
    simp only [List.sum_cons, List.length_cons]
    have := ih h.2
    omega

/-- Holding more than 200 acres takes at least three locations, so reaching
the 300-acre cap of (b) takes at least three certificates under (a). -/
theorem more_than_200_needs_three (ls : List Nat) (h : ls.all a7_mayIssue = true)
    (hbig : 200 < ls.sum) : 3 ≤ ls.length := by
  have := locations_total_le ls h
  omega

/-- **Counting a principal's acreage as the agent's "control" leaves the
proviso nothing to apply to.** The proviso speaks of an agent for persons who
"in the aggregate" hold "more than 300 acres", and admits only an agent who
does not himself "control more than 300 acres". If the principals' acreage
counted as his control, no agent in the case the proviso describes could ever
meet its condition. Read with own acreage only, the proviso does apply to such
an agent (here one with nothing of his own, acting for 1,000 acres). This is
why neither `b7_withinCap` nor `b7_mayActAsAgent` counts a principal's acreage
as the agent's own. -/
theorem counting_agency_empties_proviso :
    (∀ h : Holder, 300 < h.principalsAcres → b7_mayActAsAgentCounting h = false) ∧
    (∃ h : Holder, 300 < h.principalsAcres ∧ b7_mayActAsAgent h = true) := by
  refine ⟨fun h hp => ?_, ⟨{ ownAcres := 0, principalsAcres := 1_000 }, by decide, by decide⟩⟩
  simp [b7_mayActAsAgentCounting]
  omega

/-- **The proviso does not enlarge one's own holdings.** An agent for principals
holding 1,000 acres who himself holds 300 may still act as agent, but may not
take a single further acre for himself. -/
theorem agent_gets_no_extra_acres :
    b7_mayActAsAgent { ownAcres := 300, principalsAcres := 1_000 } = true ∧
    mayTakeLocation { ownAcres := 300, principalsAcres := 1_000 } 1 = false := by decide

/-- Nor does the proviso protect a person over the cap: one holding more than
300 acres of his own may act as agent only for principals who in the aggregate
hold 300 acres or less, an agency the proviso does not speak of. -/
theorem over_cap_agent_only_for_small_principals (h : Holder) (hover : 300 < h.ownAcres) :
    b7_mayActAsAgent h = true ↔ h.principalsAcres ≤ 300 := by
  simp [b7_mayActAsAgent, b7_withinCap]
  omega

-- 301 acres of one's own: agency for principals holding 100 or 300 is not barred; 301 is.
example : b7_mayActAsAgent { ownAcres := 301, principalsAcres := 100 } = true := by decide
example : b7_mayActAsAgent { ownAcres := 301, principalsAcres := 300 } = true := by decide
example : b7_mayActAsAgent { ownAcres := 301, principalsAcres := 301 } = false := by decide
-- A 150-acre restoration certificate: neither cap of § 76.007 applies.
example : mayTakeLocation { ownAcres := 300 } 150 (restoration := true) = true := by decide
example : mayTakeLocation {} 150 = false := by decide

/-! ### Rent and the late penalty -/

/-- The rent is never below $6 an acre, whatever the commission sets. § 76.017(a). -/
theorem rent_at_least_six (acres : Nat) (c : Option Cents) :
    6_00 * acres ≤ a17_rent acres c :=
  Nat.le_max_left _ _

/-- More acres never mean less rent. -/
theorem rent_monotone (a b : Nat) (c : Option Cents) (h : a ≤ b) :
    a17_rent a c ≤ a17_rent b c := by
  simp only [a17_rent]
  dsimp only [Cents] at *
  omega

/-- For a whole-acre location at the statutory rate, a year's rent paid late
costs exactly $6.60 an acre: the rounding choice in `c17_lateFee` never comes
into play here. This says nothing about fractional acreage or commission-set
amounts, where it can (see `c17_lateFee`). § 76.017(a), (c). -/
theorem late_rent_exact (acres : Nat) :
    c17_owed .rental (a17_rent acres none) true = 6_60 * acres := by
  simp [c17_owed, c17_lateFee, c17_bearsPenalty, a17_rent]
  dsimp only [Cents] at *
  omega

/-- No penalty on a penalty: (c) does not list the late penalty fee. -/
theorem no_penalty_on_penalty (amount : Cents) (late : Bool) :
    c17_owed .latePenalty amount late = amount := by
  cases late <;> simp [c17_owed, c17_lateFee, c17_bearsPenalty]

/-- Every fee (c) reaches costs at most 110 percent when late. -/
theorem late_at_most_110 (k : FeeKind) (amount : Cents) :
    c17_owed k amount true * 10 ≤ amount * 11 := by
  cases k <;> simp [c17_owed, c17_lateFee, c17_bearsPenalty] <;> dsimp only [Cents] at * <;> omega

-- The largest location, 100 acres: $600 a year, $660 if late.
example : a17_rent 100 none = 600_00 := by decide
example : c17_owed .rental (a17_rent 100 none) true = 660_00 := by decide
-- A person at the 300-acre cap pays at least $1,800 a year.
example : a17_rent 300 none = 1_800_00 := by decide
-- A commission figure of $500 for a 100-acre location is not "greater", so $600 stands.
example : a17_rent 100 (some 500_00) = 600_00 := by decide
-- A 10-acre location, rent paid on March 2 against the March 1 due date: $66.
example : rentOwed { year := 2026, acres := 10, rentPaid := some (date 2026 3 2) }
    (date 2026 3 2) = 66_00 := by decide
-- The same, paid on the due date: $60.
example : rentOwed { year := 2026, acres := 10, rentPaid := some (date 2026 3 1) }
    (date 2026 3 2) = 60_00 := by decide
-- The 2027 rent, unpaid: $60 while not yet due, $66 once March 1, 2027 has passed.
example : rentOwed { year := 2027, acres := 10 } (date 2026 12 23) = 60_00 := by decide
example : rentOwed { year := 2027, acres := 10 } (date 2027 3 1) = 60_00 := by decide
example : rentOwed { year := 2027, acres := 10 } (date 2027 3 2) = 66_00 := by decide
-- A commission figure of $1,000 for that location, unpaid after the due date: $1,100.
example : rentOwed { year := 2026, acres := 10, commissionRent := some 1_000_00 }
    (date 2026 3 2) = 1_100_00 := by decide
-- A restoration certificate: § 76.017 charges nothing.
example : rentOwed { year := 2026, acres := 10, restoration := true } (date 2026 6 2) = 0 := by
  decide
-- The $200 renewal fee paid late is $220; a sale or transfer, the same; an inheritance, nothing.
example : c17_owed .renewal b2_18_renewalFee true = 220_00 := by decide
example : c17_owed .transfer (s19_transferFee false) true = 220_00 := by decide
example : s19_transferFee true = 0 := by decide

/-- Over a full 15-year term at the statutory rate, one rental a year comes to
$90 an acre. § 76.017(a), § 76.018(a). -/
theorem term_rent (acres : Nat) : a18_termYears * a17_rent acres none = 90_00 * acres := by
  simp [a18_termYears, a17_rent]
  omega

/-! ### The termination day -/

/-- The last day to pay is never before day 90 after the due date: the extension
of § 311.014(b) never shortens the period (`Day.le_rollPast`). -/
theorem last_day_ge (closed : Closed) (due : Day) : due.plus 90 ≤ d17_lastDay closed due :=
  Day.le_rollPast closed (due.plus 90) 31

/-- With no closed day in the way, paying on day 90 after the due date saves
the lease, and paying on day 91 does not. § 76.017(d), § 311.014(a). -/
theorem day_90_saves_day_91_does_not (due : Day) :
    d17_unpaidPast noneClosed due (some (due.plus 90)) (due.plus 1_000) = false ∧
    d17_unpaidPast noneClosed due (some (due.plus 91)) (due.plus 1_000) = true := by
  simp [d17_unpaidPast, d17_lastDay, Day.rollPast, noneClosed, Day.lt_def, Day.plus]

/-- Whatever days are closed, a fee left unpaid never ends the lease on or
before day 90 after its due date, and it has ended it the day after the last
day of the (possibly extended) period. § 76.017(d), § 311.014(a)–(b). -/
theorem unpaid_ends_after_last_day (closed : Closed) (due : Day) :
    d17_unpaidPast closed due none (due.plus 90) = false ∧
    d17_unpaidPast closed due none ((d17_lastDay closed due).plus 1) = true := by
  have h := last_day_ge closed due
  simp only [d17_unpaidPast, Bool.and_true, decide_eq_false_iff_not, decide_eq_true_eq,
    Day.le_def, Day.lt_def] at h ⊢
  exact ⟨Nat.not_lt.mpr h, Nat.lt_succ_self _⟩

/-- March 1 plus 90 days is May 30, in a leap year and a common year alike:
the extra February day moves March 1 and May 30 together. -/
theorem march1_plus_90_is_may30 (year : Nat) :
    (march1 year).plus 90 = date year 5 30 := by
  have h : ((march1 year).plus 90).n = (date year 5 30).n := by simp [march1, Day.plus, Date.date_n]
  exact congrArg LawCore.Day.mk h

/-- 2026, March 1 to June 2: weekends, plus the Gov't Code § 662.003(a)–(b)
holidays in that window: Texas Independence Day, Monday, March 2;
San Jacinto Day, April 21; Memorial Day, May 25. Optional
holidays (§ 662.003(c), e.g. Good Friday) and days outside the window are left
out. Whether every § 662.003 holiday is a "legal holiday" for § 311.014(b) is
not decided here: `last_day_2026` is proved under both calendars, and
`march1_2026_two_answers` gives the extended due date under each. -/
def closed2026 : Closed := fun d =>
  isWeekend d || d == date 2026 3 2 || d == date 2026 4 21 || d == date 2026 5 25

/-- In 2026, day 90 after March 1 is Saturday, May 30; May 31 is a
Sunday; so the period runs to Monday, June 1, which is not a
§ 662.003 holiday. Rent unpaid on June 2, 2026 ends the lease. The same with
weekends alone. -/
theorem last_day_2026 :
    d17_lastDay closed2026 (march1 2026) = date 2026 6 1 ∧
    d17_lastDay isWeekend (march1 2026) = date 2026 6 1 ∧
    d17_terminated closed2026 { year := 2026, acres := 10 } (date 2026 6 1) = false ∧
    d17_terminated closed2026 { year := 2026, acres := 10 } (date 2026 6 2) = true := by decide

/-- **"By March 1" and a closed day: two answers, and the lease can turn on
them.** March 1, 2026 is a Sunday. If § 311.014(b) carries the due
date forward, it goes to Tuesday, March 3 when Texas Independence
Day, March 2, counts as a legal holiday, and to Monday, March 2 on weekends
alone; rent paid on March 2 is on time either way. Read literally
(`b17_late`), the same payment is late and owes the 10 percent penalty. And if
that penalty is never paid, the lease ends on June 2 under the literal reading
(`d17_terminated`), while under the extended reading no penalty is owed and the
lease stands. So both the penalty and, with it, the lease depend on the answer.
See `CaseLaw.march1OnClosedDay`. -/
theorem march1_2026_two_answers :
    let paid := some (date 2026 3 2)
    closed2026 (march1 2026) = true ∧
    (march1 2026).rollPast closed2026 = date 2026 3 3 ∧
    (march1 2026).rollPast isWeekend = date 2026 3 2 ∧
    -- literal reading: late, penalty owed, and the unpaid penalty ends the lease
    b17_late (march1 2026) paid (date 2026 6 2) = true ∧
    d17_terminated closed2026 { year := 2026, acres := 10, rentPaid := paid }
      (date 2026 6 2) = true ∧
    -- extended reading (either calendar): on time, and the lease stands
    b17_late ((march1 2026).rollPast closed2026) paid (date 2026 6 2) = false ∧
    b17_late ((march1 2026).rollPast isWeekend) paid (date 2026 6 2) = false ∧
    d17_terminatedWith closed2026
      { year := 2026, acres := 10, due := date 2026 3 3, rentPaid := paid } (date 2026 3 3)
      (date 2026 6 2) = false ∧
    d17_terminatedWith closed2026
      { year := 2026, acres := 10, due := date 2026 3 2, rentPaid := paid } (date 2026 3 2)
      (date 2026 6 2) = false := by decide

/-- **When the late penalty is due changes whether the lease ends.** Rent due
March 1, 2026 is paid on April 10 and the penalty on June 4. Measured from the
rent's due date, the penalty was paid after May 30 and the lease ended;
measured from the day the rent was paid, it was paid in time. § 76.017(d)
names the penalty but gives it no due date. -/
theorem penalty_due_date_matters :
    let y : RentYear := { year := 2026, acres := 10, rentPaid := some (date 2026 4 10),
                          penaltyPaid := some (date 2026 6 4) }
    d17_terminatedWith noneClosed y (date 2026 3 1) (date 2026 7 19) = true ∧
    d17_terminatedWith noneClosed y (date 2026 4 10) (date 2026 7 19) = false := by decide

/-- Rent paid on time owes no penalty, and nothing about the penalty can end
the lease. -/
theorem on_time_rent_never_terminates (closed : Closed) (y : RentYear) (p today : Day)
    (hp : y.rentPaid = some p) (hon : p ≤ y.due) : d17_terminated closed y today = false := by
  have h90 := last_day_ge closed y.due
  simp only [d17_terminated, d17_terminatedWith, d17_unpaidPast, b17_late, hp]
  simp only [Day.le_def, Day.lt_def, Day.plus] at *
  simp
  omega

/-- A certificate under the § 76.022 restoration program is outside § 76.017:
nothing is charged under it, and no failure to pay ends the lease under (d). -/
theorem restoration_outside_76_017 (closed : Closed) (y : RentYear) (penaltyDue today : Day)
    (h : y.restoration = true) :
    rentOwed y today = 0 ∧ d17_terminatedWith closed y penaltyDue today = false := by
  simp [rentOwed, d17_terminatedWith, h]

example : d17_terminated closed2026 { year := 2026, acres := 10, restoration := true }
    (date 2026 6 2) = false := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `b17_late`, `d17_terminated` and `march1_2026_two_answers` depend on this. -/
def march1OnClosedDay : OpenQuestion where
  sections := [(.PW, "76.017"), (.GV, "311.014")]
  question := "When March 1 falls on a Saturday, Sunday, or legal holiday, is rent paid on \
    the next open day 'paid when due' under § 76.017(b)–(c), by Gov't Code § 311.014(b), \
    and do the 90 days of § 76.017(d) then run from that day?"
  assumed := "No: the due date is March 1 itself (`b17_late`), and the 90 days run from it; \
    only the last day of the 90-day period is extended (`d17_lastDay`)."

/-- `d17_terminated` and `penalty_due_date_matters` depend on this. -/
def latePenaltyDueDate : OpenQuestion where
  sections := [(.PW, "76.017")]
  question := "§ 76.017(d) terminates the lease for failure to pay a late penalty fee \
    'within 90 days of the due date', but (c) gives the penalty no due date. From what \
    day do the 90 days run for the penalty?"
  assumed := "From the due date of the fee the penalty is charged on (`d17_terminated`)."

/-- `c17_lateFee` depends on this, only for amounts not a multiple of 10 cents. -/
def lateFeeRounding : OpenQuestion where
  sections := [(.PW, "76.017")]
  question := "When 10 percent of an amount due under § 76.017(c) is not a whole number of \
    cents (for a commission-set amount, or $6 an acre on a location of fractional acreage), \
    how is the penalty rounded?"
  assumed := "Down to the cent (`c17_lateFee`)."

/-- `a17_rent`, `rent_at_least_six` and `rentOwed` depend on this. -/
def lowerCommissionFigure : OpenQuestion where
  sections := [(.PW, "76.017")]
  question := "§ 76.017(a) lets the commission set the payment 'in a greater amount' in lieu \
    of $6 per acre. If a figure the commission sets is not greater than $6 per acre for some \
    location, does it govern that location?"
  assumed := "No: the $6 rate stands for that location (`a17_rent` takes the greater of the two)."

/-- `b7_withinCap`, `b7_mayActAsAgent` and `agent_gets_no_extra_acres` depend on this. -/
def provisoAcreage : OpenQuestion where
  sections := [(.PW, "76.007")]
  question := "The proviso of § 76.007(b) admits an agent who does not hold 'more than 300 acres \
    of land', without the first sentence's 'covered by water under certificates of location'. \
    Is it the same measure as the first sentence's?"
  assumed := "Yes: own acreage under certificates of location (`b7_mayActAsAgent` uses \
    `b7_withinCap`)."

/-- `b7_mayActAsAgent` and `over_cap_agent_only_for_small_principals` depend on this. -/
def overCapAgent : OpenQuestion where
  sections := [(.PW, "76.007")]
  question := "§ 76.007(b) says a person not over 300 acres 'may act as an agent' for persons \
    who in the aggregate hold more than 300. May a person who holds more than 300 acres act as \
    agent for those persons, or for persons who in the aggregate hold 300 acres or less?"
  assumed := "Not for principals over 300 (by implication from the proviso's condition); yes, so \
    far as this section goes, for principals at 300 or less (`b7_mayActAsAgent`)."

/-- `Holder.ownAcres`, `Holder.principalsAcres`, `mayTakeLocation` and
`b7_mayActAsAgent` depend on this. -/
def restorationAcreage : OpenQuestion where
  sections := [(.PW, "76.007"), (.PW, "76.022")]
  question := "Does acreage a person holds under a restoration certificate of location \
    (§ 76.022) count toward the 300 acres of § 76.007(b) when he applies for, or holds, other \
    certificates, or toward the aggregate of the persons for whom an agent acts?"
  assumed := "No: § 76.022(b) takes that program outside § 76.007 (`Holder.ownAcres` and \
    `Holder.principalsAcres` leave the acreage out)."

theorem march1OnClosedDay_settled : Settled march1OnClosedDay := sorry
theorem latePenaltyDueDate_settled : Settled latePenaltyDueDate := sorry
theorem lateFeeRounding_settled : Settled lateFeeRounding := sorry

def lowerCommissionFigure_statute : StatuteAnswer lowerCommissionFigure where
  citation := "Tex. Parks & Wild. Code § 76.017(a)"
  code := .PW
  sect := "76.017"
  words := "In lieu of that payment, the commission may set the required payment under this section in \
    a greater amount."
  holding := "No. Section 76.017(a) lets the commission set the required payment in place of $6 per acre \
    per year only in a greater amount. A figure that is not greater than $6 per acre for a \
    location therefore does not displace the statutory payment for that location."
  changed := false

theorem provisoAcreage_settled : Settled provisoAcreage := sorry
theorem overCapAgent_settled : Settled overCapAgent := sorry
theorem restorationAcreage_settled : Settled restorationAcreage := sorry

end CaseLaw

end TxLaw.Rules.PW.OysterLocationLeases
