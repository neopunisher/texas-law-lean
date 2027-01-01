import TxLaw.Rules.Core

/-!
# Natural Resources Code §§ 91.402–91.403, 91.407(d): when oil and gas proceeds are due, and interest on late payment

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the sale, the grounds for withholding, the payment.
2. **The text, clause by clause** – each subdivision under its own name.
3. **Statements and proofs** – what follows from the text as written.

What is modelled: the deadlines of § 91.402(a) (120 days after the end of the
month of first sale; afterwards the lease's time, or by default 60 days for oil
and 90 days for gas after the end of the month of sale); the withholding grounds
of § 91.402(b) and (e); the bar on a common law contract claim in (b-1); the
small-balance schedules of (f); the start, rate and end of interest under
§ 91.403(a)–(c); the higher rate of § 91.407(d) for a new payor that gave no
notice; the exemption of § 91.405.

What the text leaves open is stated, not settled quietly: whether production
sold in the months right after the first sale is due on its own 60- or 90-day
deadline or with the 120-day first payment (`second_month_readings_differ`);
whether, and from when, § 91.403(a) interest runs once a withholding ground ends
(`resumed_interest_readings_differ`); that "$100 or less" and "less than $100"
in (f) do not meet (`exactly_100_has_no_monthly_right`). Choices made where a
rule of construction settles the point are marked "**A choice:**" (e.g. `b_1`).
The 60/90-day defaults apply only where the lease is silent
(`default_is_not_a_cap`); § 91.403(a) sets no floor on an agreed rate.

Gov't Code § 311.014(b), which carries a period of days past a weekend or holiday,
is applied by `deadlineOn` and, through it, by the interest rules (not to a time a
lease specifies); `deadline` and `deadlineEachMonth` use the unextended day.

