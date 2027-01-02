import TxLaw.Rules.Core

/-!
# Government Code §§ 2251.002, 2251.021–.023, 2251.025, 2251.030: prompt payment

When a payment owed by a governmental entity, by its vendor, and by the
vendor's subcontractor becomes overdue, and the interest that then runs.
Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – the contract, the events that start the clock, the payer.
2. **The text, clause by clause** – each subdivision under its own name inside
   `S002`, `S021`, `S022`, `S023`, `S025`, `S030`.
3. **Statements and proofs** – what follows from the text as written.

What is modelled: the exceptions of § 2251.002(a), and (c) on its own (it is not
fed into (a): `Exempt` has no audit fields); the overdue day of
§ 2251.021(a)–(d) (the 31st day after the later of goods, services or invoice;
the 46th day for once-a-month boards, pre-1987 contracts and § 402.0212 legal
services; renewal as a new contract); the 10-day pass-through of
§§ 2251.022–.023; the start, rate and end of interest under § 2251.025; the
discount rules of § 2251.030(b)–(c).

What the text leaves open is stated, not settled quietly: § 2251.021 gives no
overdue day for a contract executed before July 1, 1986
(`pre_1986_contract_has_no_overdue_day`); when an audit stops being a bona
fide dispute under § 2251.002(c) can be read two ways (`audit_readings_differ`);
§ 2251.025(c)–(e) do not say when interest owed by a subcontractor stops, and
the stop day changes the money (`subcontractor_stop_day_matters`); the rate is
not said to be annual, simple, or on a 365-day year (`day_count_matters`).

Points a rule of construction settles are recorded as choices: (b-1) and (c) of
§ 2251.021 can both reach one contract with different days, and § 311.025(a)
("the statute latest in date of enactment prevails") gives it to (b-1), enacted
in 2019 (`b1_and_c_overlap`); (b-1) took effect September 1, 2019 and is
presumed prospective (§ 311.022), so it is applied only to an invoice received on
or after that day, **a choice** (`S021.b1InForce`); § 311.014(b) against § 2251.022(b)
(`weekend_tenth_day_gives_two_answers`); § 2251.030(c) against § 2251.025(a)
(`discount_interest_can_start_before_overdue`). § 2251.002(a)(1) speaks of "the
political subdivision" though the opening words of (a) speak of any governmental
entity; `S002.a` takes the literal words, as the Austin court of appeals held
in *State v. Mid-South Pavers, Inc.*, 246 S.W.3d 711 (Tex. App.—Austin 2007)
(`CaseLaw.politicalSubdivisionDispute_ruling`); Subchapter D (§ 2251.042(b)–(c),
not modelled) governs the disputes of every governmental entity in any case.

Not modelled: who is a vendor, subcontractor or supplier (§ 2251.001), and the
"appropriate share" of §§ 2251.022–.023 (an input); whether § 311.014(b) moves
an overdue day under § 2251.021, which names a day a payment "is overdue" rather
than the last day of a period; which fiscal year a day falls in and the
published prime rate (inputs); § 2251.026–.029 (who pays and computes interest,
partial payments, the $5 rule of § 2251.026(j)); Subchapter D (§ 2251.042
disputes) and Subchapter E (suspension of performance); § 2251.030(a) and (d),
which state intent and duties without a test. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.GV.PromptPaymentAct

/-! ## 1. Types -/

/-- The governmental entity that owes. § 2251.001(3), (6), (8). -/
inductive Payer where
  | stateAgency
  | politicalSubdivision
  deriving DecidableEq, Repr

/-- What § 2251.021 asks about the contract. -/
structure Contract where
  /-- Who owes the payment. (b), (b-1) -/
  payer : Payer := .stateAgency
  /-- Date the contract was executed. (a), (b), (c) -/
  executed : Day := date 2025 9 1
  /-- Date of the latest renewal, amendment or extension, if any. (d) -/
  renewed : Option Day := none
  /-- The political subdivision's "governing body meets only once a month or
  less frequently". (b) -/
  meetsMonthlyOrLess : Bool := false
  /-- "a contract for legal services described by Section 402.0212". (b-1) -/
  legalServices402 : Bool := false
  deriving DecidableEq, Repr

/-- The events of § 2251.021(a)(1)–(3). The days are those on which the events
happened; the model is used once every event the contract calls for has
happened. Until the invoice is received there is no "later of" and so no
overdue day. Each day is Monday, 5 January 2026 unless given. -/
structure Events where
  /-- The contract is for goods (or partly so). (a)(1) -/
  goods : Bool := true
  /-- "the date the governmental entity receives the goods". (a)(1) -/
  goodsReceived : Day := date 2026 1 5
  /-- The contract is for a service (or partly so). (a)(2) -/
  service : Bool := false
  /-- "the date the performance of the service ... is completed". (a)(2) -/
  serviceCompleted : Day := date 2026 1 5
  /-- "the date the governmental entity receives an invoice". (a)(3), (b-1) -/
  invoiceReceived : Day := date 2026 1 5
  deriving DecidableEq, Repr

/-- Facts § 2251.002(a) asks about. Each is "that causes the payment to be
late" where the text says so. -/
structure Exempt where
  /-- A bona fide dispute between the payer and "a vendor, contractor,
  subcontractor, or supplier about the goods delivered or the service
  performed that causes the payment to be late". (a)(1) -/
  disputeWithPayer : Bool := false
  /-- The same between a vendor and a subcontractor, or a subcontractor and
  its supplier. (a)(2) -/
  disputeDownstream : Bool := false
  /-- Federal contract, grant, regulation or statute prevents timely payment
  with federal funds. (a)(3) -/
  federalBar : Bool := false
  /-- "the invoice is not mailed ... in strict accordance with any instruction
  on the purchase order". (a)(4) -/
  invoiceNotPerInstructions : Bool := false
  deriving DecidableEq, Repr

