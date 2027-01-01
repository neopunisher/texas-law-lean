import TxLaw.Rules.Core

/-!
# Business & Commerce Code §§ 2.718, 2.725: a defaulting buyer's deposit, and the four-year limit

Two rules of Chapter 2 (sales of goods), written from the official text as
downloaded (current through 2025), read with § 2.706 (seller's resale), which
§ 2.718(d) cites. Three passes:

1. **Types** – the payments, the contract terms, the claim and any earlier action.
2. **The text, clause by clause** – § 2.718(a)–(d); § 2.725(a)–(c).
3. **Statements and proofs** – the default retention, before any (c) offset,
   never exceeds $500, and it is 20% of the price up to a $2,500 price and $500
   from there on; restitution
   never exceeds what was paid; the limitation period always lies between one
   and four years; the savings window of (c) only ever adds months after the (a)
   deadline, opens only when the first action ends, and the last month to sue
   computed two ways agrees.

Money is in cents (`100_00` is $100). Time in § 2.725 is in whole **months**
counted from any fixed origin, because the text counts in years and months
(four years = 48, one year = 12, six months = 6). **A choice:** "within" a
period includes its last month.

Readings recorded rather than settled quietly:

* § 2.718(b)(2) "in the absence of such terms": a liquidated-damages term that
  is not reasonable under (a) is treated as absent, so (b)(2) applies. **A choice.**
* § 2.718(d) credits goods at "their reasonable value or the proceeds of their
  resale". **A choice:** proceeds when the goods were resold, reasonable value
  when they were not. The second clause of (d) supports this: it puts only a
  resale made *with* notice of breach under § 2.706, which matters only if
  proceeds are the measure whenever there was a resale. `d_measures_differ`
  shows the choice changes the result; it is not a claim that (d) is defective.
* § 2.718(d), second clause, makes a resale with notice of breach "subject to
  the conditions" of § 2.706 but does not say what follows if they are not met.
  **A choice:** such a resale is disregarded and reasonable value is used.
* § 2.718(c)(1) "and" (2): read as two offsets that add up. **A choice.**
* § 2.725(a) does not say what happens to a reduction below one year, or to an
  attempted extension (`invalid_reduction_two_answers`). **A choice:** the term
  is ineffective and four years applies. A term outside "the original
  agreement" is likewise ignored; later tolling or extension agreements are
  left by § 2.725(d) to "the law on tolling", not modelled here.
* § 2.725(c) "within six months after the termination of the first action":
  the window opens at the termination, so a second action filed after the (a)
  deadline while the first is still pending is not saved (`pending_gap`).

Not modelled: what is "reasonable" under § 2.718(a) (a fact here); the seller's
damage claims that (c)(1) refers to (an amount here); any offset beyond the
restitution (this section gives the seller no claim for the excess, and none is
computed); the meaning of "justifiably withholds"; tolling, and causes of action
that accrued before the title took effect (§ 2.725(d)); calendar arithmetic in
days. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.SalesDepositAndLimitations

/-! ## 1. Types -/

/-- A term of the agreement liquidating the seller's damages. § 2.718(a), (b)(1) -/
structure LiquidatedTerm where
  /-- The amount the term fixes, in cents. (b)(1) -/
  amount : Nat
  /-- The amount "is reasonable in the light of the anticipated or actual harm
  caused by the breach, the difficulties of proof of loss, and the inconvenience
  or non-feasibility of otherwise obtaining an adequate remedy". (a) -/
  reasonable : Bool := true
  deriving DecidableEq, Repr

/-- Goods the seller received from the buyer as payment. § 2.718(d) -/
structure GoodsPayment where
  /-- "their reasonable value", in cents. (d) -/
  reasonableValue : Nat
  /-- "the proceeds of their resale", if the seller resold them. (d) -/
  resaleProceeds : Option Nat := none
  /-- The seller "has notice of the buyer's breach before reselling". (d) -/
  noticeBeforeResale : Bool := false
  /-- The resale met "the conditions laid down in this chapter on resale by an
  aggrieved seller (Section 2.706)". (d) -/
  resaleMeets2706 : Bool := true
  deriving DecidableEq, Repr

/-- What § 2.718(b)–(d) ask about a contract the buyer broke. -/
structure Deposit where
  /-- "the seller justifiably withholds delivery of goods because of the
  buyer's breach". (b), opening words -/
  sellerJustifiablyWithholds : Bool := true
  /-- The buyer's payments in money, in cents. (b) "the sum of his payments" -/
  cashPayments : Nat := 0
  /-- Goods received by the seller as payment, if any. (d) -/
  goods : Option GoodsPayment := none
  /-- "the value of the total performance for which the buyer is obligated
  under the contract", in cents. (b)(2) -/
  totalPerformance : Nat
  /-- A term liquidating the seller's damages, if the agreement has one. (b)(1) -/
  liquidated : Option LiquidatedTerm := none
  /-- Damages the seller establishes a right to recover under this chapter
  "other than Subsection (a)", in cents. (c)(1) -/
  sellerOtherDamages : Nat := 0
  /-- "the amount or value of any benefits received by the buyer directly or
  indirectly by reason of the contract", in cents. (c)(2) -/
  buyerBenefits : Nat := 0
  deriving DecidableEq, Repr

/-- The two measures (d) names for goods received as payment. -/
inductive DMeasure where
  | reasonableValue | resaleProceeds
  deriving DecidableEq, Repr

/-- Kinds of claim § 2.725(b) treats differently. -/
inductive ClaimKind where
  | warranty | other
  deriving DecidableEq, Repr

/-- A cause of action for breach of a contract for sale. Months from any fixed origin. -/
structure Claim where
  /-- (b): breach of warranty, or any other breach. -/
  kind : ClaimKind := .other
  /-- Month "the breach occurs" (non-warranty claims). (b), first sentence -/
  breachAt : Nat := 0
  /-- Month "tender of delivery is made". (b), second sentence -/
  tenderAt : Nat := 0
  /-- The "warranty explicitly extends to future performance of the goods". (b) -/
  explicitFuturePerformance : Bool := false
  /-- "discovery of the breach must await the time of such performance". (b) -/
  discoveryMustAwait : Bool := false
  /-- Month the breach "is or should have been discovered". (b) -/
  discoveredAt : Nat := 0
  deriving DecidableEq, Repr

/-- A term of the parties' agreement about the limitation period. § 2.725(a) -/
structure Agreement where
  /-- The period the term fixes, in months; `none` if there is no such term. -/
  agreedPeriod : Option Nat := none
  /-- The term is in "the original agreement". -/
  inOriginalAgreement : Bool := true
  deriving DecidableEq, Repr

/-- How an earlier action ended. § 2.725(c) -/
inductive Termination where
  | voluntaryDiscontinuance
  | dismissalForWantOfProsecution
  | other
  deriving DecidableEq, Repr

/-- An earlier action for the same breach. § 2.725(c) -/
structure FirstAction where
  /-- Month the first action was commenced. -/
  commencedAt : Nat
  /-- Month the first action was terminated. -/
  terminatedAt : Nat
  /-- It was "so terminated as to leave available a remedy by another action
  for the same breach". -/
  leavesRemedy : Bool := true
  /-- How it was terminated. -/
  how : Termination := .other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 2.718 -/

/-- (a): damages may be liquidated "only at an amount which is reasonable";
"a term fixing unreasonably large liquidated damages is void as a penalty". -/
def a (t : LiquidatedTerm) : Bool := t.reasonable

/-- (d), second clause: a resale counts unless the seller had notice of the
breach and the resale did not meet the conditions of § 2.706. **A choice:** the
text says only that such a resale "is subject to the conditions"; a resale that
fails them is disregarded here. -/
def dResaleCounts (g : GoodsPayment) : Bool := !g.noticeBeforeResale || g.resaleMeets2706

/-- (d), first clause: goods "their reasonable value or the proceeds of their
resale shall be treated as payments", by the measure given. Proceeds are
available only if the goods were resold and the resale counts. -/
def dCreditBy (m : DMeasure) (g : GoodsPayment) : Nat :=
  match m, g.resaleProceeds with
  | .resaleProceeds, some p => if dResaleCounts g then p else g.reasonableValue
  | _, _ => g.reasonableValue

/-- (d): **A choice:** proceeds where a counting resale took place, otherwise
reasonable value. The text says "or"; the structure of its second clause (only a
resale *with* notice is put under § 2.706) points to proceeds whenever the goods
were resold. See `d_measures_differ`. -/
def dCredit (g : GoodsPayment) : Nat := dCreditBy .resaleProceeds g

/-- (b) with (d): "the sum of his payments", goods credited by measure `m`. -/
def paymentsBy (m : DMeasure) (f : Deposit) : Nat :=
  f.cashPayments + match f.goods with
    | some g => dCreditBy m g
    | none => 0

/-- (b)(1): "the amount to which the seller is entitled by virtue of terms
liquidating the seller's damages in accordance with Subsection (a)". -/
def b1 (f : Deposit) : Option Nat :=
  match f.liquidated with
  | some t => if a t then some t.amount else none
  | none => none

/-- (b)(2): "twenty percent of the value of the total performance ... or $500,
whichever is smaller". **A choice:** 20% is rounded down to a whole cent. -/
def b2 (f : Deposit) : Nat := min (f.totalPerformance * 20 / 100) 500_00

/-- What the seller may keep: (b)(1) if there is a term in accordance with (a),
else (b)(2) "in the absence of such terms". **A choice:** an unreasonable term
counts as absent. -/
def retention (f : Deposit) : Nat :=
  match b1 f with
  | some x => x
  | none => b2 f

/-- (b): "any amount by which the sum of his payments exceeds" the retention;
nothing if it does not exceed it. -/
def bBy (m : DMeasure) (f : Deposit) : Nat := paymentsBy m f - retention f

/-- (c)(1): a right to recover damages under this chapter other than (a). -/
def c1 (f : Deposit) : Nat := f.sellerOtherDamages

/-- (c)(2): benefits received by the buyer by reason of the contract. -/
def c2 (f : Deposit) : Nat := f.buyerBenefits

/-- (c): the offset. **A choice:** (c)(1) "and" (c)(2) are read as two offsets
that add up, each "to the extent that the seller establishes" it. -/
def c (f : Deposit) : Nat := c1 f + c2 f

/-- The buyer's restitution under (b), after offset under (c), with goods
credited by measure `m`. **A choice:** `none` means (b) does not reach these
facts (the seller did not justifiably withhold delivery), not that restitution
is zero; the section is then silent. -/
def restitutionBy (m : DMeasure) (f : Deposit) : Option Nat :=
  if f.sellerJustifiablyWithholds then some (bBy m f - c f) else none

/-- Restitution under § 2.718, with (d) read as `dCredit` chooses (proceeds of a counting resale, else reasonable value). -/
def restitution (f : Deposit) : Option Nat := restitutionBy .resaleProceeds f

/-! ### § 2.725 -/

/-- § 2.725(a): "within four years after the cause of action has accrued": 48 months. -/
def fourYears : Nat := 48

/-- § 2.725(a): "to not less than one year": 12 months. -/
def oneYear : Nat := 12

/-- § 2.725(a), second sentence: a term that, "by the original agreement", reduces the
period "to not less than one year" and does not "extend it". -/
def aTermValid (ag : Agreement) : Bool :=
  match ag.agreedPeriod with
  | some p => ag.inOriginalAgreement && oneYear ≤ p && p ≤ fourYears
  | none => false

/-- § 2.725(a): the period. **A choice:** a term the second sentence does not allow is
ineffective, and four years applies. See `invalid_reduction_two_answers`. -/
def period (ag : Agreement) : Nat :=
  match ag.agreedPeriod with
  | some p => if aTermValid ag then p else fourYears
  | none => fourYears

/-- The other reading of § 2.725(a): a too-short term is raised to one year, a too-long
one cut to four. Kept only to show the choice matters. -/
def periodClamped (ag : Agreement) : Nat :=
  match ag.agreedPeriod with
  | some p => if ag.inOriginalAgreement then max oneYear (min p fourYears) else fourYears
  | none => fourYears

/-- § 2.725(b), exception: "a warranty explicitly extends to future performance of the
goods and discovery of the breach must await the time of such performance". -/
def bException (cl : Claim) : Bool := cl.explicitFuturePerformance && cl.discoveryMustAwait

/-- § 2.725(b): when the cause of action accrues. Any breach: "when the breach occurs,
regardless of the aggrieved party's lack of knowledge". Warranty: "when tender
of delivery is made", except under `bException`, "when the breach is or should
have been discovered". -/
def bAccrues (cl : Claim) : Nat :=
  match cl.kind with
  | .other => cl.breachAt
  | .warranty => if bException cl then cl.discoveredAt else cl.tenderAt

/-- § 2.725(a): the last month in which the action may be commenced. -/
def deadline (ag : Agreement) (cl : Claim) : Nat := bAccrues cl + period ag

/-- § 2.725(a): "must be commenced within" the period "after the cause of action has accrued". -/
def aTimely (ag : Agreement) (cl : Claim) (filedAt : Nat) : Bool := filedAt ≤ deadline ag cl

/-- § 2.725(c): the termination is not "voluntary discontinuance" or "dismissal for
failure or neglect to prosecute". -/
def cTerminationQualifies (fa : FirstAction) : Bool :=
  fa.how == .other

/-- § 2.725(c): an action "commenced within the time limited by Subsection (a)", so
terminated as to leave a remedy, and not ended by a disqualifying termination,
lets another action be "commenced after the expiration of the time limited and
within six months after the termination of the first action". The window opens
at the termination: `fa.terminatedAt ≤ filedAt`. -/
def cSaved (ag : Agreement) (cl : Claim) (fa : FirstAction) (filedAt : Nat) : Bool :=
  aTimely ag cl fa.commencedAt && fa.leavesRemedy && cTerminationQualifies fa
    && deadline ag cl < filedAt && fa.terminatedAt ≤ filedAt && filedAt ≤ fa.terminatedAt + 6

/-- An action is timely under § 2.725(a), or saved by (c) if there was a first action. -/
def timely (ag : Agreement) (cl : Claim) (first : Option FirstAction) (filedAt : Nat) : Bool :=
  aTimely ag cl filedAt || match first with
    | some fa => cSaved ag cl fa filedAt
    | none => false

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BC, "2.718"), (.BC, "2.725"), (.BC, "2.706"), (.BC, "2.710"), (.BC, "2.106")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 2.718 -/

