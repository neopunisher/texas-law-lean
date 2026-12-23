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

Money is in cents (`25_00` is $25). Time is in whole days numbered from any
fixed origin.

**Business days.** Chapter 601 does not define "business day". The calendar is
therefore a parameter (`Calendar`), and nothing in part 2 assumes which days are
business days. Worked cases use `monFri` (day 0 a Monday) and show that the
answer changes if Saturday counts (`saturday_matters`) or a holiday falls in the
window (`holiday_matters`).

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
  isBusinessDay : Nat → Bool

/-- Monday to Friday, day 0 a Monday, no holidays. For worked cases only. -/
def monFri : Calendar := ⟨fun d => decide (d % 7 < 5)⟩

/-- Monday to Saturday, day 0 a Monday. -/
def monSat : Calendar := ⟨fun d => decide (d % 7 < 6)⟩

/-- A calendar with the listed days taken out as holidays. -/
def Calendar.withHolidays (c : Calendar) (hs : List Nat) : Calendar :=
  ⟨fun d => c.isBusinessDay d && !hs.contains d⟩

/-- Gov't Code § 311.014(b), for worked cases: Saturdays and Sundays (day 0 a
Monday), no legal holidays. -/
def weekend (d : Nat) : Bool := decide (5 ≤ d % 7)

/-- One step of § 601.154(3)(A)–(E): whether it is owed, and the day it was done, if it was. -/
structure Step where
  /-- The step arises: payments were made (A), something was traded in (B), an
  instrument executed (C), a security interest created (D), improvements made
  and no request otherwise (E). -/
  owed : Bool := false
  /-- The day the merchant did it, if it did. -/
  doneOn : Option Nat := none
  deriving DecidableEq, Repr

/-- What the merchant did after receiving a notice of cancellation. § 601.154 -/
structure Response where
  /-- The day the merchant "receives the notice of cancellation". (1), (3) -/
  receivedOn : Nat
  /-- (1): there are "shipped or delivered goods" to repossess or abandon. -/
  goodsShippedOrDelivered : Bool := false
  /-- The day it said whether it intends "to repossess or abandon" the goods, if it did. (1) -/
  notifiedOn : Option Nat := none
  /-- It did not "fail or refuse to honor" the cancellation. (2) -/
  honored : Bool := true
  /-- (3)(A): "refund all payments made under the contract or sale"; owed if any were made. -/
  refund : Step := {}
  /-- (3)(B): "return any goods or property traded in". -/
  tradeIn : Step := {}
  /-- (3)(C): "cancel and return a negotiable instrument executed by the consumer". -/
  instrument : Step := {}
  /-- (3)(D): "take any action appropriate to terminate promptly any security interest". -/
  security : Step := {}
  /-- (3)(E): "restore improvements on real property ... unless the consumer requests otherwise". -/
  improvements : Step := {}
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

