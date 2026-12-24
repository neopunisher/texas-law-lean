import TxLaw.Rules.Core

/-!
# Business & Commerce Code ch. 601: cancelling a home solicitation sale

§§ 601.001, 601.002, 601.051, 601.102, 601.103 and 601.154, written from the
official text as downloaded (current through 2025), read with §§ 601.052 and
601.053 (the notice and form the merchant must give) and Government Code
§§ 311.002 and 311.014 (computing a period of days). Three passes:

1. **Types** – the transaction, the places it touches, a calendar of business
   days, and what the merchant did after a cancellation.
2. **The text, clause by clause** – § 601.001(4); § 601.002(a)(1)–(3) and
   (b)(1)–(4); § 601.051; § 601.102; § 601.103(a)–(c), (e); § 601.154(1)–(3).
3. **Statements and proofs** – the $25 and $100 boundaries; exclusions that
   bite; the cancellation window is at least 3 calendar days on any calendar
   and at most 5 on a Monday–Friday calendar without holidays; deadline
   ordering; where §§ 601.102, 601.103 and 601.154 meet.

Money is in cents (`25_00` is $25).

**Business days.** Chapter 601 does not define "business day". The calendar is
therefore a parameter (`Calendar`), and nothing in part 2 assumes which days are
business days. Worked cases use `monFri` (Monday to Friday) and show that the
answer changes if Saturday counts (`saturday_matters`) or a holiday falls in the
window (`holiday_matters`).

**A choice:** Gov't Code § 311.014(b) ("If the last day of any period is a
Saturday, Sunday, or legal holiday, the period is extended") applies to the
periods of §§ 601.051 and 601.154, counted in business days, as it does to the
20 days below. It matters only when the calendar counts such a day as a business
day (`saturday_last_day_extended`). The calendar therefore also says which days
(b) passes over (`Calendar.closed`).

**The 20 days of § 601.103(e)** are counted under Gov't Code § 311.014: first
day excluded, last included, and a last day that is a Saturday, Sunday or legal
holiday extended to the next day that is not. Chapter 311 applies to "each
amendment ... of a code ... by the 60th or a subsequent legislature"
(§ 311.002(2)); chapter 601 was added to this code by the 80th Legislature
(Acts 2007). Which days are legal holidays is a parameter (`off`).