/-- The (b)(2) figure is at most $500, however large the contract. It is what the
seller keeps without a valid liquidated-damages term only before any offset: (c)
can let the seller keep more (`default_kept_le_500_without_offsets`). (b)(2) -/
theorem default_retention_le_500 (f : Deposit) : b2 f ≤ 500_00 :=
  Nat.min_le_right _ _

/-- Without a valid liquidated-damages term **and with nothing to offset under
(c)**, the seller keeps no more than $500 of what was paid. (b)(2), (c) -/
theorem default_kept_le_500_without_offsets (m : DMeasure) (f : Deposit) (r : Nat)
    (hb : b1 f = none) (h1 : f.sellerOtherDamages = 0) (h2 : f.buyerBenefits = 0)
    (h : restitutionBy m f = some r) : paymentsBy m f - r ≤ 500_00 := by
  have hr : retention f ≤ 500_00 := by
    simp only [retention, hb]
    exact default_retention_le_500 f
  unfold restitutionBy at h
  split at h
  · simp only [Option.some.injEq, bBy, c, c1, c2, h1, h2] at h
    omega
  · simp at h

/-- The crossover in (b)(2): up to a $2,500 price, 20% is the smaller figure;
from $2,500 on, $500 is. At exactly $2,500 both figures are $500, so the tie in
"whichever is smaller" does not matter. -/
theorem b2_crossover (f : Deposit) :
    (f.totalPerformance ≤ 2_500_00 → b2 f = f.totalPerformance * 20 / 100) ∧
    (2_500_00 ≤ f.totalPerformance → b2 f = 500_00) := by
  unfold b2
  constructor <;> intro h <;> omega