Not modelled: the contents of a division order (§ 91.402(c)(1)(A)–(G)) and the
form text of (d) (including its own "$100" accrual clause); (c)(2), (g)–(i);
the words "on a timely basis" in (a) as a limit on a lease's frequency; how
interest is computed from the rate (simple or compound, day count), which
§ 91.403(a) does not say; when in the year an annual remittance under (f) is
due, and how an (f) accumulation interacts with interest (`interestDays` ignores
(f)); who is payor or payee, or an "owner in a producing property" (§ 91.401,
§ 91.402(e)); the Fed rate itself (an input); §§ 91.404 and 91.406 (notice, suit,
attorney's fees); the rest of § 91.407 (what the notice must say and when it is
due: whether a required notice was given is a finding, `noticeGiven`; of (b)'s
timing only the receipt of the payee's address is asked, `addressReceived`); Title 6,
Property Code; Subchapter D, Chapter 52. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.NR.OilGasProceedsTiming

/-! ## 1. Types -/

/-- What was sold. § 91.402(a)(1)–(2) -/
inductive Product where
  | oil | gas
  deriving DecidableEq, Repr

/-- What § 91.402(a) asks about the production sold in one month. -/
structure Sale where
  /-- Oil or gas. (a)(1), (a)(2) -/
  product : Product := .oil
  /-- Last day of "the month of first sale of production from the well". (a) -/
  firstMonthEnd : Day := date 2026 1 31
  /-- Last day of "the calendar month in which" this production is sold. It
  should not precede `firstMonthEnd`; theorems that need that assume it. (a)(1)–(2) -/
  saleMonthEnd : Day := date 2026 1 31
  /-- Days after the end of the month of sale that "a lease or other written
  agreement" allows, if it specifies "the time for payment"; `none` if it does
  not. (a) -/
  leaseDays : Option Nat := none
  deriving DecidableEq, Repr

/-- Where the payee stands on a division order. § 91.402(c)(1), (e) -/
inductive DivisionOrder where
  /-- No division order is holding up payment. -/
  | notAtIssue
  /-- "an owner in a producing property" has refused to sign a division order
  "which includes only the provisions specified in Subsection (c)". (e), second
  sentence. The payee is assumed to be such an owner; that qualifier is not
  tested. **A choice:** an order in the form of (d) is counted here, because (d)
  says it satisfies (c). -/
  | refusedOnlyC
  /-- "an owner in a producing property" will not sign because the order
  "contains provisions in addition to those provisions provided for in this
  section". (e), first sentence -/
  | refusedExtra
  deriving DecidableEq, Repr

/-- The facts § 91.402(b) and (e) ask about. -/
structure Grounds where
  /-- "a dispute concerning title that would affect distribution of payments". (b)(1)(A) -/
  titleDispute : Bool := false
  /-- Reasonable doubt that the payee "has sold or authorized the sale of its
  share". (b)(1)(B)(i) -/
  doubtSold : Bool := false
  /-- Reasonable doubt that the payee "has clear title to the interest in the
  proceeds". (b)(1)(B)(ii) -/
  doubtClearTitle : Bool := false
  /-- "a requirement in a title opinion that places in issue the title,
  identity, or whereabouts of the payee". (b)(1)(C) -/
  titleOpinionRequirement : Bool := false
  /-- "a reasonable request for curative information has been made by the payor". (b)(1)(C) -/
  curativeRequestMade : Bool := false
  /-- The requirement has been "satisfied by the payee". (b)(1)(C) -/
  requirementSatisfied : Bool := false
  /-- A child support lien under Family Code ch. 157 or an order or writ of
  withholding under ch. 158. (b)(2) -/
  childSupport : Bool := false
  /-- (e) -/
  divisionOrder : DivisionOrder := .notAtIssue
  deriving DecidableEq, Repr

/-- The § 91.402(b) ground a payor relies on for withholding; (b-1) turns on it,
since one payment may be withheld on several grounds at once. -/
inductive BGround where
  /-- (b)(1)(A) title dispute -/
  | A
  /-- (b)(1)(B)(i) doubt the payee sold or authorized the sale -/
  | Bi
  /-- (b)(1)(B)(ii) doubt the payee has clear title -/
  | Bii
  /-- (b)(1)(C) unsatisfied title-opinion requirement -/
  | C
  /-- (b)(2) child support lien, order or writ -/
  | two
  deriving DecidableEq, Repr

/-- One payment of proceeds, and what happened to it. -/
structure Payment where
  /-- The production the payment is for. § 91.402(a) -/
  sale : Sale := {}
  /-- § 91.402(b), (e) -/
  grounds : Grounds := {}
  /-- The payment was "withheld or suspended ... because of" the grounds, not
  for some other reason. § 91.403(b) -/
  becauseOfGround : Bool := true
  /-- Day the ground ceased (title settled, order signed, ...); `none` if it
  has not. § 91.402(e) "until such division order is signed"; § 91.403(b) -/
  groundEnded : Option Day := none
  /-- Day the proceeds were paid. § 91.403(a) -/
  paidOn : Day
  /-- Day the proceeds and interest were delivered to the comptroller under
  Title 6, Property Code, if they were. § 91.403(c) -/
  toComptroller : Option Day := none
  /-- Royalties payable to "the board of regents of The University of Texas
  System under a lease of land dedicated to the permanent university fund", or
  to "the General Land Office as provided by Subchapter D, Chapter 52". The
  Chapter 52 qualifier is taken as given, not tested. § 91.405(1)–(2) -/
  exemptRoyalty : Bool := false
  deriving DecidableEq, Repr

/-- What § 91.407 asks about the payor and its notice. -/
structure PayorNotice where
  /-- "Following a change in payor, the new payor shall give written notice":
  this payor is such a new payor. § 91.407(a) -/
  newPayor : Bool := false
  /-- It gave the payee "a notice required by this section", with what (b)
  lists and within its time. § 91.407(a)–(d) -/
  noticeGiven : Bool := false
  /-- The payor has the payee's address: "Upon receipt of payee's address from
  the operator or lessee, the payor must provide the notice". `false` only while
  it has not received it; `true` also for a payor that had it already, as an
  operator may. § 91.407(b) -/
  addressReceived : Bool := true
  deriving DecidableEq, Repr

/-- How long a payor may let a small balance build, shortest first. § 91.402(f) -/
inductive Schedule where
  /-- The deadlines of (a); "monthly" in (f). -/
  | regular
  /-- "annually for the aggregate of up to 12 months' accumulation". -/
  | annual
  /-- "until production ceases or the payor's responsibility for making
  payment for production ceases, whichever occurs first". -/
  | holdUntilCessation
  deriving DecidableEq, Repr

def Schedule.rank : Schedule → Nat
  | .regular => 0 | .annual => 1 | .holdUntilCessation => 2

/-! ## 2. The text, clause by clause -/

/-- § 91.402(a), first sentence: "on or before 120 days after the end of the
month of first sale of production from the well". -/
def a (s : Sale) : Day := s.firstMonthEnd.plus 120

/-- § 91.402(a)(1): "60 days after the end of the calendar month in which
subsequent oil production is sold". -/
def a1 (s : Sale) : Day := s.saleMonthEnd.plus 60

/-- § 91.402(a)(2): "90 days after the end of the calendar month in which
subsequent gas production is sold". -/
def a2 (s : Sale) : Day := s.saleMonthEnd.plus 90

/-- § 91.402(a), second and third sentences: the lease's "frequency of payment"
governs; "if the lease or other agreement does not specify the time for
payment", (a)(1) or (a)(2). **A choice:** the lease's frequency is taken as a
number of days after the end of the month of sale. -/
def aSubsequent (s : Sale) : Day :=
  match s.leaseDays with
  | some d => s.saleMonthEnd.plus d
  | none => match s.product with
    | .oil => a1 s
    | .gas => a2 s

/-- The deadline under § 91.402(a). **A choice:** the first sentence covers
"the proceeds" until the 120-day point, and the subsequent rules apply "after
that time", so production sold in a later month is due on the later of the two.
The other reading is `deadlineEachMonth`; see `second_month_readings_differ`. -/
def deadline (s : Sale) : Day :=
  if s.saleMonthEnd = s.firstMonthEnd then a s else (a s).later (aSubsequent s)

/-- The other reading of § 91.402(a): only production of the month of first
sale gets 120 days; every later month runs on its own (a)(1)/(a)(2)/lease deadline. -/
def deadlineEachMonth (s : Sale) : Day :=
  if s.saleMonthEnd = s.firstMonthEnd then a s else aSubsequent s

/-- `deadline`, with the statute's own day counts carried past a weekend or holiday.
A time a lease specifies is the contract's, not a § 311.014(b) period, and is left
alone. **A choice:** § 91.402(a)'s day counts are periods of days within
§ 311.014(b); see `CaseLaw.proceedsDueOnAWeekend`. -/
def deadlineOn (holiday : Holidays) (s : Sale) : Day :=
  let roll : Day → Day := fun d => d.rollPast fun x => isWeekend x || holiday x
  let later : Day :=
    match s.leaseDays with
    | some d => s.saleMonthEnd.plus d
    | none => roll (aSubsequent s)
  if s.saleMonthEnd = s.firstMonthEnd then roll (a s) else (roll (a s)).later later

/-- § 91.402(b)(1)(B): reasonable doubt as to (i) or (ii). -/
def b1B (g : Grounds) : Bool := g.doubtSold || g.doubtClearTitle

/-- § 91.402(b)(1)(C): a title-opinion requirement "that has not been satisfied
by the payee after a reasonable request for curative information has been made". -/
def b1C (g : Grounds) : Bool :=
  g.titleOpinionRequirement && g.curativeRequestMade && !g.requirementSatisfied

/-- § 91.402(b)(1): "there is" (A), (B) or (C). -/
def b1 (g : Grounds) : Bool := g.titleDispute || b1B g || b1C g

/-- § 91.402(b)(2): child support lien or order or writ of withholding. -/
def b2 (g : Grounds) : Bool := g.childSupport

/-- § 91.402(b): "Payments may be withheld without interest beyond the time
limits set out in Subsection (a) if" (1) or (2). -/
def b (g : Grounds) : Bool := b1 g || b2 g

/-- § 91.402(e): the payor "may withhold payment without interest until such
division order is signed" when the order has only the (c) provisions, but
"shall not withhold payment solely because of" a refusal to sign one with more. -/
def e (g : Grounds) : Bool := g.divisionOrder == .refusedOnlyC

/-- A condition "enumerated in Section 91.402" that lets the payor withhold. -/
def withholdingGround (g : Grounds) : Bool := b g || e g

/-- Whether the § 91.402(b) ground `r` is present on the facts. -/
def holds (g : Grounds) : BGround → Bool
  | .A => g.titleDispute
  | .Bi => g.doubtSold
  | .Bii => g.doubtClearTitle
  | .C => b1C g
  | .two => b2 g

/-- § 91.402(b-1): no common law action for breach of contract "for withholding
payments under Subsection (b) unless, for a dispute concerning the title, the
contract requiring payment specifies otherwise". `true` means the action is
barred. It is tested against the ground the payor relies on (`relied`).
**A choice:** "a dispute concerning the title" is read as (b)(1)(A) only, whose
words ("a dispute concerning title") it repeats; a "reasonable doubt" under
(B)(ii) is a doubt, not a dispute, and (C) is a title-opinion requirement. The
usual rule that a phrase keeps one meaning within a section supports this. -/
def b_1 (g : Grounds) (relied : BGround) (contractSpecifiesOtherwise : Bool) : Bool :=
  holds g relied && !(relied == .A && contractSpecifiesOtherwise)

/-- § 91.402(f), first sentence: annual remittance allowed "if the payor owes
the payee a total amount of $100 or less for production from all oil or gas
wells for which the payor must pay the payee". `owed` is that all-wells total;
the later sentences of (f) say only "owes the payee". **A choice:** `f2`–`f4`
use the same all-wells total, reading those sentences as qualifying the first. -/
def f1 (owed : Cents) : Bool := owed ≤ 100_00

/-- § 91.402(f), second sentence: the payor "may hold accumulated proceeds of less than $10". -/
def f2 (owed : Cents) : Bool := owed < 10_00

/-- § 91.402(f), third sentence: on written request, remit annually "if the
payor owes the payee less than $10". -/
def f3 (owed : Cents) (request : Bool) : Bool := request && owed < 10_00

/-- § 91.402(f), fourth sentence: on written request, remit monthly "if the
payor owes the payee more than $25 but less than $100". -/
def f4 (owed : Cents) (request : Bool) : Bool := request && 25_00 < owed && owed < 100_00

/-- The slowest schedule (f) lets the payor use. **A choice:** "monthly" in the
fourth sentence is read as the deadlines of (a). -/
def schedule (owed : Cents) (request : Bool) : Schedule :=
  if f4 owed request then .regular
  else if f3 owed request then .annual
  else if f2 owed then .holdUntilCessation
  else if f1 owed then .annual
  else .regular

/-- § 91.403(b): (a) "does not apply where payments are withheld or suspended
by a payor ... because of the conditions enumerated in Section 91.402". -/
def s403b (p : Payment) : Bool := withholdingGround p.grounds && p.becauseOfGround

/-- § 91.405: "This subchapter does not apply" to the listed royalties.
**A choice:** in this file the exemption gates only interest (`interestStart`);
`deadline`, `schedule` and `rateBp` take a `Sale`, an amount or a rate and still
compute a result for an exempt royalty. A caller must check `s405` first: for
an exempt royalty those results are not the law. -/
def s405 (p : Payment) : Bool := p.exemptRoyalty

/-- § 91.403(c): interest ends on "delivery of the proceeds and accumulated
interest to the comptroller"; otherwise on payment. -/
def s403c (p : Payment) : Day :=
  match p.toComptroller with
  | some c => p.paidOn.earlier c
  | none => p.paidOn

/-- § 91.403(a): interest runs "beginning at the expiration of those time
limits", the limits as Gov't Code § 311.014(b) extends them (`deadlineOn`), so a
payment on time by that rule carries none. `none`: no interest runs. While a
§ 91.402 ground holds, § 91.402(b) ("withheld without interest") and
§ 91.403(b) stop it.
**A choice:** once the ground ends, the payment is no longer withheld "because
of" it, and interest runs from that day (or from the deadline, if later). The
text does not say this; see `resumed_interest_readings_differ` for the literal
reading of § 91.403(b). A third reading, a fresh (a)(1)/(a)(2)/lease deadline
counted from the day the ground ends, is not encoded. -/
def interestStart (p : Payment) (holiday : Holidays := noHolidays) : Option Day :=
  if s405 p then none
  else if s403b p then p.groundEnded.map (deadlineOn holiday p.sale).later
  else some (deadlineOn holiday p.sale)

/-- § 91.403(b) read literally: (a) "does not apply where payments are withheld
or suspended ... because of the conditions", so a payment once withheld because
of a ground never accrues (a) interest, even after the ground ends. -/
def interestStartLiteral (p : Payment) (holiday : Holidays := noHolidays) : Option Day :=
  if s405 p then none
  else if s403b p then none
  else some (deadlineOn holiday p.sale)

/-- Days on which § 91.403(a) interest accrues. Note: (f) accumulations are not
taken into account; a small balance the payor may lawfully hold under (f) still
shows interest from the (a) deadline here. -/
def interestDays (p : Payment) (holiday : Holidays := noHolidays) : Nat :=
  match interestStart p holiday with
  | some d => daysBetween d (s403c p)
  | none => 0

/-- The same under the literal reading of § 91.403(b). -/
def interestDaysLiteral (p : Payment) (holiday : Holidays := noHolidays) : Nat :=
  match interestStartLiteral p holiday with
  | some d => daysBetween d (s403c p)
  | none => 0

/-- § 91.407(d): a payor obliged to pay § 91.403 interest "that does not give
the payee a notice required by this section".
**A choice:** no notice is "required" until the payor has the payee's address:
(b)'s duty to provide it starts "Upon receipt of payee's address from the
operator or lessee". (a) states the duty "Following a change in payor", to the
"most recent known address", without that condition; see
`CaseLaw.noticeBeforeAddress`. -/
def s407d (n : PayorNotice) : Bool := n.newPayor && n.addressReceived && !n.noticeGiven

/-- § 91.403(a): "two percentage points above the percentage rate charged on
loans to depository institutions by the New York Federal Reserve Bank, unless a
different rate of interest is specified in a written agreement". § 91.407(d)
adds, for a payor that gave no required notice, "two percent more than the rate
provided by that section".
**A choice:** "the rate provided by that section" takes in an agreed rate, since
§ 91.403(a) itself gives way to one, so the two percent is added to it too. The
words could instead mean only the rate the section itself sets; see
`CaseLaw.noticeRateOnAgreedRate`.
**A choice:** "two percent more" is read as two percentage points, not as the
rate times 1.02; see `CaseLaw.noticeRateIncrease`. In basis points. -/
def rateBp (fedBp : Nat) (agreedBp : Option Nat) (notice : PayorNotice := {}) : Nat :=
  agreedBp.getD (fedBp + 200) + (if s407d notice then 200 else 0)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.NR, "91.401"), (.NR, "91.402"), (.NR, "91.403"), (.NR, "91.404"),
   (.NR, "91.405"), (.NR, "91.406"), (.NR, "91.407"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Without a lease term, oil is never due later than gas sold in the same
month. -/
theorem oil_never_later_than_gas (s : Sale) (hl : s.leaseDays = none) :
    deadline { s with product := .oil } ≤ deadline { s with product := .gas } := by
  obtain ⟨p, f, m, l⟩ := s
  subst hl
  simp only [deadline, a, aSubsequent, a1, a2]
  split <;> simp only [Day.le_def, Day.plus, Day.later_n] <;> omega

/-- **Under the `deadline` reading, oil comes due before gas only after a
while.** Without a lease term, oil is due strictly earlier than gas sold in the
same month exactly when that month ends more than 30 days after the month of
first sale; before then the 120-day deadline governs both under that reading.
Under `deadlineEachMonth` it is otherwise: see `oil_before_gas_each_month`. -/
theorem oil_before_gas_iff (s : Sale) (hl : s.leaseDays = none) :
    deadline { s with product := .oil } < deadline { s with product := .gas } ↔
      s.firstMonthEnd.plus 30 < s.saleMonthEnd := by
  obtain ⟨p, f, m, l⟩ := s
  subst hl
  simp only [deadline, a, aSubsequent, a1, a2]
  split
  · rename_i e; subst e; simp only [Day.lt_def, Day.plus]; omega
  · simp only [Day.lt_def, Day.plus, Day.later_n]; omega

/-- Under the `deadlineEachMonth` reading, oil from any month after the month of
first sale is due strictly before gas from that month (60 days against 90).
Together with `oil_before_gas_iff`: whether oil precedes gas in the second
month depends on the reading of (a). -/
theorem oil_before_gas_each_month (s : Sale) (hl : s.leaseDays = none)
    (h : s.saleMonthEnd ≠ s.firstMonthEnd) :
    deadlineEachMonth { s with product := .oil } < deadlineEachMonth { s with product := .gas } := by
  obtain ⟨p, f, m, l⟩ := s
  subst hl
  simp only at h
  simp only [deadlineEachMonth, aSubsequent, a1, a2, h, ↓reduceIte, Day.lt_def, Day.plus]
  omega

/-- The two readings of (a) agree for a later month exactly when its own
deadline does not fall before the 120-day first-sale deadline. -/
theorem readings_agree_iff (s : Sale) (h : s.firstMonthEnd < s.saleMonthEnd) :
    deadline s = deadlineEachMonth s ↔ a s ≤ aSubsequent s := by
  have hne : s.saleMonthEnd ≠ s.firstMonthEnd := fun e => Nat.lt_irrefl _ (e ▸ h)
  simp only [deadline, deadlineEachMonth, hne, ↓reduceIte, Day.later, Day.le_def]
  split
  · simp_all
  · rename_i hn
    exact ⟨fun e => absurd (Nat.le_of_eq (congrArg (fun d : Day => d.n) e)) hn, fun e => absurd e hn⟩

/-- **(a) gives two deadlines for the second month's oil.** First sale in
January 2026; oil sold in February (which ends on the 28th), no lease term. (a)(1)
says 60 days after February, April 29; but the first sentence's 120 days run to
May 31, and the subsequent rules govern "after that time". -/
theorem second_month_readings_differ :
    ∃ s : Sale, deadline s = date 2026 5 31 ∧ deadlineEachMonth s = date 2026 4 29 :=
  ⟨{ product := .oil, firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 2 28 }, by decide⟩

/-- The same holds into the third month: March oil is due on May 30
under (a)(1), still a day before the first-sale deadline. -/
example : deadlineEachMonth { firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 3 31 } = date 2026 5 30 ∧
    deadline { firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 3 31 } = date 2026 5 31 := by decide

/-- **The 60/90-day default is not a cap.** (a)(1)/(a)(2) apply only "if the
lease or other agreement does not specify the time for payment". June gas,
first sale in January: by default due September 28; under a lease allowing 120
days after the month of sale, October 28. Whether "on a timely
basis" limits what a lease may set is not modelled. -/
theorem default_is_not_a_cap :
    deadline { product := .gas, firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 6 30 } = date 2026 9 28 ∧
    deadline { product := .gas, firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 6 30,
               leaseDays := some 120 } = date 2026 10 28 := by decide

/-- (b)(1)(C) is narrower than "a title opinion requirement": without a
reasonable request for curative information, or once the payee has satisfied
the requirement, it is no ground. -/
theorem title_opinion_needs_request :
    b { titleOpinionRequirement := true } = false ∧
    b { titleOpinionRequirement := true, curativeRequestMade := true } = true ∧
    b { titleOpinionRequirement := true, curativeRequestMade := true,
        requirementSatisfied := true } = false := by decide

/-- (e): refusing an order with extra provisions is no ground; refusing an
order with only the (c) provisions is. -/
theorem refusal_depends_on_order :
    withholdingGround { divisionOrder := .refusedExtra } = false ∧
    withholdingGround { divisionOrder := .refusedOnlyC } = true := by decide

/-- The five grounds `BGround` names are exactly (b): there is a (b) ground iff
one of them holds. -/
theorem b_iff_some_ground (g : Grounds) : b g = true ↔ ∃ r, holds g r = true := by
  constructor
  · intro h
    simp only [b, b1, b1B, b2, Bool.or_eq_true] at h
    rcases h with ((h | h | h) | h) | h
    · exact ⟨.A, h⟩
    · exact ⟨.Bi, h⟩
    · exact ⟨.Bii, h⟩
    · exact ⟨.C, h⟩
    · exact ⟨.two, h⟩
  · rintro ⟨r, hr⟩
    cases r <;> simp_all [holds, b, b1, b1B, b2]

/-- **(b-1)'s exception is narrow.** A withholding on a ground that is present
leaves the payee a contract claim only where the payor relies on a (b)(1)(A)
title dispute and the contract specifies otherwise. -/
theorem only_title_dispute_escapes (g : Grounds) (r : BGround) (spec : Bool)
    (hr : holds g r = true) (hb : b_1 g r spec = false) : r = .A ∧ spec = true := by
  cases r <;> cases spec <;> simp_all [b_1]

/-- (b-1) turns on the ground relied on. Title disputed and a child support
lien in force, under a contract that specifies otherwise: withholding for the
title dispute leaves a contract claim; withholding for the lien does not. -/
theorem barred_turns_on_ground_relied_on :
    b_1 { titleDispute := true, childSupport := true } .A true = false ∧
    b_1 { titleDispute := true, childSupport := true } .two true = true := by decide

-- The choice in `b_1`: a (B)(ii) doubt about clear title is not "a dispute
-- concerning the title", so the claim stays barred whatever the contract says.
example : b_1 { doubtClearTitle := true } .Bii true = true := by decide

/-- **Withheld payments accrue no interest.** While a § 91.402 ground for which
the payment is withheld lasts until payment, § 91.403(b) leaves no interest. -/
theorem withheld_accrues_no_interest (p : Payment) (holiday : Holidays) (h : s403b p = true)
    (hend : ∀ d, p.groundEnded = some d → p.paidOn ≤ d) : interestDays p holiday = 0 := by
  have hc : s403c p ≤ p.paidOn := by
    simp only [s403c, Day.le_def]; split
    · rw [Day.earlier_n]; omega
    · exact Nat.le_refl _
  unfold interestDays interestStart
  by_cases h5 : s405 p = true
  · simp [h5]
  · cases hg : p.groundEnded with
    | none => simp [h5, h]
    | some d =>
      have := hend d hg
      simp [h5, h]
      simp only [daysBetween, Day.later_n, Day.le_def] at *; omega

/-- A payment made on or before the deadline, as § 311.014(b) extends it, carries
no interest. -/
theorem on_time_no_interest (p : Payment) (holiday : Holidays)
    (h : p.paidOn ≤ deadlineOn holiday p.sale) : interestDays p holiday = 0 := by
  have hc : s403c p ≤ p.paidOn := by
    simp only [s403c, Day.le_def]; split
    · rw [Day.earlier_n]; omega
    · exact Nat.le_refl _
  unfold interestDays interestStart
  by_cases h5 : s405 p = true
  · simp [h5]
  · by_cases hb : s403b p = true
    · cases hg : p.groundEnded with
      | none => simp [h5, hb]
      | some d => simp [h5, hb]; simp only [daysBetween, Day.later_n, Day.le_def] at *; omega
    · simp [h5, hb]; simp only [daysBetween, Day.le_def] at *; omega

/-- Paying later never means less interest. -/
theorem interest_monotone (p : Payment) (holiday : Holidays) (x y : Day) (h : x ≤ y) :
    interestDays { p with paidOn := x } holiday ≤ interestDays { p with paidOn := y } holiday := by
  obtain ⟨sale, g, bc, ge, paid, tc, ex⟩ := p
  simp only [interestDays, interestStart, s403b, s405, s403c]
  by_cases hw : (withholdingGround g && bc) = true <;> cases ex <;> cases ge <;> cases tc <;> simp [hw, daysBetween, Day.later_n, Day.earlier_n, Day.le_def] at * <;> omega

/-- § 91.403(c): delivery to the comptroller caps the interest, however late
the payee is finally paid. -/
theorem comptroller_caps_interest (p : Payment) (holiday : Holidays) (c : Day)
    (hc : p.toComptroller = some c) :
    interestDays p holiday ≤ daysBetween (deadlineOn holiday p.sale) c := by
  unfold interestDays interestStart
  simp only [s403c, hc]
  by_cases h5 : s405 p = true
  · simp [h5]
  · by_cases hb : s403b p = true
    · cases hg : p.groundEnded with
      | none => simp [h5, hb]
      | some d => simp [h5, hb]; simp only [daysBetween, Day.later_n, Day.earlier_n] at *; omega
    · simp [h5, hb]; simp only [daysBetween, Day.earlier_n] at *; omega

/-- Under the chosen reading no interest accrues for any day a ground was live:
interest counts only from the day the ground ended. -/
theorem no_interest_while_ground_lasts (p : Payment) (holiday : Holidays)
    (h : s403b p = true) (g : Day) (hg : p.groundEnded = some g) :
    interestDays p holiday ≤ daysBetween g (s403c p) := by
  unfold interestDays interestStart
  by_cases h5 : s405 p = true
  · simp [h5]
  · simp [h5, h, hg, daysBetween, Day.later_n]; omega

/-- The literal reading of § 91.403(b) never gives more interest than the choice. -/
theorem literal_le_choice (p : Payment) (holiday : Holidays) :
    interestDaysLiteral p holiday ≤ interestDays p holiday := by
  unfold interestDaysLiteral interestStartLiteral
  by_cases h5 : s405 p = true
  · simp [h5]
  · by_cases hb : s403b p = true
    · simp [h5, hb]
    · simp [interestDays, interestStart, h5, hb]

/-- **Does interest run once a ground ends?** Title disputed past a deadline of
June 1 (May 31 is a Sunday), settled on July 19, paid on September 17. Read so
that the payment stops being withheld "because of" the dispute when it is
settled, 60 days of interest accrue; read literally, § 91.403(b) says (a) "does
not apply" to a payment withheld because of the dispute, and none accrue. The
text does not say which. -/
theorem resumed_interest_readings_differ :
    ∃ p : Payment, interestDays p = 60 ∧ interestDaysLiteral p = 0 :=
  ⟨{ sale := { firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 2 28 },
     grounds := { titleDispute := true }, groundEnded := some (date 2026 7 19), paidOn := date 2026 9 17 }, by decide⟩

/-- With a written request the payee can insist on the regular deadlines
exactly when more than $100 is owed, or more than $25 but less than $100. -/
theorem may_force_regular_iff (owed : Nat) :
    schedule owed true = .regular ↔ 100_00 < owed ∨ (25_00 < owed ∧ owed < 100_00) := by
  unfold schedule f1 f2 f3 f4
  by_cases h1 : 25_00 < owed <;> by_cases h2 : owed < 100_00 <;> by_cases h3 : owed < 10_00 <;>
    by_cases h4 : owed ≤ 100_00 <;> simp [h1, h2, h3, h4] <;> omega

/-- A written request never lets the payor wait longer. -/
theorem request_never_delays (owed : Nat) :
    (schedule owed true).rank ≤ (schedule owed false).rank := by
  unfold schedule f1 f2 f3 f4
  by_cases h1 : 25_00 < owed <;> by_cases h2 : owed < 100_00 <;> by_cases h3 : owed < 10_00 <;>
    by_cases h4 : owed ≤ 100_00 <;> simp [h1, h2, h3, h4, Schedule.rank] <;> omega

/-- **"$100 or less" and "less than $100" do not meet.** A payee owed exactly
$100 can be paid annually and has no right to monthly payment on request; one
owed $99.99 has that right. -/
theorem exactly_100_has_no_monthly_right :
    schedule 100_00 true = .annual ∧ schedule 99_99 true = .regular := by
  simp [schedule, f1, f2, f3, f4]

/-! ### Worked cases -/

-- First sale in January: oil or gas from January is due on May 31.
example : deadline { product := .gas } = date 2026 5 31 := by decide
-- June oil: due 60 days later, August 29 (gas: `default_is_not_a_cap`).
example : deadline { firstMonthEnd := date 2026 1 31, saleMonthEnd := date 2026 6 30 } = date 2026 8 29 := by decide
-- January oil paid on June 30: 29 days of interest from Monday, June 1 (assuming
-- no (f) accumulation).
example : interestDays { paidOn := date 2026 6 30 } = 29 := by decide
-- The same withheld for a child support lien still in force: none.
example : interestDays { paidOn := date 2026 6 30, grounds := { childSupport := true } } = 0 := by decide
-- The same refused only for an order with extra provisions: interest runs.
example : interestDays { paidOn := date 2026 6 30, grounds := { divisionOrder := .refusedExtra } } = 29 := by decide
-- A 180-day lease term does not move the first month's deadline: it governs "after that time".
example : deadline { leaseDays := some 180 } = date 2026 5 31 := by decide
-- A General Land Office royalty: the subchapter does not apply.
example : interestDays { paidOn := date 2027 2 4, exemptRoyalty := true } = 0 := by decide
-- Delivered to the comptroller on July 19, paid the next May 15: 48 days.
example : interestDays { paidOn := date 2027 5 15, toComptroller := some (date 2026 7 19) } = 48 := by decide
-- May 31, 2026 is a Sunday: paid on Monday, no interest; on Tuesday, one day.
#guard interestDays { sale := { product := .gas }, paidOn := date 2026 6 1 } = 0
#guard interestDays { sale := { product := .gas }, paidOn := date 2026 6 2 } = 1
-- If that Monday were a legal holiday, Tuesday would be in time.
#guard interestDays { paidOn := date 2026 6 2 } (fun d => d == date 2026 6 1) = 0
-- Fed rate 4.50%: 6.50% by statute.
example : rateBp 450 none = 650 := by decide
-- An agreed rate of 0% overrides: § 91.403(a) sets no floor on "a different rate".
example : rateBp 450 (some 0) = 0 := by decide
-- A new payor that gave no § 91.407 notice pays two points more, on the statute's
-- rate or an agreed one; having given it, no more.
example : rateBp 450 none { newPayor := true } = 850 ∧
    rateBp 450 (some 1000) { newPayor := true } = 1200 ∧
    rateBp 450 none { newPayor := true, noticeGiven := true } = 650 := by decide
-- Until the new payor has the payee's address, no notice is yet required.
example : rateBp 450 none { newPayor := true, addressReceived := false } = 650 := by decide
-- $8 owed: hold until production ceases; on request, annually.
example : schedule 8_00 false = .holdUntilCessation ∧ schedule 8_00 true = .annual := by decide
-- $20 owed: annually, request or not.
example : schedule 20_00 true = .annual := by decide

/-! ## Weekends and holidays (Gov't Code § 311.014(b)) -/

theorem deadline_le_deadlineOn (holiday : Holidays) (s : Sale) :
    deadline s ≤ deadlineOn holiday s := by
  have ha := LawCore.Day.le_rollPast (fun x => isWeekend x || holiday x) (a s) 31
  have hs : aSubsequent s ≤ (match s.leaseDays with
      | some d => s.saleMonthEnd.plus d
      | none => (aSubsequent s).rollPast fun x => isWeekend x || holiday x) := by
    cases h : s.leaseDays with
    | some d => simp [aSubsequent, h, Day.le_def]
    | none => exact LawCore.Day.le_rollPast _ _ _
  have mono : ∀ x y x' y' : Day, x ≤ x' → y ≤ y' → x.later y ≤ x'.later y' := by
    intro x y x' y' h1 h2
    simp only [Day.le_def, Day.later_n] at *
    omega
  unfold deadline deadlineOn
  split
  · exact ha
  · exact mono _ _ _ _ ha hs

/-- The default 120 days end on Sunday 31 May 2026. -/
example : deadline { product := .gas } = date 2026 5 31 ∧
    deadlineOn noHolidays { product := .gas } = date 2026 6 1 := by decide

namespace CaseLaw

/-- `deadline` (and `deadlineOn`, so `interestStart`); see
`second_month_readings_differ`. -/
def laterMonthDeadline : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "Under § 91.402(a), is production sold in a month after the month of first sale \
    due on its own (a)(1)/(a)(2)/lease deadline, or not before the 120-day first-sale deadline \
    (the later rules applying only 'After that time')?"
  assumed := "The later of the 120-day deadline and the month's own deadline (`deadline`), \
    not the month's own deadline alone (`deadlineEachMonth`)."

/-- `aSubsequent`, and so `deadline` when a lease specifies payment terms. -/
def leaseFrequencyAsDays : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "Under § 91.402(a), second sentence, how is 'the frequency of payment specified \
    in a lease or other written agreement' turned into a due date for a month's production?"
  assumed := "As a number of days after the end of the month of sale (`aSubsequent`, \
    `Sale.leaseDays`)."

/-- `b_1`. -/
def titleDisputeScope : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "Does 'a dispute concerning the title' in § 91.402(b-1) cover only (b)(1)(A), \
    or also a reasonable doubt as to clear title under (b)(1)(B)(ii) or a title-opinion \
    requirement under (b)(1)(C)?"
  assumed := "Only (b)(1)(A) (`b_1` lifts the bar only when the ground relied on is `.A`)."

/-- `b_1`'s `relied` parameter. -/
def b1WhichGround : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "When a payment could be withheld under § 91.402(b) on several grounds at once, \
    does (b-1)'s exception 'for a dispute concerning the title' turn on the ground the payor \
    relied on, or on whether a title dispute exists at all?"
  assumed := "On the ground the payor relied on (`b_1 g relied`)."

/-- `interestStart`, `interestDays`; see `resumed_interest_readings_differ`. -/
def interestAfterGroundEnds : OpenQuestion where
  sections := [(.NR, "91.403"), (.NR, "91.402")]
  question := "Once a § 91.402(b) or (e) ground for withholding ends, does § 91.403(a) \
    interest begin to run, and from when, given § 91.403(b) says (a) 'does not apply where \
    payments are withheld or suspended ... because of the conditions enumerated'?"
  assumed := "Interest runs from the day the ground ends, or from the (a) deadline if later \
    (`interestStart`), not never (`interestStartLiteral`)."

/-- `f2`, `f3`, `f4`, `schedule`. -/
def fAllWellsTotal : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "In § 91.402(f), do the $10 and $25-$100 thresholds of the second to fourth \
    sentences ('owes the payee') measure the same total 'for production from all oil or gas \
    wells' as the first sentence, or something narrower (per well or per property)?"
  assumed := "The same all-wells total (`f1`-`f4` take one `owed`)."

/-- `schedule`. -/
def fMonthlyMeaning : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "Does 'remit payment of proceeds to the payee monthly' in § 91.402(f), fourth \
    sentence, mean on the deadlines of (a), or some other monthly timetable?"
  assumed := "The deadlines of (a) (`schedule` returns `.regular`)."

/-- `DivisionOrder.refusedOnlyC`, `e`. -/
def formDOrderUnderE : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "Does refusing to sign a division order in the form of § 91.402(d) count, under \
    (e), as refusing one 'which includes only the provisions specified in Subsection (c)', \
    although the (d) form contains terms (e.g. the $100 accrual clause) not listed in (c)(1)?"
  assumed := "Yes: (d) says it satisfies (c), so such a refusal is `.refusedOnlyC` and lets \
    the payor withhold without interest (`e`)."

/-- `rateBp`. -/
def noticeRateIncrease : OpenQuestion where
  sections := [(.NR, "91.407"), (.NR, "91.403")]
  question := "In § 91.407(d), is a rate 'two percent more than the rate provided by' § 91.403 \
    that rate plus two percentage points, or that rate increased by two percent of itself?"
  assumed := "Plus two percentage points (`rateBp` adds 200 basis points)."

/-- `rateBp`. -/
def noticeRateOnAgreedRate : OpenQuestion where
  sections := [(.NR, "91.407"), (.NR, "91.403")]
  question := "When a written agreement specifies the interest rate under § 91.403(a), does \
    § 91.407(d) add its two percent to the agreed rate, or does 'the rate provided by that \
    section' mean only the rate the statute itself sets?"
  assumed := "It adds to the agreed rate (`rateBp` adds 200 basis points to either)."

theorem noticeRateOnAgreedRate_settled : Settled noticeRateOnAgreedRate := sorry

/-- `s407d`, and through it `rateBp`. -/
def noticeBeforeAddress : OpenQuestion where
  sections := [(.NR, "91.407")]
  question := "Is a new payor that has not received the payee's address from the operator or \
    lessee already one 'that does not give the payee a notice required by this section' under \
    § 91.407(d), given that (a) requires notice following a change in payor at the most recent \
    known address and (b) starts 'Upon receipt of payee's address'?"
  assumed := "No: no notice is required until the address is received (`s407d`, \
    `PayorNotice.addressReceived`)."

theorem noticeBeforeAddress_settled : Settled noticeBeforeAddress := sorry
theorem laterMonthDeadline_settled : Settled laterMonthDeadline := sorry
theorem leaseFrequencyAsDays_settled : Settled leaseFrequencyAsDays := sorry
theorem titleDisputeScope_settled : Settled titleDisputeScope := sorry
theorem b1WhichGround_settled : Settled b1WhichGround := sorry
theorem interestAfterGroundEnds_settled : Settled interestAfterGroundEnds := sorry
theorem fAllWellsTotal_settled : Settled fAllWellsTotal := sorry
theorem fMonthlyMeaning_settled : Settled fMonthlyMeaning := sorry
theorem formDOrderUnderE_settled : Settled formDOrderUnderE := sorry
theorem noticeRateIncrease_settled : Settled noticeRateIncrease := sorry

/-- `deadlineOn`, and through it `interestStart`. -/
def proceedsDueOnAWeekend : OpenQuestion where
  sections := [(.NR, "91.402")]
  question := "§ 91.402(a) says proceeds are paid 'on or before' a day counted from the \
    month of sale. If that day is a weekend or holiday, does Gov't Code § 311.014(b) allow \
    payment on the next business day without interest?"
  assumed := "Yes: the time limit is extended (`deadlineOn`), and § 91.403(a) interest \
    begins only when the extended limit expires (`interestStart`). The case law has not been \
    searched for this."

def proceedsDueOnAWeekend_statute : StatuteAnswer proceedsDueOnAWeekend where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Nat. Res. Code §§ 1.002, 91.402(a), 91.403(a)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "The 120, 60 and 90 days in § 91.402(a) are periods of days, and Natural Resources Code § \
    1.002 applies chapter 311. Neither 'on or before' nor 'no later than' expressly provides \
    otherwise, so a last day that is a Saturday, Sunday or legal holiday carries to the next \
    business day, and § 91.403(a) interest begins only when the extended limit expires. This \
    does not decide how a time fixed by a lease or other agreement runs."
  changed := false

end CaseLaw

end TxLaw.Rules.NR.OilGasProceedsTiming