Readings the text supports, not open choices: a cancellation is timely if the
consumer mails or delivers it by midnight of the third business day, that whole
day included (§ 601.053(a)'s form: "mail or deliver ... not later than midnight
of (date)").

Choices (each also in `CaseLaw`):

* § 601.154(1) runs from "the notice of cancellation", (3) from "a valid notice".
  **A choice:** (1) is owed on any notice received.
* § 601.154(1) asks whether the merchant will "repossess or abandon any shipped
  or delivered goods". **A choice:** nothing is owed under (1) when no goods
  were shipped or delivered.
* § 601.103(a) "Within a reasonable time after a cancellation ..., the consumer
  must, on demand, tender". **A choice:** the demand and the tender must both
  fall within that time.
* § 311.014(b) and a period counted in business days: see above.

Not modelled: the form and content of the notices (§§ 601.052–601.055); whether
a notice was in a valid form; a later cancellation date written on the form
under § 601.053(b)(4) ("a date not earlier than the third business day"), which
may lengthen the consumer's window in practice; the "date of the transaction" in
§ 601.052 as distinct from the date of signing (taken to be the same day); a
single sale of both goods and real property; what is "reasonable" beyond the
§ 601.103(e) presumption; § 601.103(d) (care and risk); remedies
(§§ 601.201–601.205). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.HomeSolicitationCancellation

/-! ## 1. Types -/

/-- A place where something happened. The first five are the places § 601.001(4)
names ("main or permanent branch office or local address"; for a bank or savings
and loan, also "an approved branch office and a registered loan production
office"); the consumer's residence matters to § 601.002(b)(4)(C) and § 601.103(b). -/
inductive Place where
  | mainOffice | permanentBranch | localAddress | approvedBranch | loanProductionOffice
  | consumerResidence | elsewhere
  deriving DecidableEq, Repr

/-- What the agreement or offer is for: § 601.002(a)(3)(A) or (B). -/
inductive Subject where
  | goodsOrServices | realProperty
  deriving DecidableEq, Repr

/-- What § 601.001 and § 601.002 ask about a transaction. -/
structure Transaction where
  /-- § 601.001(1): the buyer is "an individual". -/
  buyerIsIndividual : Bool := true
  /-- § 601.001(1): "for personal, family, or household purposes". -/
  personalPurpose : Bool := true
  /-- § 601.001(4): the merchant is "a state or national bank or savings and loan association". -/
  merchantIsBankOrSL : Bool := false
  /-- § 601.002(a)(1): the merchant or its agent "engages in a personal solicitation". -/
  personalSolicitation : Bool := true
  /-- § 601.002(a)(1): where the solicitation took place. -/
  solicitationPlace : Place := .consumerResidence
  /-- § 601.002(a)(2): where the agreement or offer to purchase was given. -/
  offerPlace : Place := .consumerResidence
  /-- § 601.002(a)(3) -/
  subject : Subject
  /-- § 601.002(a)(3): the consideration, "payable in installments or in cash", in cents. -/
  consideration : Nat
  /-- (b)(1) -/
  farmEquipment : Bool := false
  /-- (b)(2): "an insurance sale regulated by the Texas Department of Insurance". -/
  regulatedInsurance : Bool := false
  /-- (b)(3)(A): "under a preexisting revolving charge account or retail charge agreement". -/
  preexistingCharge : Bool := false
  /-- (b)(3)(B): "after negotiations ... at a business establishment in a fixed location". -/
  negotiatedAtFixedEstablishment : Bool := false
  /-- (b)(4)(A) -/
  purchaserHasAttorney : Bool := false
  /-- (b)(4)(B) -/
  brokerNegotiated : Bool := false
  /-- (b)(4)(C): negotiated "by the person who owns the property". -/
  negotiatedByOwner : Bool := false
  /-- (b)(4)(C): where the real property sale was negotiated. -/
  negotiationPlace : Place := .consumerResidence
  deriving DecidableEq, Repr

/-- Which days are business days. Chapter 601 does not define the term, so it
is supplied, not assumed. §§ 601.051, 601.154 -/
structure Calendar where
  /-- Is day `d` a business day? -/
  isBusinessDay : Day → Bool
  /-- Is day `d` "a Saturday, Sunday, or legal holiday"? Gov't Code § 311.014(b) -/
  closed : Day → Bool := isWeekend

/-- Monday to Friday, no holidays. For worked cases only. -/
def monFri : Calendar := { isBusinessDay := isBusinessDay noHolidays }

/-- Monday to Saturday. -/
def monSat : Calendar := { isBusinessDay := fun d => !isSunday d }

/-- A calendar with the given legal holidays: not business days, and passed over
by § 311.014(b). -/
def Calendar.withHolidays (c : Calendar) (holiday : Holidays) : Calendar :=
  { isBusinessDay := fun d => c.isBusinessDay d && !holiday d
    closed := fun d => c.closed d || holiday d }

/-- One step of § 601.154(3)(A)–(E): whether it is owed, and the day it was done, if it was. -/
structure Step where
  /-- The step arises: payments were made (A), something was traded in (B), an
  instrument executed (C), a security interest created (D), improvements made
  and no request otherwise (E). -/
  owed : Bool := false
  /-- The day the merchant did it, if it did. -/
  doneOn : Option Day := none
  deriving DecidableEq, Repr

/-- What the merchant did after receiving a notice of cancellation. § 601.154 -/
structure Response where
  /-- The day the merchant "receives the notice of cancellation". (1), (3) -/
  receivedOn : Day
  /-- (1): there are "shipped or delivered goods" to repossess or abandon. -/
  goodsShippedOrDelivered : Bool := false
  /-- The day it said whether it intends "to repossess or abandon" the goods, if it did. (1) -/
  notifiedOn : Option Day := none
  /-- It did not "fail or refuse to honor" the cancellation. (2) -/
  honored : Bool := true
  /-- (3)(A): "refund all payments made under the contract or sale"; owed if any were made. -/
  refund : Step := {}
  /-- (3)(B): "return any goods or property traded in to the merchant in
  substantially the same condition as when received by the merchant". The day of
  the return. -/
  tradeIn : Step := {}
  /-- (3)(B): what was returned is "in substantially the same condition as when
  received by the merchant". -/
  tradeInSameCondition : Bool := true
  /-- (3)(C): "cancel and return a negotiable instrument executed by the consumer". -/
  instrument : Step := {}
  /-- (3)(D): "take any action appropriate to terminate promptly any security interest". -/
  security : Step := {}
  /-- (3)(E): "restore improvements on real property to the same condition as when
  the merchant took title to or possession of the real property unless the consumer
  requests otherwise". The day of the restoration. -/
  improvements : Step := {}
  /-- (3)(E): the improvements were restored "to the same condition as when the
  merchant took title to or possession of the real property". -/
  restoredToSameCondition : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S001

/-- § 601.001(1)–(3): an individual buying for personal, family, or household
purposes is a "consumer", and the other party a "merchant". -/
def consumerTransaction (t : Transaction) : Bool := t.buyerIsIndividual && t.personalPurpose

/-- § 601.001(4): "main or permanent branch office or local address"; for a bank
or savings and loan "the term includes an approved branch office and a
registered loan production office". -/
def n4 (bankOrSL : Bool) : Place → Bool
  | .mainOffice | .permanentBranch | .localAddress => true
  | .approvedBranch | .loanProductionOffice => bankOrSL
  | .consumerResidence | .elsewhere => false

end S001

namespace S002

/-- (a)(1): "a personal solicitation of a sale to the consumer at a place other
than the merchant's place of business". -/
def a1 (t : Transaction) : Bool :=
  t.personalSolicitation && !S001.n4 t.merchantIsBankOrSL t.solicitationPlace

/-- (a)(2): the agreement or offer "is given ... at a place other than the
merchant's place of business". -/
def a2 (t : Transaction) : Bool := !S001.n4 t.merchantIsBankOrSL t.offerPlace

/-- (a)(3)(A): "goods or services for consideration that exceeds $25". -/
def a3A (t : Transaction) : Bool := t.subject == .goodsOrServices && 25_00 < t.consideration

/-- (a)(3)(B): "real property for consideration that exceeds $100". -/
def a3B (t : Transaction) : Bool := t.subject == .realProperty && 100_00 < t.consideration

/-- (a): "applies only to a consumer transaction in which" (1), (2) and (3). -/
def a (t : Transaction) : Bool :=
  S001.consumerTransaction t && a1 t && a2 t && (a3A t || a3B t)

/-- (b)(1): "a purchase of farm equipment". -/
def b1 (t : Transaction) : Bool := t.farmEquipment
/-- (b)(2): "an insurance sale regulated by the Texas Department of Insurance". -/
def b2 (t : Transaction) : Bool := t.regulatedInsurance
/-- (b)(3)(A): a sale of goods or services under a preexisting charge account. -/
def b3A (t : Transaction) : Bool := t.subject == .goodsOrServices && t.preexistingCharge
/-- (b)(3)(B): a sale of goods or services after negotiations at a fixed business establishment. -/
def b3B (t : Transaction) : Bool :=
  t.subject == .goodsOrServices && t.negotiatedAtFixedEstablishment
/-- (b)(4)(A): real property, "the purchaser is represented by a licensed attorney". -/
def b4A (t : Transaction) : Bool := t.subject == .realProperty && t.purchaserHasAttorney
/-- (b)(4)(B): real property, "negotiated by a licensed real estate broker". -/
def b4B (t : Transaction) : Bool := t.subject == .realProperty && t.brokerNegotiated
/-- (b)(4)(C): real property, "negotiated at a place other than the consumer's
residence by the person who owns the property". -/
def b4C (t : Transaction) : Bool :=
  t.subject == .realProperty && t.negotiatedByOwner && t.negotiationPlace != .consumerResidence

/-- (b): "Notwithstanding Subsection (a), this chapter does not apply to" any of (1)–(4). -/
def b (t : Transaction) : Bool := b1 t || b2 t || b3A t || b3B t || b4A t || b4B t || b4C t

end S002

/-- § 601.002 as a whole: (a) is met and no exclusion in (b) is. -/
def applies (t : Transaction) : Bool := S002.a t && !S002.b t

/-- Business days among the `k` days after `s`. -/
def bdIn (c : Calendar) (s : Day) : Nat → Nat
  | 0 => 0
  | k + 1 => bdIn c s k + (if c.isBusinessDay (s.plus (k + 1)) then 1 else 0)

/-- Day `x` falls within the period ending with the `n`th business day after day
`s`, the whole of that day included ("not later than midnight of", "before the
end of"): each day from `s` up to the day before `x` either has fewer than `n`
business days after `s` behind it, itself included, or is a Saturday, Sunday or
legal holiday, past which § 311.014(b) extends the period "to include the next
day that is not". **A choice:** (b) applies to a period counted in business
days. -/
def byNthBD (c : Calendar) (n : Nat) (s x : Day) : Bool :=
  (List.range (daysBetween s x)).all fun k => decide (bdIn c s k < n) || c.closed (s.plus k)

namespace S051

/-- § 601.051: the consumer "may cancel ... not later than midnight of the third
business day after the date the consumer signs". `sentOn` is the day the
consumer mails or delivers notice, as § 601.053(a)'s form directs ("mail or
deliver ... not later than midnight of (date)"). -/
def timely (c : Calendar) (signedOn sentOn : Day) : Bool := byNthBD c 3 signedOn sentOn

end S051

namespace S102

/-- "Until a merchant has complied with this chapter": `compliedOn` is the day
it finished complying, if it has. From that day on, it has complied. -/
def compliedBy (compliedOn : Option Day) (d : Day) : Bool :=
  match compliedOn with
  | none => false
  | some m => decide (m ≤ d)

/-- § 601.102(1): "until a merchant has complied with this chapter", a consumer
"with possession of goods or the right or title to real property delivered by
the merchant ... may retain" it. `true`: on day `d` the consumer may retain. -/
def n1 (hasDelivered : Bool) (compliedOn : Option Day) (d : Day) : Bool :=
  hasDelivered && !compliedBy compliedOn d

/-- § 601.102(2): a lien "to the extent of any recovery to which the consumer is
entitled", in cents, on day `d`; nothing once retention under (1) ends. -/
def n2 (hasDelivered : Bool) (compliedOn : Option Day) (d : Day) (recovery : Nat) : Nat :=
  if n1 hasDelivered compliedOn d then recovery else 0

end S102

namespace S103

/-- § 601.103(e): "20 days is presumed to be a reasonable time". -/
def e : Nat := 20

/-- Day `x` falls within `reasonable` days after a cancellation on day
`cancelledOn`, counted under Gov't Code § 311.014: (a) "the first day is
excluded and the last day is included", so the period ends on day
`cancelledOn.plus reasonable`; (b) if that day "is a Saturday, Sunday, or legal
holiday" (`off`), "the period is extended" to the next day that is not
(`Day.rollPast`, looking as far as `x`, so any run of closed days is passed
over). A day before the cancellation is not "after a cancellation". -/
def within (off : Day → Bool) (reasonable : Nat) (cancelledOn x : Day) : Bool :=
  let last := cancelledOn.plus reasonable
  decide (cancelledOn ≤ x) && decide (x ≤ last.rollPast off (daysBetween last x))

/-- The merchant demanded the goods or title "within a reasonable time after
cancellation". (a), (c) -/
def demandedInTime (off : Day → Bool) (reasonable : Nat) (cancelledOn : Day) : Option Day → Bool
  | none => false
  | some d => within off reasonable cancelledOn d

/-- § 601.103(a): "Within a reasonable time after a cancellation ..., the consumer
must, on demand, tender" the goods or right or title. `true`: the consumer has
met (a). **A choice:** "within a reasonable time" limits both the demand (the
duty arises only on a demand in that time, as (c) confirms) and the tender
(which must also come in that time). -/
def a (off : Day → Bool) (reasonable : Nat) (cancelledOn : Day) (demandOn tenderOn : Option Day) :
    Bool :=
  !demandedInTime off reasonable cancelledOn demandOn ||
    match tenderOn with
    | none => false
    | some t => within off reasonable cancelledOn t

/-- § 601.103(b): "not obligated to tender goods at a place other than the
consumer's residence". `true`: the consumer may be required to tender goods at
`p`. The subsection speaks only of goods; real property is not addressed. -/
def b (p : Place) : Bool := p == .consumerResidence

/-- § 601.103(c): if the merchant "fails to demand possession ... within a
reasonable time after cancellation", the goods or real property "become the
property of the consumer without obligation to pay". -/
def c (off : Day → Bool) (reasonable : Nat) (cancelledOn : Day) (demandOn : Option Day) : Bool :=
  !demandedInTime off reasonable cancelledOn demandOn

end S103

namespace S154

/-- An act done within the period ending with the 10th business day after receipt,
as § 311.014(b) may extend it (`byNthBD`, a choice). -/
def inTime (c : Calendar) (receivedOn : Day) : Option Day → Bool
  | none => false
  | some d => byNthBD c 10 receivedOn d

/-- (1): notify "before the end of the 10th business day after the date the
merchant receives the notice of cancellation" whether it will "repossess or
abandon any shipped or delivered goods". **A choice:** when no goods were
shipped or delivered there is nothing to repossess or abandon, so nothing is
owed under (1). -/
def n1 (c : Calendar) (r : Response) : Bool :=
  !r.goodsShippedOrDelivered || inTime c r.receivedOn r.notifiedOn

/-- (2): not "fail or refuse to honor a valid cancellation". -/
def n2 (r : Response) : Bool := r.honored

/-- A step of (3)(A)–(E) is satisfied if not owed or done in time. -/
def stepOk (c : Calendar) (r : Response) (s : Step) : Bool := !s.owed || inTime c r.receivedOn s.doneOn

/-- (3)(A): "refund all payments made under the contract or sale". -/
def n3A (c : Calendar) (r : Response) : Bool := stepOk c r r.refund
/-- (3)(B): "return any goods or property traded in to the merchant in
substantially the same condition as when received by the merchant". -/
def n3B (c : Calendar) (r : Response) : Bool :=
  stepOk c r r.tradeIn && (!r.tradeIn.owed || r.tradeInSameCondition)
/-- (3)(C): cancel and return a negotiable instrument. -/
def n3C (c : Calendar) (r : Response) : Bool := stepOk c r r.instrument
/-- (3)(D): act to terminate any security interest. -/
def n3D (c : Calendar) (r : Response) : Bool := stepOk c r r.security
/-- (3)(E): "restore improvements on real property to the same condition as when
the merchant took title to or possession of the real property unless the consumer
requests otherwise". -/
def n3E (c : Calendar) (r : Response) : Bool :=
  stepOk c r r.improvements && (!r.improvements.owed || r.restoredToSameCondition)

/-- (3): all of (A)–(E), owed only after "a valid notice of cancellation". -/
def n3 (c : Calendar) (r : Response) : Bool := n3A c r && n3B c r && n3C c r && n3D c r && n3E c r

/-- The merchant complies with § 601.154, in a transaction the chapter applies
to. `valid`: the notice was a valid cancellation. **A choice:** (1), which says
"the notice", not "a valid notice" as (3) does, is owed on any notice received. -/
def complies (c : Calendar) (valid : Bool) (r : Response) : Bool :=
  n1 c r && (!valid || (n2 r && n3 c r))

end S154

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BC, "601.001"), (.BC, "601.002"), (.BC, "601.051"), (.BC, "601.052"), (.BC, "601.053"),
   (.BC, "601.101"), (.BC, "601.102"), (.BC, "601.103"), (.BC, "601.154"), (.BC, "601.201"),
   (.BC, "601.202"), (.BC, "1.205"), (.BC, "1.206"), (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A sale solicited and agreed to at the consumer's home, nothing else special. -/
def homeSale (s : Subject) (v : Nat) : Transaction := { subject := s, consideration := v }

/-! ### Who is covered -/

/-- (a)(3)(A) is strict: a home sale of goods or services is covered exactly
when the price is over $25. -/
theorem goods_threshold (v : Nat) : applies (homeSale .goodsOrServices v) = true ↔ 25_00 < v := by
  simp [applies, homeSale, S002.a, S002.a1, S002.a2, S002.a3A, S002.a3B, S002.b, S002.b1,
    S002.b2, S002.b3A, S002.b3B, S002.b4A, S002.b4B, S002.b4C, S001.consumerTransaction, S001.n4]
  exact decide_eq_true_iff

/-- (a)(3)(B) is strict: a home sale of real property is covered exactly when
the price is over $100. -/
theorem land_threshold (v : Nat) : applies (homeSale .realProperty v) = true ↔ 100_00 < v := by
  simp [applies, homeSale, S002.a, S002.a1, S002.a2, S002.a3A, S002.a3B, S002.b, S002.b1,
    S002.b2, S002.b3A, S002.b3B, S002.b4A, S002.b4B, S002.b4C, S001.consumerTransaction, S001.n4]
  exact decide_eq_true_iff

/-- Between the two thresholds, the same price buys coverage for goods but not
for land: $25.01 through $100.00. -/
theorem thresholds_differ (v : Nat) (h₁ : 25_00 < v) (h₂ : v ≤ 100_00) :
    applies (homeSale .goodsOrServices v) = true ∧ applies (homeSale .realProperty v) = false := by
  refine ⟨(goods_threshold v).mpr h₁, ?_⟩
  cases h : applies (homeSale .realProperty v)
  · rfl
  · have := (land_threshold v).mp h; omega

-- $25.00 exactly is out; one cent more is in. $100.00 of land is out; $100.01 is in.
example : applies (homeSale .goodsOrServices 25_00) = false := by
  simp [applies, homeSale, S002.a, S002.a3A, S002.a3B]
example : applies (homeSale .goodsOrServices 25_01) = true := (goods_threshold _).mpr (by omega)
example : applies (homeSale .realProperty 100_00) = false := by
  simp [applies, homeSale, S002.a, S002.a3A, S002.a3B]
example : applies (homeSale .realProperty 100_01) = true := (land_threshold _).mpr (by omega)

/-- More consideration never takes a sale out of the chapter, all else fixed. -/
theorem more_consideration_stays_covered (t : Transaction) (v : Nat) (hv : t.consideration ≤ v)
    (h : applies t = true) : applies { t with consideration := v } = true := by
  obtain ⟨_, _, _, _, _, _, subject, w, _, _, _, _, _, _, _, _⟩ := t
  cases subject <;>
    simp_all [applies, S002.a, S002.a1, S002.a2, S002.a3A, S002.a3B, S002.b, S002.b1, S002.b2,
      S002.b3A, S002.b3B, S002.b4A, S002.b4B, S002.b4C, S001.consumerTransaction]
  all_goals exact Nat.lt_of_lt_of_le h.1.2 hv

/-- § 601.001(4), second sentence, with (a)(1): a bank or savings and loan that
solicits a sale at its approved branch office or registered loan production
office is soliciting at its own place of business, so the chapter never applies,
whatever the price or the other facts. -/
theorem bank_office_sale_not_covered (t : Transaction) (hb : t.merchantIsBankOrSL = true)
    (h : t.solicitationPlace = .approvedBranch ∨ t.solicitationPlace = .loanProductionOffice) :
    applies t = false := by
  rcases h with h | h <;> simp [applies, S002.a, S002.a1, S001.n4, h, hb]

/-- The exclusions in (b) really remove sales that (a) covers: goods sold at
home after negotiations at a store are within (a) but excluded by (b)(3)(B). -/
theorem fixed_establishment_exclusion_bites :
    let t := { (homeSale .goodsOrServices 500_00) with negotiatedAtFixedEstablishment := true }
    S002.a t = true ∧ applies t = false := by
  decide

/-- (b)(4)(C) needs both conditions: an owner who negotiates the sale of land at
the buyer's home is still covered; at a café, not. -/
theorem owner_exclusion_turns_on_place :
    applies { (homeSale .realProperty 5_000_00) with negotiatedByOwner := true } = true ∧
    applies { (homeSale .realProperty 5_000_00) with
      negotiatedByOwner := true, negotiationPlace := .elsewhere } = false := by
  decide

/-! ### Counting business days -/

theorem bdIn_le (c : Calendar) (s : Day) (k : Nat) : bdIn c s k ≤ k := by
  induction k with
  | zero => simp [bdIn]
  | succ k ih => simp only [bdIn]; split <;> omega

theorem bdIn_add (c : Calendar) (s : Day) (j k : Nat) :
    bdIn c s (j + k) = bdIn c s j + bdIn c (s.plus j) k := by
  induction k with
  | zero => simp [bdIn]
  | succ k ih =>
    have e : (s.plus j).plus (k + 1) = s.plus (j + k + 1) :=
      congrArg LawCore.Day.mk (Nat.add_assoc s.n j (k + 1))
    rw [← Nat.add_assoc, bdIn, bdIn, ih, e]
    omega

theorem monFri_iff (d : Day) : monFri.isBusinessDay d = true ↔ (d.n + 2) % 7 < 5 := by
  simp only [monFri, isBusinessDay, isWeekend, noHolidays, Bool.not_false,
    Bool.and_true, Bool.not_eq_true', decide_eq_false_iff_not]
  simp only [Day.weekday]
  omega

/-- Any seven days in a row hold five Monday–Friday days. -/
theorem monFri_week (s : Day) : bdIn monFri s 7 = 5 := by
  simp only [bdIn, monFri_iff, Day.plus]
  repeat' split
  all_goals omega

/-- Any five days in a row hold at least three Monday–Friday days. -/
theorem monFri_five (s : Day) : 3 ≤ bdIn monFri s 5 := by
  simp only [bdIn, monFri_iff, Day.plus]
  repeat' split
  all_goals omega

theorem byNthBD_iff (c : Calendar) (n : Nat) (s x : Day) : byNthBD c n s x = true ↔
    ∀ k, k < daysBetween s x → bdIn c s k < n ∨ c.closed (s.plus k) = true := by
  simp [byNthBD]

/-- A count of business days was last raised by a business day. -/
theorem bdIn_last (c : Calendar) (s : Day) (k : Nat) (h : 0 < bdIn c s k) :
    ∃ j, j ≤ k ∧ c.isBusinessDay (s.plus j) = true ∧ bdIn c s j = bdIn c s k := by
  induction k with
  | zero => simp [bdIn] at h
  | succ k ih =>
    by_cases hb : c.isBusinessDay (s.plus (k + 1)) = true
    · exact ⟨k + 1, Nat.le_refl _, hb, rfl⟩
    · have e : bdIn c s (k + 1) = bdIn c s k := by simp [bdIn, hb]
      obtain ⟨j, hj, hbj, hje⟩ := ih (e ▸ h)
      exact ⟨j, by omega, hbj, hje.trans e.symm⟩

/-- When no business day is a Saturday, Sunday or legal holiday, § 311.014(b) has
nothing to extend: day `x` is past the `n`th business day once `n` business days
lie strictly between. -/
theorem past_nth (c : Calendar) (hopen : ∀ d, c.isBusinessDay d = true → c.closed d = false)
    (n : Nat) (s x : Day) (hn : 0 < n) (h : n ≤ bdIn c s (daysBetween s x - 1)) :
    byNthBD c n s x = false := by
  obtain ⟨j, hj, hb, he⟩ := bdIn_last c s _ (Nat.lt_of_lt_of_le hn h)
  have hpos : 0 < daysBetween s x := Nat.pos_of_ne_zero fun h0 => by
    rw [h0] at h; simp [bdIn] at h; omega
  cases hx : byNthBD c n s x
  · rfl
  · rcases (byNthBD_iff c n s x).mp hx j (by omega) with h' | h'
    · omega
    · rw [hopen _ hb] at h'; contradiction

theorem monFri_open (d : Day) (h : monFri.isBusinessDay d = true) : monFri.closed d = false := by
  simpa [monFri, isBusinessDay, noHolidays] using h

/-! ### The consumer's three business days (§ 601.051) -/

/-- Whatever counts as a business day, the consumer always has at least the
three calendar days after signing. -/
theorem three_calendar_days_always (cal : Calendar) (s x : Day) (h : x ≤ s.plus 3) :
    S051.timely cal s x = true := by
  simp only [S051.timely, byNthBD_iff]
  intro k hk
  have := bdIn_le cal s k
  simp only [Day.le_def, Day.plus] at h
  simp only [daysBetween] at hk; omega

/-- On a Monday–Friday calendar without holidays the window closes by the fifth
calendar day after signing: notice on the sixth day or later is late. -/
theorem monFri_closes_by_fifth_day (s x : Day) (h : s.plus 6 ≤ x) :
    S051.timely monFri s x = false := by
  apply past_nth monFri monFri_open _ _ _ (by omega)
  have h5 := monFri_five s
  have hadd := bdIn_add monFri s 5 (daysBetween s x - 1 - 5)
  simp only [Day.le_def, Day.plus] at h
  rw [show 5 + (daysBetween s x - 1 - 5) = daysBetween s x - 1 by
    simp only [daysBetween]; omega] at hadd
  omega

/-- **The text does not say what a business day is, and it matters.** Signed
on Friday, 6 March 2026, notice sent the next Wednesday is timely if only
Monday–Friday count, and late if Saturday counts. -/
theorem saturday_matters :
    S051.timely monFri (date 2026 3 6) (date 2026 3 11) = true ∧
    S051.timely monSat (date 2026 3 6) (date 2026 3 11) = false := by
  decide

/-- **A last day that is a Saturday is carried to Monday (§ 311.014(b)).** Signed
on Wednesday, 4 March 2026, with Saturday counted as a business day: the third is
Saturday the 7th, so notice on Monday the 9th is timely and on the 10th late; with
Monday a legal holiday the 10th is timely too. -/
theorem saturday_last_day_extended :
    S051.timely monSat (date 2026 3 4) (date 2026 3 9) = true ∧
    S051.timely monSat (date 2026 3 4) (date 2026 3 10) = false ∧
    S051.timely (monSat.withHolidays (· == date 2026 3 9)) (date 2026 3 4) (date 2026 3 10)
      = true := by
  decide

-- The same for the merchant: received Tuesday, 3 March, the tenth Monday–Saturday
-- business day is Saturday the 14th, so an act on Monday the 16th is in time.
example : S154.inTime monSat (date 2026 3 3) (some (date 2026 3 16)) = true ∧
    S154.inTime monSat (date 2026 3 3) (some (date 2026 3 17)) = false := by decide

/-- A holiday in the window extends it: signed Friday, 6 March 2026, with Monday a
holiday, notice on Thursday is timely; without the holiday it is late. -/
theorem holiday_matters :
    S051.timely (monFri.withHolidays (· == date 2026 3 9)) (date 2026 3 6) (date 2026 3 12) = true ∧
    S051.timely monFri (date 2026 3 6) (date 2026 3 12) = false := by
  decide

/-! ### The merchant's ten business days (§ 601.154) -/

/-- Whatever the calendar, the merchant always has at least ten calendar days
after receipt. -/
theorem ten_calendar_days_always (cal : Calendar) (r x : Day) (h : x ≤ r.plus 10) :
    byNthBD cal 10 r x = true := by
  rw [byNthBD_iff]
  intro k hk
  have := bdIn_le cal r k
  simp only [Day.le_def, Day.plus] at h
  simp only [daysBetween] at hk; omega

/-- On a Monday–Friday calendar the merchant's window closes within 14 days of receipt. -/
theorem monFri_ten_closes (r x : Day) (h : r.plus 15 ≤ x) : byNthBD monFri 10 r x = false := by
  apply past_nth monFri monFri_open _ _ _ (by omega)
  have h1 : bdIn monFri r 14 = 10 := by
    have := bdIn_add monFri r 7 7
    rw [monFri_week, monFri_week] at this
    simpa using this
  have h2 := bdIn_add monFri r 14 (daysBetween r x - 1 - 14)
  simp only [Day.le_def, Day.plus] at h
  rw [show 14 + (daysBetween r x - 1 - 14) = daysBetween r x - 1 by
    simp only [daysBetween]; omega] at h2
  omega

/-- **Deadline ordering.** For any calendar, if the merchant receives the
notice on or after the day of signing, every day still open to the consumer
for cancelling is still within the merchant's ten business days. -/
theorem refund_window_outlasts_cancellation (cal : Calendar) (s r x : Day) (hr : s ≤ r)
    (h : S051.timely cal s x = true) : byNthBD cal 10 r x = true := by
  simp only [S051.timely, byNthBD_iff] at *
  intro j hj
  simp only [Day.le_def] at hr
  have e1 : s.plus (daysBetween s r) = r := congrArg LawCore.Day.mk (Nat.add_sub_cancel' hr)
  have e2 : s.plus (daysBetween s r + j) = r.plus j :=
    congrArg LawCore.Day.mk (show s.n + (r.n - s.n + j) = r.n + j by omega)
  rcases h (daysBetween s r + j) (by simp only [daysBetween] at *; omega) with h | h
  · rw [bdIn_add, e1] at h
    exact Or.inl (by omega)
  · exact Or.inr (e2 ▸ h)

-- Not paid, nothing delivered, nothing traded in: honoring the cancellation is all § 601.154 asks.
example : S154.complies monFri true { receivedOn := date 2026 3 2 } = true := by decide

-- Every step of (3) is owed: a refund in time with a trade-in kept breaches (3)(B).
example : S154.complies monFri true
    { receivedOn := date 2026 3 2, goodsShippedOrDelivered := true,
      notifiedOn := some (date 2026 3 5),
      refund := { owed := true, doneOn := some (date 2026 3 5) },
      tradeIn := { owed := true } } = false := by
  decide

-- (3)(B) and (E): returned or restored in time, but not in the condition required.
example : S154.complies monFri true
    { receivedOn := date 2026 3 2, tradeIn := { owed := true, doneOn := some (date 2026 3 5) },
      tradeInSameCondition := false } = false := by decide
example : S154.complies monFri true
    { receivedOn := date 2026 3 2, improvements := { owed := true, doneOn := some (date 2026 3 5) },
      restoredToSameCondition := false } = false := by decide
example : S154.complies monFri true
    { receivedOn := date 2026 3 2,
      tradeIn := { owed := true, doneOn := some (date 2026 3 5) },
      improvements := { owed := true, doneOn := some (date 2026 3 5) } } = true := by decide

/-- What the literal reading of (1) (`S154.complies`, a choice) gives for a
notice that is not a valid cancellation. Goods were delivered and payments made;
the notice arrived on 12 March 2026. With no reply, the merchant breaches (1); a reply
within ten business days is all it owes; the same reply to a valid notice falls
short, because (3)(A) then requires the refund too. -/
theorem invalid_notice_needs_only_reply :
    let r : Response :=
      { receivedOn := date 2026 3 12, goodsShippedOrDelivered := true, refund := { owed := true } }
    S154.complies monFri false r = false ∧
    S154.complies monFri false { r with notifiedOn := some (date 2026 3 14) } = true ∧
    S154.complies monFri true { r with notifiedOn := some (date 2026 3 14) } = false := by
  decide

/-! ### The 20 days of § 601.103(e) -/

/-- What the extension of § 311.014(b) does: it reaches the `k`th day after `d`
exactly when `d` and every day before that one is closed. -/
theorem rollPast_reaches (off : Day → Bool) (d : Day) (k : Nat) :
    d.plus k ≤ d.rollPast off k ↔ ∀ i, i < k → off (d.plus i) = true := by
  induction k generalizing d with
  | zero => simp [Day.rollPast, Day.plus, Day.le_def]
  | succ k ih =>
    have e : ∀ i, (d.plus 1).plus i = d.plus (i + 1) := fun i =>
      congrArg LawCore.Day.mk (by simp only [Day.plus]; omega)
    simp only [Day.rollPast]
    split
    · next hc =>
      rw [← e k, ih]
      constructor
      · intro h i hi
        cases i with
        | zero => exact hc
        | succ i => rw [← e i]; exact h i (by omega)
      · exact fun h i hi => by rw [e i]; exact h (i + 1) (by omega)
    · next hc =>
      constructor
      · intro h; simp only [Day.le_def, Day.plus] at h; omega
      · exact fun h => absurd (h 0 (by omega)) hc

theorem within_of_le (off : Day → Bool) (reasonable : Nat) (c x : Day) (h₁ : c ≤ x)
    (h₂ : x ≤ c.plus reasonable) : S103.within off reasonable c x = true := by
  simp only [S103.within, h₁, decide_true, Bool.true_and, decide_eq_true_eq]
  exact Nat.le_trans h₂ (Day.le_rollPast _ _ _)

-- Cancelled on Monday, 2 March 2026: the 20th day after is Sunday the 22nd, so under Gov't Code
-- § 311.014(b) the presumed time runs through Monday the 23rd. A demand then is in time; one on
-- the 24th is not.
example : S103.c isWeekend S103.e (date 2026 3 2) (some (date 2026 3 22)) = false ∧
    S103.c isWeekend S103.e (date 2026 3 2) (some (date 2026 3 23)) = false ∧
    S103.c isWeekend S103.e (date 2026 3 2) (some (date 2026 3 24)) = true ∧
    S103.c isWeekend S103.e (date 2026 3 2) none = true := by decide

/-- When the notice arrives within six days of cancellation and the calendar is
Monday–Friday, the § 601.154 window ends within the 20 days of § 601.103(e),
whatever the legal holidays. -/
theorem prompt_receipt_fits_presumed_time (off : Day → Bool) (cancelledOn r x : Day)
    (hr : r ≤ cancelledOn.plus 6) (hx : cancelledOn ≤ x) (h : byNthBD monFri 10 r x = true) :
    S103.within off S103.e cancelledOn x = true := by
  have : ¬ (r.plus 15 ≤ x) := fun hx => by rw [monFri_ten_closes r x hx] at h; contradiction
  refine within_of_le off S103.e cancelledOn x hx ?_
  simp only [S103.e, Day.le_def, Day.plus] at *
  omega

/-- **The ten business days of § 601.154(1) can run past the 20 days of
§ 601.103(e).** Cancellation on Monday, 2 March 2026, received two weeks later
(16 March): notice on 30 March that the merchant will repossess is the tenth
business day after receipt, so in time under § 601.154(1); but the presumed
reasonable time ended on 23 March (the 22nd is a Sunday, extended by Gov't Code
§ 311.014(b)), so a demand that day would be too late under § 601.103(c), (e).
Not a contradiction: the presumption is rebuttable, and a notice of intent under
§ 601.154(1) is not in terms a demand under § 601.103(c). -/
theorem notice_can_follow_presumed_time :
    S154.n1 monFri { receivedOn := date 2026 3 16, goodsShippedOrDelivered := true,
                     notifiedOn := some (date 2026 3 30) } = true ∧
    S103.c isWeekend S103.e (date 2026 3 2) (some (date 2026 3 30)) = true := by
  decide

/-! ### Goods in the consumer's hands (§§ 601.102, 601.103) -/

/-- **§§ 601.102 and 601.103(a) fit together when the merchant complies in
time.** If the merchant finishes complying on day `m` within the reasonable time
after cancellation, a consumer who keeps the goods every day before `m`, as
§ 601.102(1) allows, and tenders them on day `m` has met § 601.103(a), whatever
the demand. (§ 601.053(a)'s form, telling the consumer to "make available" the
goods, does not alter the timing.) -/
theorem retain_until_compliance_then_tender (off : Day → Bool) (reasonable : Nat) (c m : Day)
    (demandOn : Option Day) (h : S103.within off reasonable c m = true) :
    S103.a off reasonable c demandOn (some m) = true ∧
    (∀ x, x < m → S102.n1 true (some m) x = true) ∧ S102.n1 true (some m) m = false := by
  refine ⟨by simp [S103.a, h], fun x hx => ?_, by simp [S102.n1, S102.compliedBy, Day.le_def]⟩
  have hn : ¬ m ≤ x := Nat.not_le.mpr hx
  simp [S102.n1, S102.compliedBy, hn]

/-- **When the merchant complies only after the presumed reasonable time,
§§ 601.102 and 601.103(a) give two answers.** Cancelled on Monday, 2 March 2026, the
merchant demands the goods on 7 March but finishes complying only on 27 March; the
presumed reasonable time ends on 23 March (§ 601.103(e), Gov't Code § 311.014(b)).
Any tender that meets § 601.103(a) comes on a day when § 601.102(1) still says
the consumer "may retain"; tendering when retention ends (27 March) breaches
§ 601.103(a). The file picks neither: the presumption is rebuttable, and a court
might find the reasonable time runs until the merchant complies. -/
theorem retain_and_tender_collide_when_merchant_late :
    (∀ t, S103.a isWeekend S103.e (date 2026 3 2) (some (date 2026 3 7)) (some t) = true →
      S102.n1 true (some (date 2026 3 27)) t = true) ∧
    S103.a isWeekend S103.e (date 2026 3 2) (some (date 2026 3 7)) (some (date 2026 3 27))
      = false := by
  refine ⟨fun t h => ?_, by decide⟩
  have hd : S103.demandedInTime isWeekend S103.e (date 2026 3 2) (some (date 2026 3 7)) = true := by
    decide
  have hw : S103.within isWeekend S103.e (date 2026 3 2) t = true := by simpa [S103.a, hd] using h
  simp only [S103.within, Bool.and_eq_true, decide_eq_true_eq] at hw
  have hlast : (date 2026 3 2).plus S103.e = date 2026 3 22 := by decide
  rw [hlast] at hw
  -- Past the 23rd, the extension would have to cross that Monday, which is open.
  have ht : t ≤ date 2026 3 23 := Nat.le_of_not_lt fun hlt => by
    have e : (date 2026 3 22).plus (daysBetween (date 2026 3 22) t) = t :=
      congrArg LawCore.Day.mk (Nat.add_sub_cancel' (Nat.le_trans (by decide) (Nat.le_of_lt hlt)))
    have hr := (rollPast_reaches isWeekend (date 2026 3 22) (daysBetween (date 2026 3 22) t)).mp
      (by rw [e]; exact hw.2)
    have h1 := hr 1 (Nat.lt_sub_of_add_lt (Nat.lt_of_le_of_lt (by decide) hlt))
    revert h1; decide
  have hn : ¬ date 2026 3 27 ≤ t :=
    Nat.not_le.mpr (Nat.lt_of_le_of_lt ht (by decide))
  simp [S102.n1, S102.compliedBy, hn]

/-! ### Questions for case law

Each answer above that needed a choice. Proved by `sorry` on purpose: see
`OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- Every worked deadline (`saturday_matters`, `monFri_closes_by_fifth_day`, `notice_can_follow_presumed_time`). -/
def whatIsABusinessDay : OpenQuestion where
  sections := [(.BC, "601.051"), (.BC, "601.154")]
  question := "Chapter 601 does not define \"business day\". Do Saturdays count, and which \
    holidays are excluded, for § 601.051 and § 601.154(1) and (3)?"
  assumed := "Left as a parameter (`Calendar`); worked cases assume Monday–Friday \
    without holidays (`monFri`)."

/-- `byNthBD`, `saturday_last_day_extended`. -/
def businessDayPeriodExtended : OpenQuestion where
  sections := [(.BC, "601.051"), (.BC, "601.154"), (.GV, "311.014"), (.GV, "311.002")]
  question := "If a Saturday or a legal holiday counts as a business day and the third business \
    day of § 601.051, or the tenth of § 601.154, falls on one, does Gov't Code § 311.014(b) \
    extend the period to the next day that is not a Saturday, Sunday or legal holiday?"
  assumed := "Yes: (b) speaks of \"the last day of any period\", and chapter 311 applies to \
    chapter 601 (§ 311.002(2)) (`byNthBD`)."

/-- `S154.complies`, `invalid_notice_needs_only_reply`. -/
def whichNoticeNeedsReply : OpenQuestion where
  sections := [(.BC, "601.154")]
  question := "Does § 601.154(1), which runs from receipt of \"the notice of cancellation\", \
    require a reply to a late or otherwise invalid notice, when (3) speaks of \"a valid notice\"?"
  assumed := "Yes, read literally: (1) is owed on any notice received (`S154.complies`)."

/-- `S154.n1`, `Response.goodsShippedOrDelivered`. -/
def noticeWhenNothingDelivered : OpenQuestion where
  sections := [(.BC, "601.154")]
  question := "Must a merchant give the § 601.154(1) notice of whether it will \"repossess or \
    abandon any shipped or delivered goods\" when no goods were shipped or delivered (a sale \
    of services or of real property)?"
  assumed := "No: (1) is met when there are no such goods (`S154.n1`)."

/-- `S103.a`, `S103.demandedInTime`, `retain_until_compliance_then_tender`,
`retain_and_tender_collide_when_merchant_late`. -/
def whatMustBeWithinReasonableTime : OpenQuestion where
  sections := [(.BC, "601.103")]
  question := "In § 601.103(a), \"Within a reasonable time after a cancellation ..., the consumer \
    must, on demand, tender\": must the demand, the tender, or both fall within the reasonable \
    time?"
  assumed := "Both: the duty arises only on a demand in that time (as (c) suggests) and is met \
    only by a tender in that time (`S103.a`)."

theorem whatIsABusinessDay_settled : Settled whatIsABusinessDay := sorry
theorem businessDayPeriodExtended_settled : Settled businessDayPeriodExtended := sorry
theorem whichNoticeNeedsReply_settled : Settled whichNoticeNeedsReply := sorry
theorem noticeWhenNothingDelivered_settled : Settled noticeWhenNothingDelivered := sorry
theorem whatMustBeWithinReasonableTime_settled : Settled whatMustBeWithinReasonableTime := sorry

end CaseLaw

end TxLaw.Rules.BC.HomeSolicitationCancellation