/-- Restitution never exceeds what the buyer paid. -/
theorem restitution_le_payments (m : DMeasure) (f : Deposit) (r : Nat)
    (h : restitutionBy m f = some r) : r ≤ paymentsBy m f := by
  unfold restitutionBy at h
  split at h
  · simp only [Option.some.injEq] at h
    unfold bBy at h
    omega
  · simp at h

/-- Above the retention, each further cent paid comes back to the buyer, when
there are no offsets under (c). -/
theorem extra_cent_returned (f : Deposit) (h : retention f ≤ f.cashPayments)
    (h1 : f.sellerOtherDamages = 0) (h2 : f.buyerBenefits = 0) (hw : f.sellerJustifiablyWithholds = true) :
    restitution { f with cashPayments := f.cashPayments + 1 } =
      (restitution f).map (· + 1) := by
  have hr : retention { f with cashPayments := f.cashPayments + 1 } = retention f := rfl
  unfold restitution restitutionBy bBy
  rw [hr]
  simp only [hw, c, c1, c2, h1, h2, paymentsBy, ite_true, Option.map_some]
  congr 1
  omega

/-- The $500 ceiling binds only the default. A reasonable liquidated-damages
term of $5,000 on a $100,000 contract lets the seller keep $5,000 of a $10,000
deposit; without the term, the seller keeps $500. -/
theorem liquidated_can_exceed_default :
    restitution { totalPerformance := 100_000_00, cashPayments := 10_000_00,
                  liquidated := some { amount := 5_000_00 } } = some 5_000_00 ∧
    restitution { totalPerformance := 100_000_00, cashPayments := 10_000_00 } = some 9_500_00 := by
  simp [restitution, restitutionBy, bBy, paymentsBy, retention, b1, b2, a, c, c1, c2]