/-- Who owes an overdue payment, as § 2251.025(c)–(e) sort them. -/
inductive Obligor where
  /-- A political subdivision. (c) -/
  | politicalSubdivision
  /-- A state agency that pays without the comptroller. (d) -/
  | stateAgencyOwn
  /-- A state agency for which the comptroller issues the warrant or transfer. (e) -/
  | stateAgencyComptroller
  /-- A vendor paying a subcontractor. (c), § 2251.022 -/
  | vendor
  /-- A subcontractor paying its supplier. § 2251.023, § 2251.028 -/
  | subcontractor
  deriving DecidableEq, Repr

/-- How a payment went out. -/
structure Paid where
  /-- Day mailed or electronically transmitted; a mailed payment is mailed on
  the day it is postmarked (§ 2251.024). § 2251.025(c), (d)(1) -/
  sent : Day
  /-- The comptroller's distribution date, § 2251.001(1). § 2251.025(e)(1) -/
  distribution : Day := sent
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S002

/-- (a)(1), literally: "a bona fide dispute between **the political
subdivision** and a vendor ...". The opening words of (a) speak of "a payment
made by a governmental entity"; "the political subdivision" has no antecedent,
so this reading reaches only a political subdivision. -/
def a1 (p : Payer) (x : Exempt) : Bool := p == .politicalSubdivision && x.disputeWithPayer

/-- (a)(1), reading "the political subdivision" as the paying governmental entity. -/
def a1Broad (x : Exempt) : Bool := x.disputeWithPayer

/-- (a)(2): dispute between vendor and subcontractor, or subcontractor and supplier. -/
def a2 (x : Exempt) : Bool := x.disputeDownstream

/-- (a)(3): federal terms "prevent the governmental entity from making a timely payment". -/
def a3 (x : Exempt) : Bool := x.federalBar

/-- (a)(4): the invoice is not mailed as the purchase order instructs. -/
def a4 (x : Exempt) : Bool := x.invoiceNotPerInstructions

/-- (a): "Subchapter B does not apply". (a)(1) is read literally (`a1`), as
*State v. Mid-South Pavers* held (`CaseLaw.politicalSubdivisionDispute_ruling`);
`a1Broad` is the other reading. (a) opens "Except as provided by
Subchapter D", and § 2251.042(b)–(c) govern the disputes of any governmental
entity (interest from the § 2251.021 day if the vendor wins, a corrected invoice
on a fresh § 2251.021 clock if the entity wins), so the two readings may not
differ in outcome; Subchapter D is not modelled. -/
def a (p : Payer) (x : Exempt) : Bool := a1 p x || a2 x || a3 x || a4 x

/-- (c), reading the audit as a whole: an audit of a public work "that continues
for more than 60 days after the date of the substantial completion" is never a
bona fide dispute. -/
def cWhole (completion auditEnds : Day) : Bool := completion.plus 60 < auditEnds

/-- (c), reading it day by day: the audit stops counting as a bona fide dispute
once it has continued more than 60 days after substantial completion. -/
def cByDay (completion today : Day) : Bool := completion.plus 60 < today

end S002

namespace S021

/-- "the later of" (a)(1)–(3), over the events the contract calls for. -/
def later (e : Events) : Day :=
  let x := if e.goods then e.invoiceReceived.later e.goodsReceived else e.invoiceReceived
  if e.service then x.later e.serviceCompleted else x

/-- (d): "the renewal, amendment, or extension of a contract executed on or
before September 1, 1993, is considered to be the execution of a new contract".
The date that counts as execution. (d) is silent about later contracts; see
`date_after_1993_does_not_matter`. **A choice:** the renewal is applied to the
payment being modelled; the user must give as `renewed` the renewal in effect
when that payment's obligation arose. (d) calls the renewal "the execution of a
new contract", which more naturally reaches only payments under the renewed
contract, not those that came due under the original before it. -/
def d (k : Contract) : Day :=
  match k.renewed with
  | some r => if k.executed ≤ date 1993 9 1 then r else k.executed
  | none => k.executed

/-- (a): "a contract executed on or after September 1, 1987". -/
def a (k : Contract) : Bool := date 1987 9 1 ≤ d k

/-- (a): "overdue on the 31st day after the later of" the events. -/
def aDay (e : Events) : Day := (later e).plus 31

/-- (b): "a contract executed on or after September 1, 1993, owed by a political
subdivision whose governing body meets only once a month or less frequently". -/
def b (k : Contract) : Bool :=
  date 1993 9 1 ≤ d k && k.payer == .politicalSubdivision && k.meetsMonthlyOrLess

/-- (b): "overdue on the 46th day after the later event". -/
def bDay (e : Events) : Day := (later e).plus 46

/-- (b-1): "a contract for legal services described by Section 402.0212 owed by
a state agency". No date of execution is named. When (b-1) reaches back is
`b1InForce`. -/
def b1 (k : Contract) : Bool := k.payer == .stateAgency && k.legalServices402

/-- (b-1) took effect September 1, 2019 (Acts 2019, ch. 399), and § 311.022
presumes it prospective: a payment invoiced before then keeps the day the rest of
the section gives. **A choice:** (b-1) reaches every invoice received on or after
that day, whatever the date of the contract. The Act's transition clause is not
in the corpus; the other reading reaches only contracts executed on or after that
day (`CaseLaw.b1EffectiveDate`). -/
def b1InForce (e : Events) : Bool := date 2019 9 1 ≤ e.invoiceReceived

/-- (b-1): "overdue on the 46th day after the date the agency receives an invoice". -/
def b1Day (e : Events) : Day := e.invoiceReceived.plus 46

/-- (c): "a contract executed on or after July 1, 1986, and before September 1, 1987". -/
def c (k : Contract) : Bool := date 1986 7 1 ≤ d k && d k < date 1987 9 1

/-- (c): "overdue on the 46th day after the later event". -/
def cDay (e : Events) : Day := (later e).plus 46