/-- Business days among days `s+1, …, s+k`. -/
def bdIn (c : Calendar) (s : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => bdIn c s k + (if c.isBusinessDay (s + k + 1) then 1 else 0)

/-- Day `x` is no later than the `n`th business day after day `s`: fewer than
`n` business days fall strictly between them, so the whole of the `n`th business
day counts ("not later than midnight of", "before the end of"). -/
def byNthBD (c : Calendar) (n s x : Nat) : Bool := bdIn c s (x - s - 1) < n

namespace S051

/-- § 601.051: the consumer "may cancel ... not later than midnight of the third
business day after the date the consumer signs". `sentOn` is the day the
consumer mails or delivers notice, as § 601.053(a)'s form directs ("mail or
deliver ... not later than midnight of (date)"). -/
def timely (c : Calendar) (signedOn sentOn : Nat) : Bool := byNthBD c 3 signedOn sentOn

end S051

namespace S102

/-- "Until a merchant has complied with this chapter": `compliedOn` is the day
it finished complying, if it has. From that day on, it has complied. -/
def compliedBy (compliedOn : Option Nat) (d : Nat) : Bool :=
  match compliedOn with
  | none => false
  | some m => decide (m ≤ d)

/-- § 601.102(1): "until a merchant has complied with this chapter", a consumer
"with possession of goods or the right or title to real property delivered by
the merchant ... may retain" it. `true`: on day `d` the consumer may retain. -/
def n1 (hasDelivered : Bool) (compliedOn : Option Nat) (d : Nat) : Bool :=
  hasDelivered && !compliedBy compliedOn d

/-- § 601.102(2): a lien "to the extent of any recovery to which the consumer is
entitled", in cents, on day `d`; nothing once retention under (1) ends. -/
def n2 (hasDelivered : Bool) (compliedOn : Option Nat) (d recovery : Nat) : Nat :=
  if n1 hasDelivered compliedOn d then recovery else 0

end S102

namespace S103

/-- § 601.103(e): "20 days is presumed to be a reasonable time". -/
def e : Nat := 20

/-- Every day `s, …, s+k-1` is a Saturday, Sunday or legal holiday (`off`). -/
def offRun (off : Nat → Bool) (s : Nat) : Nat → Bool
  | 0 => true
  | k + 1 => offRun off s k && off (s + k)

/-- Day `x` falls within `reasonable` days after a cancellation on day
`cancelledOn`, counted under Gov't Code § 311.014: (a) "the first day is
excluded and the last day is included", so the period ends on day
`cancelledOn + reasonable`; (b) if that day "is a Saturday, Sunday, or legal
holiday, the period is extended" to the next day that is not. A day before the
cancellation is not "after a cancellation". -/
def within (off : Nat → Bool) (reasonable cancelledOn x : Nat) : Bool :=
  decide (cancelledOn ≤ x) &&
    (decide (x ≤ cancelledOn + reasonable) ||
      offRun off (cancelledOn + reasonable) (x - (cancelledOn + reasonable)))

/-- The merchant demanded the goods or title "within a reasonable time after
cancellation". (a), (c) -/
def demandedInTime (off : Nat → Bool) (reasonable cancelledOn : Nat) : Option Nat → Bool
  | none => false
  | some d => within off reasonable cancelledOn d

/-- § 601.103(a): "Within a reasonable time after a cancellation ..., the consumer
must, on demand, tender" the goods or right or title. `true`: the consumer has
met (a). **A choice:** "within a reasonable time" limits both the demand (the
duty arises only on a demand in that time, as (c) confirms) and the tender
(which must also come in that time). -/
def a (off : Nat → Bool) (reasonable cancelledOn : Nat) (demandOn tenderOn : Option Nat) : Bool :=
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
def c (off : Nat → Bool) (reasonable cancelledOn : Nat) (demandOn : Option Nat) : Bool :=
  !demandedInTime off reasonable cancelledOn demandOn

end S103

namespace S154

/-- An act done no later than the 10th business day after receipt. -/
def inTime (c : Calendar) (receivedOn : Nat) : Option Nat → Bool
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
/-- (3)(B): return any goods or property traded in. -/
def n3B (c : Calendar) (r : Response) : Bool := stepOk c r r.tradeIn
/-- (3)(C): cancel and return a negotiable instrument. -/
def n3C (c : Calendar) (r : Response) : Bool := stepOk c r r.instrument
/-- (3)(D): act to terminate any security interest. -/
def n3D (c : Calendar) (r : Response) : Bool := stepOk c r r.security
/-- (3)(E): restore improvements on real property, unless the consumer requests otherwise. -/
def n3E (c : Calendar) (r : Response) : Bool := stepOk c r r.improvements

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

theorem bdIn_le (c : Calendar) (s k : Nat) : bdIn c s k ≤ k := by
  induction k with
  | zero => simp [bdIn]
  | succ k ih => simp only [bdIn]; split <;> omega

theorem bdIn_add (c : Calendar) (s j k : Nat) : bdIn c s (j + k) = bdIn c s j + bdIn c (s + j) k := by
  induction k with
  | zero => simp [bdIn]
  | succ k ih =>
    rw [← Nat.add_assoc, bdIn, bdIn, ih, Nat.add_assoc s j k]
    omega

/-- Any seven days in a row hold five Monday–Friday days. -/
theorem monFri_week (s : Nat) : bdIn monFri s 7 = 5 := by
  simp only [bdIn, monFri, decide_eq_true_eq]
  repeat' split
  all_goals omega

/-- Any five days in a row hold at least three Monday–Friday days. -/
theorem monFri_five (s : Nat) : 3 ≤ bdIn monFri s 5 := by
  simp only [bdIn, monFri, decide_eq_true_eq]
  repeat' split
  all_goals omega

/-- Day `x` is past the `n`th business day once `n` business days lie strictly
between. -/
theorem past_nth (c : Calendar) (n s x : Nat) (h : n ≤ bdIn c s (x - s - 1)) :
    byNthBD c n s x = false := by
  simp [byNthBD]; omega

/-! ### The consumer's three business days (§ 601.051) -/

/-- Whatever counts as a business day, the consumer always has at least the
three calendar days after signing. -/
theorem three_calendar_days_always (cal : Calendar) (s x : Nat) (h : x ≤ s + 3) :
    S051.timely cal s x = true := by
  have := bdIn_le cal s (x - s - 1)
  simp [S051.timely, byNthBD]; omega

/-- On a Monday–Friday calendar without holidays the window closes by the fifth
calendar day after signing: notice on the sixth day or later is late. -/
theorem monFri_closes_by_fifth_day (s x : Nat) (h : s + 6 ≤ x) : S051.timely monFri s x = false := by
  apply past_nth
  have h5 := monFri_five s
  have hadd := bdIn_add monFri s 5 (x - s - 1 - 5)
  rw [show 5 + (x - s - 1 - 5) = x - s - 1 by omega] at hadd
  omega

/-- **The text does not say what a business day is, and it matters.** Signed
on a Friday (day 4), notice sent the next Wednesday (day 9) is timely if only
Monday–Friday count, and late if Saturday counts. -/
theorem saturday_matters : S051.timely monFri 4 9 = true ∧ S051.timely monSat 4 9 = false := by
  decide

/-- A holiday in the window extends it: signed Friday, with Monday a holiday,
notice on Thursday is timely; without the holiday it is late. -/
theorem holiday_matters :
    S051.timely (monFri.withHolidays [7]) 4 10 = true ∧ S051.timely monFri 4 10 = false := by
  decide

/-! ### The merchant's ten business days (§ 601.154) -/

/-- Whatever the calendar, the merchant always has at least ten calendar days
after receipt. -/
theorem ten_calendar_days_always (cal : Calendar) (r x : Nat) (h : x ≤ r + 10) :
    byNthBD cal 10 r x = true := by
  have := bdIn_le cal r (x - r - 1)
  simp [byNthBD]; omega

/-- On a Monday–Friday calendar the merchant's window closes within 14 days of receipt. -/
theorem monFri_ten_closes (r x : Nat) (h : r + 15 ≤ x) : byNthBD monFri 10 r x = false := by
  apply past_nth
  have h1 : bdIn monFri r 14 = 10 := by
    have := bdIn_add monFri r 7 7
    rw [monFri_week, monFri_week] at this
    simpa using this
  have h2 := bdIn_add monFri r 14 (x - r - 1 - 14)
  rw [show 14 + (x - r - 1 - 14) = x - r - 1 by omega] at h2
  omega

/-- **Deadline ordering.** For any calendar, if the merchant receives the
notice on or after the day of signing, every day still open to the consumer
for cancelling is still within the merchant's ten business days. -/
theorem refund_window_outlasts_cancellation (cal : Calendar) (s r x : Nat) (hr : s ≤ r)
    (h : S051.timely cal s x = true) : byNthBD cal 10 r x = true := by
  simp only [S051.timely, byNthBD, decide_eq_true_eq] at *
  by_cases hx : x ≤ r
  · have : x - r - 1 = 0 := by omega
    rw [this]; simp [bdIn]
  · have := bdIn_add cal s (r - s) (x - r - 1)
    have e1 : r - s + (x - r - 1) = x - s - 1 := by omega
    have e2 : s + (r - s) = r := by omega
    rw [e1, e2] at this
    omega

-- Not paid, nothing delivered, nothing traded in: honoring the cancellation is all § 601.154 asks.
example : S154.complies monFri true { receivedOn := 0 } = true := by decide

-- Every step of (3) is owed: a refund in time with a trade-in kept breaches (3)(B).
example : S154.complies monFri true
    { receivedOn := 0, goodsShippedOrDelivered := true, notifiedOn := some 3,
      refund := { owed := true, doneOn := some 3 }, tradeIn := { owed := true } } = false := by
  decide

/-- What the literal reading of (1) (`S154.complies`, a choice) gives for a
notice that is not a valid cancellation. Goods were delivered and payments made;
the notice arrived on day 10. With no reply, the merchant breaches (1); a reply
within ten business days is all it owes; the same reply to a valid notice falls
short, because (3)(A) then requires the refund too. -/
theorem invalid_notice_needs_only_reply :
    let r : Response :=
      { receivedOn := 10, goodsShippedOrDelivered := true, refund := { owed := true } }
    S154.complies monFri false r = false ∧
    S154.complies monFri false { r with notifiedOn := some 12 } = true ∧
    S154.complies monFri true { r with notifiedOn := some 12 } = false := by
  decide

/-! ### The 20 days of § 601.103(e) -/

theorem offRun_le (off : Nat → Bool) (s k j : Nat) (h : S103.offRun off s k = true) (hj : j ≤ k) :
    S103.offRun off s j = true := by
  induction k with
  | zero => rw [Nat.le_zero.mp hj]; rfl
  | succ k ih =>
    simp only [S103.offRun, Bool.and_eq_true] at h
    rcases Nat.lt_or_ge j (k + 1) with hj' | hj'
    · exact ih h.1 (by omega)
    · rw [show j = k + 1 by omega]; simp [S103.offRun, h.1, h.2]

theorem within_of_le (off : Nat → Bool) (reasonable c x : Nat) (h₁ : c ≤ x)
    (h₂ : x ≤ c + reasonable) : S103.within off reasonable c x = true := by
  simp [S103.within, h₁, h₂]

-- Cancelled on a Monday (day 0): day 20 is a Sunday, so under Gov't Code § 311.014(b)
-- the presumed time runs through Monday, day 21. A demand then is in time; one on day 22 is not.
example : S103.c weekend S103.e 0 (some 20) = false ∧ S103.c weekend S103.e 0 (some 21) = false ∧
    S103.c weekend S103.e 0 (some 22) = true ∧ S103.c weekend S103.e 0 none = true := by decide

/-- When the notice arrives within six days of cancellation and the calendar is
Monday–Friday, the § 601.154 window ends within the 20 days of § 601.103(e),
whatever the legal holidays. -/
theorem prompt_receipt_fits_presumed_time (off : Nat → Bool) (cancelledOn r x : Nat)
    (hr : r ≤ cancelledOn + 6) (hx : cancelledOn ≤ x) (h : byNthBD monFri 10 r x = true) :
    S103.within off S103.e cancelledOn x = true := by
  have : ¬ (r + 15 ≤ x) := fun hx => by rw [monFri_ten_closes r x hx] at h; contradiction
  exact within_of_le off S103.e cancelledOn x hx (by simp only [S103.e]; omega)

/-- **The ten business days of § 601.154(1) can run past the 20 days of
§ 601.103(e).** Cancellation on a Monday (day 0), received two weeks later
(day 14): notice on day 28 that the merchant will repossess is the tenth
business day after receipt, so in time under § 601.154(1); but the presumed
reasonable time ended on day 21 (day 20 is a Sunday, extended by Gov't Code
§ 311.014(b)), so a demand that day would be too late under § 601.103(c), (e).
Not a contradiction: the presumption is rebuttable, and a notice of intent under
§ 601.154(1) is not in terms a demand under § 601.103(c). -/
theorem notice_can_follow_presumed_time :
    S154.n1 monFri { receivedOn := 14, goodsShippedOrDelivered := true, notifiedOn := some 28 } = true ∧
    S103.c weekend S103.e 0 (some 28) = true := by
  decide

/-! ### Goods in the consumer's hands (§§ 601.102, 601.103) -/

/-- **§§ 601.102 and 601.103(a) fit together when the merchant complies in
time.** If the merchant finishes complying on day `m` within the reasonable time
after cancellation, a consumer who keeps the goods every day before `m`, as
§ 601.102(1) allows, and tenders them on day `m` has met § 601.103(a), whatever
the demand. (§ 601.053(a)'s form, telling the consumer to "make available" the
goods, does not alter the timing.) -/
theorem retain_until_compliance_then_tender (off : Nat → Bool) (reasonable c m : Nat)
    (demandOn : Option Nat) (h : S103.within off reasonable c m = true) :
    S103.a off reasonable c demandOn (some m) = true ∧
    (∀ x, x < m → S102.n1 true (some m) x = true) ∧ S102.n1 true (some m) m = false := by
  refine ⟨by simp [S103.a, h], fun x hx => ?_, by simp [S102.n1, S102.compliedBy]⟩
  simp [S102.n1, S102.compliedBy]; omega

/-- **When the merchant complies only after the presumed reasonable time,
§§ 601.102 and 601.103(a) give two answers.** Cancelled on a Monday (day 0), the
merchant demands the goods on day 5 but finishes complying only on day 25; the
presumed reasonable time ends on day 21 (§ 601.103(e), Gov't Code § 311.014(b)).
Any tender that meets § 601.103(a) comes on a day when § 601.102(1) still says
the consumer "may retain"; tendering when retention ends (day 25) breaches
§ 601.103(a). The file picks neither: the presumption is rebuttable, and a court
might find the reasonable time runs until the merchant complies. -/
theorem retain_and_tender_collide_when_merchant_late :
    (∀ t, S103.a weekend S103.e 0 (some 5) (some t) = true → S102.n1 true (some 25) t = true) ∧
    S103.a weekend S103.e 0 (some 5) (some 25) = false := by
  refine ⟨fun t h => ?_, by decide⟩
  by_cases ht : t ≤ 21
  · simp [S102.n1, S102.compliedBy]; omega
  · exfalso
    have hd : S103.demandedInTime weekend S103.e 0 (some 5) = true := by decide
    have hw : S103.within weekend S103.e 0 t = true := by simpa [S103.a, hd] using h
    simp only [S103.within, S103.e, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hw
    simp only [Nat.zero_le, true_and] at hw
    rcases hw with hw | hw
    · simp at hw; omega
    · have h2 := offRun_le weekend 20 (t - 20) 2 (by simpa using hw) (by omega)
      revert h2; decide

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
theorem whichNoticeNeedsReply_settled : Settled whichNoticeNeedsReply := sorry
theorem noticeWhenNothingDelivered_settled : Settled noticeWhenNothingDelivered := sorry
theorem whatMustBeWithinReasonableTime_settled : Settled whatMustBeWithinReasonableTime := sorry

end CaseLaw

end TxLaw.Rules.BC.HomeSolicitationCancellation