/-- **The choice in `dCredit` matters.** Goods reasonably worth $1,000, taken as
a $1,000 down payment on a $10,000 contract and resold, without notice of
breach, for $600: crediting reasonable value would return $500; crediting the
proceeds, as `dCredit` does, returns $100. The structure of (d)'s second clause
supports proceeds-when-resold; this only shows the reading changes the result. -/
theorem d_measures_differ :
    ∃ f : Deposit,
      restitutionBy .reasonableValue f = some 500_00 ∧
      restitutionBy .resaleProceeds f = some 100_00 :=
  ⟨{ totalPerformance := 10_000_00,
     goods := some { reasonableValue := 1_000_00, resaleProceeds := some 600_00 } },
   by simp [restitutionBy, bBy, paymentsBy, dCreditBy, dResaleCounts, retention, b1, b2,
            c, c1, c2]⟩

/-- Where the goods were never resold, (d) has only one measure, and the two
readings agree. -/
theorem d_one_answer_if_not_resold (f : Deposit) (g : GoodsPayment)
    (hg : f.goods = some g) (hr : g.resaleProceeds = none) :
    restitutionBy .reasonableValue f = restitutionBy .resaleProceeds f := by
  simp [restitutionBy, bBy, paymentsBy, hg, dCreditBy, hr]