/-- The overdue day under § 2251.021, or `none` if no subdivision reaches the
contract. (a) yields to the rest ("Except as otherwise provided by this
section"). (b-1) is applied only when in force (`b1InForce`).
**A choice:** where (b-1) and (c) both apply (`b1_and_c_overlap`),
(b-1) is taken. Neither subdivision names the other, but § 311.025(a) settles an
irreconcilable conflict: "the statute latest in date of enactment prevails", and
(b-1) was added in 2019 (Acts 2019, ch. 399); § 311.026 (the special provision
prevails) leans the same way. -/
def overdue (k : Contract) (e : Events) : Option Day :=
  if b1 k && b1InForce e then some (b1Day e)
  else if b k then some (bDay e)
  else if c k then some (cDay e)
  else if a k then some (aDay e)
  else none

end S021

namespace S022

/-- (a): the vendor "shall pay a subcontractor the appropriate share ... not
later than the 10th day after the date the vendor receives the payment". -/
def a (received paid : Day) : Bool := paid ≤ received.plus 10

/-- (b): "The appropriate share is overdue on the 11th day after the date the
vendor receives the payment." True if the share is overdue when paid.
**A choice:** the 11th day is not moved by § 311.014(b) even when (a)'s 10th
day is (`weekend_tenth_day_gives_two_answers`). § 311.026(a) asks first that
both be given effect, as `bHarmonized` does; the model instead takes (b)
unextended, as § 311.026(b) would if the conflict were irreconcilable. -/
def b (received paid : Day) : Bool := received.plus 11 ≤ paid

end S022

namespace S023

/-- (a): the subcontractor shall pay its supplier "not later than the 10th day
after the date the subcontractor receives the payment". -/
def a (received paid : Day) : Bool := paid ≤ received.plus 10

/-- (b): "overdue on the 11th day after the date the subcontractor receives the
payment". **A choice:** as for `S022.b`, the 11th day is taken unextended by
§ 311.014(b), not harmonized with an extended 10th day under § 311.026(a). -/
def b (received paid : Day) : Bool := received.plus 11 ≤ paid

end S023

/-- § 311.014(b): a day on which a period may not end, "a Saturday, Sunday, or
legal holiday". -/
def closed (hol : Holidays) (x : Day) : Bool := isWeekend x || hol x

/-- § 2251.022(a) with § 311.014(b) applied to its "10th day". Chapter 311
applies to this code (§ 311.002(1)). The search for an open day (`Day.rollPast`)
looks at most 30 days ahead. -/
def a022with311 (hol : Holidays) (received paid : Day) : Bool :=
  paid ≤ (received.plus 10).rollPast (closed hol) 30

/-- § 2251.022(b) harmonized with the extended (a) under § 311.026(a): the share
is overdue on the day after the extended 10th day. Not the model's choice. -/
def bHarmonized (hol : Holidays) (received paid : Day) : Bool :=
  ((received.plus 10).rollPast (closed hol) 30).plus 1 ≤ paid

namespace S025

/-- (b): the rate, in basis points, "equal to the sum of: (1) one percent; and
(2) the prime rate as published in the Wall Street Journal on the first day of
July of the preceding fiscal year that does not fall on a Saturday or Sunday".
`primeBp` is that published rate, an input. -/
def b (primeBp : Nat) : Nat := 100 + primeBp

/-- (c)–(e): the day interest stops, or `none` where the text does not say.
(c): the political subdivision "or vendor mails or electronically transmits the
payment"; (d)(1): the state agency mails or transmits it; (e)(1): "its
distribution date". A subcontractor is not named. -/
def stop : Obligor → Paid → Option Day
  | .politicalSubdivision, p => some p.sent
  | .vendor, p => some p.sent
  | .stateAgencyOwn, p => some p.sent
  | .stateAgencyComptroller, p => some p.distribution
  | .subcontractor, _ => none

/-- **A choice:** a subcontractor's interest stops when it mails or transmits
the payment, as a vendor's does under (c). § 2251.028 makes it owe interest
("shall pay interest as a payment is overdue"), which suggests interest runs
until it pays, but not whether mailing or receipt is the payment
(`subcontractor_stop_day_matters`). -/
def stopChosen (w : Obligor) (p : Paid) : Day := (stop w p).getD p.sent

/-- (a): "A payment begins to accrue interest on the date the payment becomes
overdue." Days accrued up to the stop day. **A choice:** counted by § 311.014(a),
first day excluded and last included, so a payment sent on the overdue day
accrues none. (d)(2) and (e)(2): no day is taken out while a payment law
prohibits payment. -/
def days (overdue stopDay : Day) : Nat := daysBetween overdue stopDay

/-- Interest in cents. **A choice:** the text gives a rate but not its period,
nor simple or compound, nor the length of a year; this takes a simple annual
rate on a 365-day year, rounded down to the cent. -/
def interest (principal rateBp n : Nat) : Cents := principal * rateBp * n / (10000 * 365)

/-- The same on a 360-day year, for `day_count_matters`. -/
def interest360 (principal rateBp n : Nat) : Cents := principal * rateBp * n / (10000 * 360)

/-- Interest owed on an overdue payment. -/
def accrued (w : Obligor) (principal primeBp : Nat) (overdue : Day) (p : Paid) : Cents :=
  interest principal (b primeBp) (days overdue (stopChosen w p))

end S025

namespace S030

/-- (b): "may not take an early payment discount ... unless the governmental
entity makes a full payment within the discount period". `expires` is the last
day of the discount period. -/
def b (fullPayment : Bool) (paidDay expires : Day) : Bool := fullPayment && paidDay ≤ expires

/-- (c): "If a governmental entity takes an early payment discount later, the
unpaid balance accrues interest beginning on the date the discount offer
expires." The day interest on the balance begins. -/
def c (expires : Day) : Day := expires

/-- Interest on the discount wrongly taken, under (c), to the day the balance is
sent. **A choice:** (c) prefers to § 2251.025(a), as the special provision
(§ 311.026); rate and day count as in `S025`. -/
def balanceInterest (balance primeBp : Nat) (expires sent : Day) : Cents :=
  S025.interest balance (S025.b primeBp) (S025.days (c expires) sent)

end S030

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.GV, "2251.001"), (.GV, "2251.002"), (.GV, "2251.003"), (.GV, "2251.004"),
   (.GV, "2251.021"), (.GV, "2251.022"), (.GV, "2251.023"), (.GV, "2251.024"),
   (.GV, "2251.025"), (.GV, "2251.026"), (.GV, "2251.027"), (.GV, "2251.028"),
   (.GV, "2251.029"), (.GV, "2251.030"), (.GV, "2251.042"), (.GV, "2251.043"),
   (.GV, "2251.051"), (.GV, "2251.052"), (.GV, "2251.053"), (.GV, "2251.054"),
   (.GV, "311.001"), (.GV, "311.002"), (.GV, "311.003"), (.GV, "311.005"),
   (.GV, "311.014"), (.GV, "311.022"), (.GV, "311.025"), (.GV, "311.026"), (.GV, "311.031"),
   (.GV, "402.0212")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 2251.021: the overdue day -/