/-! ### § 2.725 -/

/-- Whatever the parties agree, the period is at least one year and at most
four: (a) lets them reduce it "to not less than one year" and not "extend it". -/
theorem period_bounds (ag : Agreement) : oneYear ≤ period ag ∧ period ag ≤ fourYears := by
  unfold period
  split
  · rename_i p hp
    by_cases hv : aTermValid ag = true
    · simp only [hv, ite_true]
      simp only [aTermValid, hp, Bool.and_eq_true, decide_eq_true_eq] at hv
      obtain ⟨⟨_, h1⟩, h2⟩ := hv
      exact ⟨h1, h2⟩
    · simp [hv, oneYear, fourYears]
  · simp [oneYear, fourYears]

/-- **Under the choice in `period`**, a term outside "the original agreement" is
ignored and four years applies. (a) itself says only what the parties may do "by
the original agreement"; it does not declare a later agreement void, and (d)
leaves "the law on tolling" (which may include later tolling agreements) to other
law, not modelled here. -/
theorem later_term_has_no_effect (ag : Agreement) (h : ag.inOriginalAgreement = false) :
    period ag = fourYears := by
  unfold period aTermValid
  split <;> simp_all

/-- **(a) is silent on an invalid term.** An original agreement fixing six
months: if the term is ineffective, four years applies; if it is cut back to the
floor, one year. The text says what the parties "may" do, not what follows
when they do more. -/
theorem invalid_reduction_two_answers :
    ∃ ag : Agreement, period ag = 48 ∧ periodClamped ag = 12 :=
  ⟨{ agreedPeriod := some 6 }, by decide⟩

/-- "Regardless of the aggrieved party's lack of knowledge": outside the
future-performance exception, when the breach was or should have been
discovered never moves the accrual date. (b) -/
theorem knowledge_irrelevant (cl : Claim) (h : bException cl = false) (t : Nat) :
    bAccrues { cl with discoveredAt := t } = bAccrues cl := by
  obtain ⟨k, br, te, e, d, di⟩ := cl
  cases k <;> cases e <;> cases d <;> simp_all [bAccrues, bException]

/-- (c) reaches only filings "after the expiration of the time limited", and only
from the termination of the first action on: it adds months, it never moves the
(a) deadline. -/
theorem cSaved_only_after (ag : Agreement) (cl : Claim) (fa : FirstAction) (filedAt : Nat)
    (h : cSaved ag cl fa filedAt = true) :
    deadline ag cl < filedAt ∧ fa.terminatedAt ≤ filedAt := by
  simp only [cSaved, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- (c) changes outcomes: a suit filed in month 57 on a claim that accrued in
month 0 is late under (a), but saved by a first action begun in month 40 and
ended (not by nonsuit or want of prosecution) in month 52. -/
theorem savings_changes_outcome :
    ∃ (fa : FirstAction) (filedAt : Nat),
      aTimely {} {} filedAt = false ∧ timely {} {} (some fa) filedAt = true :=
  ⟨{ commencedAt := 40, terminatedAt := 52 }, 57, by decide⟩

/-- The months to sue when (c) applies to a first action: by the (a) deadline,
or from the termination of the first action through six months after it. -/
theorem timely_iff (ag : Agreement) (cl : Claim) (fa : FirstAction) (filedAt : Nat)
    (h1 : aTimely ag cl fa.commencedAt = true) (h2 : fa.leavesRemedy = true)
    (h3 : fa.how = .other) :
    timely ag cl (some fa) filedAt = true ↔
      filedAt ≤ deadline ag cl ∨
        (fa.terminatedAt ≤ filedAt ∧ filedAt ≤ fa.terminatedAt + 6) := by
  simp only [timely, cSaved, aTimely, cTerminationQualifies, h2, h3] at *
  simp only [h1, Bool.true_and, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  simp
  constructor
  · intro h; omega
  · intro h; omega

/-- The last month to sue, two ways: when (c) applies and the first action ends
no later than the month after the (a) deadline, the two windows join, and an
action is timely exactly when filed by the later of the (a) deadline and six
months after the first action ended. The hypothesis on `terminatedAt` is
needed; see `pending_gap`. -/
theorem last_month_two_ways (ag : Agreement) (cl : Claim) (fa : FirstAction) (filedAt : Nat)
    (h1 : aTimely ag cl fa.commencedAt = true) (h2 : fa.leavesRemedy = true)
    (h3 : fa.how = .other) (ht : fa.terminatedAt ≤ deadline ag cl + 1) :
    timely ag cl (some fa) filedAt = true ↔
      filedAt ≤ max (deadline ag cl) (fa.terminatedAt + 6) := by
  rw [timely_iff ag cl fa filedAt h1 h2 h3]
  omega

/-- **A gap while the first action is pending.** When the first action is still
pending after the (a) deadline, there are months in which no second action is
timely: (a) has run, and (c)'s six months run only "after the termination of the
first action". First suit in month 40, ended in month 52: month 48 is timely,
month 50 is not, month 52 is. -/
theorem pending_gap :
    let fa : FirstAction := { commencedAt := 40, terminatedAt := 52 }
    timely {} {} (some fa) 48 = true ∧ timely {} {} (some fa) 50 = false ∧
      timely {} {} (some fa) 52 = true := by
  decide

/-- No savings after voluntary discontinuance or dismissal for want of
prosecution: the second action stands or falls on (a) alone. -/
theorem disqualifying_termination_no_savings (ag : Agreement) (cl : Claim) (fa : FirstAction)
    (filedAt : Nat) (h : fa.how ≠ .other) :
    timely ag cl (some fa) filedAt = aTimely ag cl filedAt := by
  have : cTerminationQualifies fa = false := by
    simp [cTerminationQualifies, h]
  simp [timely, cSaved, this]

/-- A first action that was itself late saves nothing: (c) reaches only "an
action commenced within the time limited by Subsection (a)". -/
theorem late_first_action_saves_nothing (ag : Agreement) (cl : Claim) (fa : FirstAction)
    (filedAt : Nat) (h : aTimely ag cl fa.commencedAt = false) :
    timely ag cl (some fa) filedAt = aTimely ag cl filedAt := by
  simp [timely, cSaved, h]

/-- A valid reduction never makes the deadline later than four years would. -/
theorem reduction_never_later (ag : Agreement) (cl : Claim) :
    deadline ag cl ≤ deadline {} cl := by
  have := (period_bounds ag).2
  simp [deadline, period, fourYears] at *
  omega

/-! ### Worked cases -/

-- $1,000 contract, $300 deposit, no liquidated term: the seller keeps 20% ($200), returns $100.
example : restitution { totalPerformance := 1_000_00, cashPayments := 300_00 } = some 100_00 := by
  simp [restitution, restitutionBy, bBy, paymentsBy, retention, b1, b2, c, c1, c2]
-- $10,000 contract, $3,000 deposit: the seller keeps $500, returns $2,500.
example : restitution { totalPerformance := 10_000_00, cashPayments := 3_000_00 } = some 2_500_00 := by
  simp [restitution, restitutionBy, bBy, paymentsBy, retention, b1, b2, c, c1, c2]
-- The same, less $1,000 of proven resale damages under § 2.706 and $200 of benefits.
example : restitution { totalPerformance := 10_000_00, cashPayments := 3_000_00,
                        sellerOtherDamages := 1_000_00, buyerBenefits := 200_00 } = some 1_300_00 := by
  simp [restitution, restitutionBy, bBy, paymentsBy, retention, b1, b2, c, c1, c2]
-- There the seller keeps $1,700 of the $3,000: offsets under (c) go past the $500 of (b)(2).
example : (restitution { totalPerformance := 10_000_00, cashPayments := 3_000_00,
                         sellerOtherDamages := 1_000_00, buyerBenefits := 200_00 }).map
    (3_000_00 - ·) = some 1_700_00 := by
  simp [restitution, restitutionBy, bBy, paymentsBy, retention, b1, b2, c, c1, c2]
-- An unreasonable $9,000 term is void; (b)(2) applies and the seller keeps $500.
example : restitution { totalPerformance := 10_000_00, cashPayments := 3_000_00,
                        liquidated := some { amount := 9_000_00, reasonable := false } } = some 2_500_00 := by
  simp [restitution, restitutionBy, bBy, paymentsBy, retention, b1, b2, a, c, c1, c2]
-- Warranty breach, delivery tendered in month 0: suit in month 48 is timely, month 49 is not.
example : aTimely {} { kind := .warranty } 48 = true := by decide
example : aTimely {} { kind := .warranty } 49 = false := by decide
-- A warranty of ten years' performance, defect found in month 70: accrual at 70, deadline 118.
example : deadline {} { kind := .warranty, explicitFuturePerformance := true,
                        discoveryMustAwait := true, discoveredAt := 70 } = 118 := by decide
-- A one-year term in the original agreement: deadline 12 months after breach.
example : deadline { agreedPeriod := some 12 } { breachAt := 5 } = 17 := by decide
-- First suit in month 40, dismissed (not for want of prosecution) in month 52:
-- a second suit in month 57 is saved by (c); after a voluntary nonsuit it is not.
example : timely {} {} (some { commencedAt := 40, terminatedAt := 52 }) 57 = true := by decide
example : timely {} {} (some { commencedAt := 40, terminatedAt := 52,
                               how := .voluntaryDiscontinuance }) 57 = false := by decide
-- A second suit in month 50, after the deadline (48) but while the first is still
-- pending (it ends in month 52), is not saved: (c)'s window opens at termination.
example : timely {} {} (some { commencedAt := 40, terminatedAt := 52 }) 50 = false := by decide

namespace CaseLaw

/-- `retention` and `b1`: an unreasonable liquidated term falls back to (b)(2). -/
def unreasonableTermIsAbsent : OpenQuestion where
  sections := [(.BC, "2.718")]
  question := "When a liquidated-damages term is void as a penalty under § 2.718(a), is the \
    buyer's restitution measured under (b)(2) ('in the absence of such terms'), or does (b) \
    give no retention figure at all?"
  assumed := "The void term counts as absent and (b)(2) applies (`retention`, `b1`)."

/-- `dCredit`, `restitution`: which measure credits goods paid as payment (`d_measures_differ`). -/
def goodsCreditMeasure : OpenQuestion where
  sections := [(.BC, "2.718"), (.BC, "2.706")]
  question := "Under § 2.718(d), goods received as payment are credited at 'their reasonable \
    value or the proceeds of their resale': who chooses, and which applies when the goods \
    were resold?"
  assumed := "Resale proceeds when the goods were resold and the resale counts; reasonable \
    value otherwise (`dCredit`)."

/-- `dResaleCounts`: a noticed resale that fails § 2.706 is disregarded. -/
def resaleFailing2706 : OpenQuestion where
  sections := [(.BC, "2.718"), (.BC, "2.706")]
  question := "Under § 2.718(d), second clause, when a seller with notice of the buyer's \
    breach resells goods without meeting the conditions of § 2.706, what follows for the \
    credit given to the buyer?"
  assumed := "The resale is disregarded and the goods are credited at reasonable value \
    (`dResaleCounts`, `dCreditBy`)."

/-- `c`: the two offsets of (c)(1) and (c)(2) are summed. -/
def offsetsAdd : OpenQuestion where
  sections := [(.BC, "2.718")]
  question := "Under § 2.718(c), may the seller offset both its damages under (c)(1) and the \
    buyer's benefits under (c)(2), added together, against the restitution?"
  assumed := "Yes: the two offsets add (`c`)."

/-- `period` vs `periodClamped` (`invalid_reduction_two_answers`). -/
def invalidLimitationTerm : OpenQuestion where
  sections := [(.BC, "2.725")]
  question := "Under § 2.725(a), when the original agreement sets a limitation period below \
    one year or above four years, is the term wholly ineffective (four years applies), or \
    is it enforced to the extent allowed (raised to one year, or cut to four)?"
  assumed := "The term is ineffective and four years applies (`period`, `aTermValid`), not \
    the clamped reading (`periodClamped`)."

/-- `cSaved` and `pending_gap`: the savings window opens at termination. -/
def savingsWindowOpens : OpenQuestion where
  sections := [(.BC, "2.725")]
  question := "Under § 2.725(c), is a second action filed after the (a) deadline but before \
    the first action terminates saved, or does the six-month window open only at the \
    termination of the first action?"
  assumed := "The window opens at termination and closes six months later, inclusive \
    (`cSaved`: terminatedAt ≤ filedAt ≤ terminatedAt + 6)."

theorem unreasonableTermIsAbsent_settled : Settled unreasonableTermIsAbsent := sorry
theorem goodsCreditMeasure_settled : Settled goodsCreditMeasure := sorry
theorem resaleFailing2706_settled : Settled resaleFailing2706 := sorry

def offsetsAdd_statute : StatuteAnswer offsetsAdd where
  citation := "Tex. Bus. & Com. Code § 2.718(c)"
  code := .BC
  sect := "2.718"
  words := "is subject to offset to the extent that the seller establishes (1) a right to recover \
    damages under the provisions of this chapter other than Subsection (a), and (2) the amount \
    or value of any benefits received by the buyer"
  holding := "Yes. § 2.718(c) subjects the restitution to offset to the extent the seller establishes \
    both its damages under (c)(1) and the buyer's benefits under (c)(2), joined by 'and'. This \
    does not decide whether a single item that falls under both may be counted twice."
  changed := false

theorem invalidLimitationTerm_settled : Settled invalidLimitationTerm := sorry
theorem savingsWindowOpens_settled : Settled savingsWindowOpens := sorry

end CaseLaw

end TxLaw.Rules.BC.SalesDepositAndLimitations