theorem invoice_le_later (e : Events) : e.invoiceReceived ≤ S021.later e := by
  unfold S021.later
  cases e.goods <;> cases e.service <;>
    simp only [Day.later, Bool.false_eq_true, ite_true, ite_false, Day.le_def] <;>
    (repeat' split) <;> omega

/-- The later-of rule is monotone: if no event happens earlier, the later event
is no earlier. -/
theorem later_monotone (e e' : Events) (hg : e.goods = e'.goods) (hs : e.service = e'.service)
    (h1 : e.goodsReceived ≤ e'.goodsReceived) (h2 : e.serviceCompleted ≤ e'.serviceCompleted)
    (h3 : e.invoiceReceived ≤ e'.invoiceReceived) : S021.later e ≤ S021.later e' := by
  unfold S021.later
  rw [hg, hs]
  simp only [Day.le_def] at h1 h2 h3 ⊢
  cases e'.goods <;> cases e'.service <;>
    simp only [Day.later, Bool.false_eq_true, ite_true, ite_false, Day.le_def] <;>
    (repeat' split) <;> omega

/-- Delaying any event never makes a payment overdue sooner, whichever
subdivision of § 2251.021 governs, except that delaying a legal services invoice
past the start of (b-1) can (`b1_start_can_bring_day_earlier`): hence `hf`. -/
theorem overdue_monotone (k : Contract) (e e' : Events) (hg : e.goods = e'.goods)
    (hs : e.service = e'.service) (h1 : e.goodsReceived ≤ e'.goodsReceived)
    (h2 : e.serviceCompleted ≤ e'.serviceCompleted) (h3 : e.invoiceReceived ≤ e'.invoiceReceived)
    (hf : S021.b1 k = true → S021.b1InForce e = S021.b1InForce e')
    (x y : Day) (hx : S021.overdue k e = some x) (hy : S021.overdue k e' = some y) : x ≤ y := by
  have hl := later_monotone e e' hg hs h1 h2 h3
  have h1b : (S021.b1 k && S021.b1InForce e') = (S021.b1 k && S021.b1InForce e) := by
    cases h : S021.b1 k
    · rfl
    · rw [hf h]
  unfold S021.overdue at hx hy
  rw [h1b] at hy
  simp only [Day.le_def] at h3 hl ⊢
  cases hb1 : (S021.b1 k && S021.b1InForce e) <;> cases hb : S021.b k <;>
    cases hc : S021.c k <;> cases ha : S021.a k <;>
    simp [hb1, hb, hc, ha, S021.aDay, S021.bDay, S021.b1Day, S021.cDay] at hx hy <;>
    subst hx <;> subst hy <;> simp only [Day.plus] <;> omega

/-- Where (b-1) begins, a later invoice can mean an earlier overdue day. Services
completed 2 December 2019 under a 2018 legal services contract: invoiced 31
August 2019, (a) counts 31 days from the completion (2 January 2020); invoiced a
day later, (b-1) counts 46 days from the invoice (17 October 2019). -/
theorem b1_start_can_bring_day_earlier :
    let k : Contract := { executed := date 2018 1 10, legalServices402 := true }
    let e : Events := { goods := false, service := true, serviceCompleted := date 2019 12 2,
                        invoiceReceived := date 2019 8 31 }
    S021.overdue k e = some (date 2020 1 2) ∧
    S021.overdue k { e with invoiceReceived := date 2019 9 1 } = some (date 2019 10 17) := by
  decide

-- (b-1) does not reach back: invoiced in March 2018, the payment is overdue on the
-- 31st day under (a), not the 46th.
#guard S021.overdue { executed := date 2018 1 10, legalServices402 := true }
    { goods := false, service := true, serviceCompleted := date 2018 3 1,
      invoiceReceived := date 2018 3 5 } = some (date 2018 4 5)
-- A 1987 contract invoiced in 1987: (c), not (b-1).
#guard S021.overdue { executed := date 1987 1 15, legalServices402 := true }
    { goods := false, service := true, serviceCompleted := date 1987 3 12,
      invoiceReceived := date 1987 3 2 } = some (date 1987 4 27)
-- The same 2018 contract, invoiced on the day (b-1) took effect: the 46th day.
#guard S021.overdue { executed := date 2018 1 10, legalServices402 := true }
    { invoiceReceived := date 2019 9 1, goodsReceived := date 2019 9 1 } = some (date 2019 10 17)

/-- Whatever subdivision governs, the overdue day is at most the 46th day after
the later event. -/
theorem overdue_at_most_46 (k : Contract) (e : Events) (o : Day)
    (h : S021.overdue k e = some o) : o ≤ (S021.later e).plus 46 := by
  have := invoice_le_later e
  unfold S021.overdue at h
  simp only [Day.le_def] at this ⊢
  cases hb1 : (S021.b1 k && S021.b1InForce e) <;> cases hb : S021.b k <;> cases hc : S021.c k <;> cases ha : S021.a k <;>
    simp [hb1, hb, hc, ha, S021.aDay, S021.bDay, S021.b1Day, S021.cDay] at h <;>
    subst h <;> simp only [Day.plus] <;> omega

/-- **§ 2251.021 gives no overdue day for a contract executed before July 1,
1986**, unless it is a legal services payment (b-1) reaches or the contract has
been renewed, amended or extended. (a) starts at September 1, 1987, (c) at July 1, 1986. -/
theorem pre_1986_contract_has_no_overdue_day :
    ∃ k : Contract, ∀ e, S021.overdue k e = none :=
  ⟨{ executed := date 1985 6 1 }, fun _ => rfl⟩

/-- (d) treats a renewal of an old contract as a new execution: a 1990 contract
of a once-a-month board moves from the 31st to the 46th day when renewed in 1995. -/
theorem renewal_can_lengthen :
    let k : Contract := { payer := .politicalSubdivision, executed := date 1990 1 15,
                          meetsMonthlyOrLess := true }
    let e : Events := { invoiceReceived := date 1995 6 1, goodsReceived := date 1995 6 1 }
    S021.overdue k e = some (date 1995 7 2) ∧
    S021.overdue { k with renewed := some (date 1995 3 1) } e = some (date 1995 7 17) := by
  decide

/-- (d) speaks only of contracts executed on or before September 1, 1993. For a
contract executed after that day, neither a renewal (whatever its date) nor the
execution date itself changes the overdue day. -/
theorem date_after_1993_does_not_matter (k : Contract) (e : Events) (x y : Day)
    (r : Option Day) (hx : date 1993 9 1 < x) (hy : date 1993 9 1 < y) :
    S021.overdue { k with executed := x, renewed := r } e
      = S021.overdue { k with executed := y, renewed := r } e := by
  have hd : ∀ z : Day, date 1993 9 1 < z → S021.d { k with executed := z, renewed := r } = z := by
    intro z hz
    cases r with
    | none => rfl
    | some _ => simp [S021.d, show ¬ z ≤ date 1993 9 1 from Nat.not_le.mpr hz]
  have h87 : date 1987 9 1 ≤ date 1993 9 1 := by decide
  have h1 : date 1987 9 1 ≤ x := Nat.le_trans h87 (Nat.le_of_lt hx)
  have h2 : date 1987 9 1 ≤ y := Nat.le_trans h87 (Nat.le_of_lt hy)
  have h3 : date 1993 9 1 ≤ x := Nat.le_of_lt hx
  have h4 : date 1993 9 1 ≤ y := Nat.le_of_lt hy
  have h5 : ¬ x < date 1987 9 1 := Nat.not_lt.mpr h1
  have h6 : ¬ y < date 1987 9 1 := Nat.not_lt.mpr h2
  simp [S021.overdue, S021.b1, S021.b, S021.c, S021.a, hd x hx, hd y hy, h1, h2, h3, h4, h5, h6]

/-- A once-a-month board gets 15 more days than (a) gives. -/
theorem once_a_month_gets_15_more_days (k : Contract) (e : Events) (hb : S021.b k = true) :
    S021.overdue k e = some ((S021.aDay e).plus 15) := by
  have hp : k.payer = .politicalSubdivision := by
    simp only [S021.b, Bool.and_eq_true, beq_iff_eq] at hb
    exact hb.1.2
  have : S021.b1 k = false := by simp [S021.b1, hp]
  simp [S021.overdue, this, hb, S021.aDay, S021.bDay, Day.plus]

/-- **(b-1) and (c) can both reach one contract and give different days; the
later-enactment rule resolves it.** A legal services contract a state agency
executed in January 1987, invoiced on 2 March 2020 for services completed on
12 March: (b-1) counts from the invoice (17 April), (c) from the later event
(27 April).
§ 311.025(a) gives the point to (b-1), enacted in 2019, and `overdue` follows
it. The class is small: contracts of 1986–87 not since renewed, invoiced from
September 2019. -/
theorem b1_and_c_overlap :
    ∃ (k : Contract) (e : Events), S021.b1 k = true ∧ S021.b1InForce e = true ∧ S021.c k = true ∧
      S021.b1Day e = date 2020 4 17 ∧ S021.cDay e = date 2020 4 27 ∧
      S021.overdue k e = some (date 2020 4 17) :=
  ⟨{ executed := date 1987 1 15, legalServices402 := true },
   { goods := false, service := true, serviceCompleted := date 2020 3 12,
     invoiceReceived := date 2020 3 2 }, by decide⟩

/-- The two agree whenever the invoice is the later event. -/
theorem b1_c_agree_when_invoice_last (e : Events) (h : S021.later e = e.invoiceReceived) :
    S021.b1Day e = S021.cDay e := by
  simp [S021.b1Day, S021.cDay, h]

/-! ### §§ 2251.022–.023: passing the payment down -/

/-- "Not later than the 10th day" and "overdue on the 11th day" draw the same
line, for the vendor. -/
theorem vendor_deadline_two_ways (r p : Day) : S022.a r p = !S022.b r p := by
  simp only [S022.a, S022.b]
  by_cases h : p ≤ r.plus 10 <;> simp [h] <;> simp only [Day.le_def, Day.plus] at * <;> omega

/-- And for the subcontractor. -/
theorem subcontractor_deadline_two_ways (r p : Day) : S023.a r p = !S023.b r p := by
  simp only [S023.a, S023.b]
  by_cases h : p ≤ r.plus 10 <;> simp [h] <;> simp only [Day.le_def, Day.plus] at * <;> omega

/-- **With § 311.014(b), the two lines part.** A vendor paid on Wednesday,
4 March 2026: the 10th day, 14 March, is a Saturday, so § 311.014(b) carries the
time to pay to Monday, 16 March, unless that is a legal holiday; but (b) makes the
share overdue on 15 March. A payment on Monday is timely under (a) and overdue
under (b). § 311.026(a) asks first that the two be construed so that effect is
given to both, for example by reading the overdue day as the day after the
extended deadline (`bHarmonized`, under which the Monday payment is on time).
**A choice:** the model takes (b) unextended, as § 311.026(b) would if the
conflict were irreconcilable. -/
theorem weekend_tenth_day_gives_two_answers (hol : Holidays) (h : hol (date 2026 3 16) = false) :
    a022with311 hol (date 2026 3 4) (date 2026 3 16) = true ∧
    S022.b (date 2026 3 4) (date 2026 3 16) = true ∧
    bHarmonized hol (date 2026 3 4) (date 2026 3 16) = false := by
  have h1 : closed hol ((date 2026 3 4).plus 10) = true := rfl
  have h2 : closed hol (((date 2026 3 4).plus 10).plus 1) = true := rfl
  have e : (((date 2026 3 4).plus 10).plus 1).plus 1 = date 2026 3 16 := rfl
  have h3 : closed hol (date 2026 3 16) = false := by rw [closed, h]; rfl
  have hr : ((date 2026 3 4).plus 10).rollPast (closed hol) 30 = date 2026 3 16 := by
    simp only [Day.rollPast, h1, h2, e, h3, ite_true, Bool.false_eq_true, ite_false]
  rw [a022with311, bHarmonized, hr]
  decide

/-- The harmonized reading draws one line: a payment is timely under the
extended (a) exactly when it is not overdue under `bHarmonized`. -/
theorem harmonized_two_ways (hol : Holidays) (r p : Day) :
    a022with311 hol r p = !bHarmonized hol r p := by
  simp only [a022with311, bHarmonized]
  by_cases h : p ≤ (r.plus 10).rollPast (closed hol) 30 <;> simp [h] <;>
    simp only [Day.le_def, Day.plus] at * <;> omega

/-- **The chain composes, when no payment spends time in transit.** `g` is the
day the vendor *receives* the entity's payment and `v` the day the subcontractor
*receives* the vendor's. If the vendor receives before the payment is overdue,
pays within 10 days and the subcontractor receives it that day, and the
subcontractor pays within 10 days, it pays its supplier by the 65th day after the
later event of § 2251.021(a). The bound does not hold if the entity only mails
before the payment is overdue and the payments then take days to arrive:
§ 2251.025(c)–(e) stop the entity's interest without regard to receipt (on
mailing or transmittal, or on the comptroller's distribution date), while the
10-day clocks of §§ 2251.022–.023 start at receipt (see the second example
below). -/
theorem supplier_paid_within_65_days (k : Contract) (e : Events) (o g v s : Day)
    (ho : S021.overdue k e = some o) (hg : g < o) (hv : S022.a g v = true)
    (hs : S023.a v s = true) : s ≤ (S021.later e).plus 65 := by
  have := overdue_at_most_46 k e o ho
  simp [S022.a, S023.a] at hv hs
  simp only [Day.le_def, Day.lt_def, Day.plus] at *
  omega

/-- The bound is reached: the later event on 5 January 2026, a once-a-month board
paying on the 45th day after it (19 February), a vendor on the 55th (1 March), a
subcontractor on the 65th (11 March). -/
example : S021.overdue { payer := .politicalSubdivision, meetsMonthlyOrLess := true } {}
      = some (date 2026 2 20) ∧
    S022.a (date 2026 2 19) (date 2026 3 1) = true ∧ S023.a (date 2026 3 1) (date 2026 3 11) = true ∧
    (date 2026 1 5).plus 65 = date 2026 3 11 := by
  decide

/-- Four days in the mail on each of the first two legs: the board mails on 19
February (in time), the vendor receives on the 23rd and pays on 5 March, the
subcontractor receives on 9 March and pays on the 19th. Both pass-throughs are
timely, and the supplier's share leaves on the 73rd day, not by the 65th. -/
example : S025.stopChosen .politicalSubdivision { sent := date 2026 2 19 } < date 2026 2 20 ∧
    S022.a (date 2026 2 23) (date 2026 3 5) = true ∧ S023.a (date 2026 3 9) (date 2026 3 19) = true ∧
    (date 2026 1 5).plus 73 = date 2026 3 19 ∧ (date 2026 1 5).plus 65 < date 2026 3 19 := by
  decide

/-! ### § 2251.025: interest -/

/-- **Interest is zero when paid on time**: nothing accrues if the payment goes
out before the overdue day, nor (by the § 311.014(a) count chosen in `S025.days`)
on the overdue day itself. -/
theorem on_time_no_interest (w : Obligor) (principal primeBp : Nat) (o : Day) (p : Paid)
    (h : S025.stopChosen w p ≤ o) : S025.accrued w principal primeBp o p = 0 := by
  have h0 : daysBetween o (S025.stopChosen w p) = 0 := Nat.sub_eq_zero_of_le h
  simp [S025.accrued, S025.interest, S025.days, h0]

/-- Paying later never lowers the interest. -/
theorem interest_monotone (principal rate : Nat) (o s₁ s₂ : Day) (h : s₁ ≤ s₂) :
    S025.interest principal rate (S025.days o s₁) ≤ S025.interest principal rate (S025.days o s₂) := by
  unfold S025.interest S025.days
  apply Nat.div_le_div_right
  apply Nat.mul_le_mul_left
  exact Nat.sub_le_sub_right h _

/-- **The text does not say when a subcontractor's interest stops, and it
matters.** § 2251.028 makes a subcontractor "pay interest as a payment is
overdue", which suggests interest runs until it pays, but § 2251.025(c) names
only "the governmental entity or vendor", and (d)–(e) only a state agency.
$10,000 overdue from 5 February 2026 at 8.5%, mailed on 7 March and received on 10 March:
stopping on mailing (the model's choice) gives $69.86, stopping on receipt
$76.84. -/
theorem subcontractor_stop_day_matters :
    S025.stopChosen .subcontractor { sent := date 2026 3 7 } = date 2026 3 7 ∧
    S025.interest 10_000_00 (S025.b 750) (S025.days (date 2026 2 5) (date 2026 3 7)) = 69_86 ∧
    S025.interest 10_000_00 (S025.b 750) (S025.days (date 2026 2 5) (date 2026 3 10)) = 76_84 := by
  decide

/-- **The year the rate runs over is not stated.** $1,000,000 overdue 30 days
at 9%: $7,397.26 on a 365-day year, $7,500.00 on a 360-day year. -/
theorem day_count_matters :
    S025.interest 1_000_000_00 900 30 = 7_397_26 ∧ S025.interest360 1_000_000_00 900 30 = 7_500_00 := by
  decide

/-- A worked case: prime 7.5% gives 8.5%; $10,000 sent 30 days after it became
overdue accrues $69.86. -/
example : S025.b 750 = 850 ∧
    S025.accrued .vendor 10_000_00 750 (date 2026 2 5) { sent := date 2026 3 7 } = 69_86 := by
  decide

/-- Interest on a comptroller-paid state debt runs to the distribution date,
not the day the agency acted. -/
example : S025.stopChosen .stateAgencyComptroller
    { sent := date 2026 2 14, distribution := date 2026 2 19 } = date 2026 2 19 := by
  decide

/-! ### § 2251.002: exceptions -/

/-- **When an audit stops being a bona fide dispute can be read two ways.**
Substantial completion on 5 January 2026, an audit that runs to 5 April, a payment
late on 14 February: excluded as a whole, or still a dispute until 6 March. -/
theorem audit_readings_differ :
    S002.cWhole (date 2026 1 5) (date 2026 4 5) = true ∧
    S002.cByDay (date 2026 1 5) (date 2026 2 14) = false := by
  decide

/-- The readings agree once the audit has passed the 60th day. -/
theorem audit_readings_agree_after_60 (completion auditEnds today : Day)
    (h : today ≤ auditEnds) (h60 : completion.plus 60 < today) :
    S002.cWhole completion auditEnds = true ∧ S002.cByDay completion today = true := by
  simp only [S002.cWhole, S002.cByDay, decide_eq_true_eq]
  exact ⟨Nat.lt_of_lt_of_le h60 h, h60⟩

/-! ### § 2251.030: early payment discounts -/

/-- A partial payment within the period does not earn the discount; a full one does. -/
example : S030.b false (date 2026 1 10) (date 2026 1 15) = false ∧
    S030.b true (date 2026 1 15) (date 2026 1 15) = true ∧
    S030.b true (date 2026 1 16) (date 2026 1 15) = false := by
  decide

/-- **(c) can start interest before § 2251.025(a) would.** A 10-day discount
offer on an invoice received 5 January 2026, taken anyway on 6 March: (c) runs
interest on the withheld $200 from 15 January, § 2251.025(a) from the overdue day,
5 February. The
model follows (c), the special provision (§ 311.026). -/
theorem discount_interest_can_start_before_overdue :
    S021.overdue {} {} = some (date 2026 2 5) ∧ S030.c (date 2026 1 15) < date 2026 2 5 ∧
    S030.balanceInterest 200_00 750 (date 2026 1 15) (date 2026 3 6) = 2_32 ∧
    S025.accrued .stateAgencyOwn 200_00 750 (date 2026 2 5) { sent := date 2026 3 6 } = 1_35 := by
  decide

namespace CaseLaw

/-- `S021.overdue` takes (b-1) over (c) where both apply (`b1_and_c_overlap`). -/
def b1OrC : OpenQuestion where
  sections := [(.GV, "2251.021"), (.GV, "311.025"), (.GV, "311.026")]
  question := "When a state agency owes on a contract for legal services described by \
    § 402.0212 executed between July 1, 1986 and September 1, 1987, and receives the invoice \
    on or after September 1, 2019, is the payment overdue \
    on the 46th day after the invoice is received (§ 2251.021(b-1)) or on the 46th day \
    after the later of the events in (a)(1)-(3) (§ 2251.021(c))?"
  assumed := "(b-1) governs (`S021.overdue`), as the later enactment (§ 311.025(a)) and \
    the special provision (§ 311.026)."

/-- `S021.b1InForce`, and through it `S021.overdue`. -/
def b1EffectiveDate : OpenQuestion where
  sections := [(.GV, "2251.021"), (.GV, "311.022"), (.GV, "311.031")]
  question := "§ 2251.021(b-1) took effect September 1, 2019. Does it govern every payment for \
    which the state agency receives the invoice on or after that day, including one under a \
    legal services contract executed earlier, or only payments under contracts executed on or \
    after that day?"
  assumed := "Every invoice received on or after September 1, 2019, whenever the contract was \
    executed; no invoice received before it (`S021.b1InForce`)."

/-- `S021.d` applies a renewal to every payment modelled under the contract. -/
def renewalReach : OpenQuestion where
  sections := [(.GV, "2251.021")]
  question := "Under § 2251.021(d), does the renewal, amendment, or extension of a \
    contract executed on or before September 1, 1993 change the overdue rule only for \
    payments under the renewed contract, or also for payments whose obligation arose \
    under the original contract before the renewal?"
  assumed := "The renewal given as `renewed` is the one in effect when the payment's \
    obligation arose; `S021.d` treats it as the execution date for that payment, so \
    only payments under the renewed contract use the renewal date."

/-- `S002.a` uses `S002.a1`, not `S002.a1Broad`. -/
def politicalSubdivisionDispute : OpenQuestion where
  sections := [(.GV, "2251.002"), (.GV, "2251.042")]
  question := "In § 2251.002(a)(1), does 'a bona fide dispute between the political \
    subdivision and a vendor' exempt only a political subdivision's payments, or a \
    dispute between any paying governmental entity (including a state agency) and a vendor?"
  assumed := "Only a political subdivision's (`S002.a1`, used by `S002.a`); \
    `S002.a1Broad` is the other reading."

/-- `S022.b` and `S023.b` (`weekend_tenth_day_gives_two_answers`). -/
def eleventhDayExtended : OpenQuestion where
  sections := [(.GV, "2251.022"), (.GV, "2251.023"), (.GV, "311.014"), (.GV, "311.026")]
  question := "When the 10th day to pay under § 2251.022(a) or § 2251.023(a) falls on a \
    Saturday, Sunday, or legal holiday and § 311.014(b) extends it, is a share paid on \
    the extended day overdue under § 2251.022(b) or § 2251.023(b) because it is on or \
    after the 11th day?"
  assumed := "Yes: the 11th day is not extended (`S022.b`, `S023.b`); the harmonized \
    reading `bHarmonized` is not used."

/-- `S025.stopChosen` for `Obligor.subcontractor` (`subcontractor_stop_day_matters`). -/
def subcontractorStop : OpenQuestion where
  sections := [(.GV, "2251.025"), (.GV, "2251.028")]
  question := "§ 2251.025(c)-(e) name when interest stops for a governmental entity, a \
    vendor, and a state agency, but not a subcontractor. When does interest a \
    subcontractor owes under § 2251.028 stop accruing: when it mails or electronically \
    transmits the payment, or when the payee receives it?"
  assumed := "When the subcontractor mails or electronically transmits the payment, as \
    for a vendor under § 2251.025(c) (`S025.stopChosen`)."

/-- `S025.days`, and through it `S025.accrued`, `S030.balanceInterest` and `on_time_no_interest`. -/
def accrualDayCount : OpenQuestion where
  sections := [(.GV, "2251.025"), (.GV, "311.014")]
  question := "Under § 2251.025(a) interest 'begins to accrue ... on the date the payment \
    becomes overdue'. Does a payment mailed on the overdue day itself owe a day's \
    interest, i.e. is the overdue day counted?"
  assumed := "No: days are counted as under § 311.014(a), first day excluded \
    (`S025.days` = stop day minus overdue day), so a payment sent on the overdue day \
    accrues nothing."

/-- `S025.interest` (`day_count_matters`). -/
def interestMethod : OpenQuestion where
  sections := [(.GV, "2251.025")]
  question := "§ 2251.025(b) states a rate but not its period or method. Is it a simple \
    annual rate, on a 365-day year, and how are fractions of a cent rounded?"
  assumed := "A simple annual rate on a 365-day year, rounded down to the cent \
    (`S025.interest`), not a 360-day year (`S025.interest360`)."

/-- `S030.balanceInterest` (`discount_interest_can_start_before_overdue`). -/
def discountInterestStart : OpenQuestion where
  sections := [(.GV, "2251.030"), (.GV, "2251.025"), (.GV, "311.026")]
  question := "When a governmental entity takes an early payment discount after the \
    discount period, does interest on the unpaid balance run from the date the discount \
    offer expires (§ 2251.030(c)) even when that is before the payment becomes overdue \
    under § 2251.021 (§ 2251.025(a))?"
  assumed := "Yes: § 2251.030(c) controls as the special provision (`S030.balanceInterest`), \
    at the § 2251.025(b) rate."

theorem b1OrC_settled : Settled b1OrC := sorry
theorem b1EffectiveDate_settled : Settled b1EffectiveDate := sorry
theorem renewalReach_settled : Settled renewalReach := sorry
def politicalSubdivisionDispute_ruling : Ruling politicalSubdivisionDispute where
  citation := "State v. Mid-South Pavers, Inc., 246 S.W.3d 711, 732 (Tex. App.—Austin 2007)"
  opinion := 1402416
  court := .appeals
  words := "Moreover, the exception for a “bona fide dispute” found in section \
    2251.002(a)(1) applies only to political subdivisions, not state agencies."
  holding := "The bona fide dispute exception of § 2251.002(a)(1) reaches only a political \
    subdivision's payments; it does not apply to a state agency (TxDOT), which owed \
    interest whether or not a bona fide dispute existed."
  changed := false
  currency := "The court applied the pre-2003 text of § 2251.002 (contract of 1998; the \
    parties agreed the 2003 amendment did not affect the outcome). § 2251.002 was amended \
    in 2003 and again eff. Sept. 1, 2025 (H.B. 3005), and § 2251.042 eff. Sept. 1, 2021 \
    (H.B. 1476). The current (a)(1) keeps the words the court relied on, 'a bona fide \
    dispute between the political subdivision and a vendor, contractor, subcontractor, or \
    supplier', and § 2251.042(b) still gives a vendor interest when a dispute is resolved \
    in its favor, so the holding applies to the current text."

theorem eleventhDayExtended_settled : Settled eleventhDayExtended := sorry
theorem subcontractorStop_settled : Settled subcontractorStop := sorry
theorem accrualDayCount_settled : Settled accrualDayCount := sorry
theorem interestMethod_settled : Settled interestMethod := sorry

def discountInterestStart_statute : StatuteAnswer discountInterestStart where
  citation := "Tex. Gov't Code § 2251.030(c)"
  code := .GV
  sect := "2251.030"
  words := "If a governmental entity takes an early payment discount later, the unpaid balance accrues \
    interest beginning on the date the discount offer expires."
  holding := "Yes. Subsection (c) names the start date for exactly this case, whether or not the payment \
    is yet overdue, and as the specific provision it prevails over the general start date in § \
    2251.025(a) (§ 311.026). These words fix the start date only; they do not themselves fix \
    the rate."
  changed := false

end CaseLaw

end TxLaw.Rules.GV.PromptPaymentAct
