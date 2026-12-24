import TxLaw.Rules.Core

/-!
# Estates Code §§ 352.002–352.004 and 1155.001–1155.006: what executors and guardians may be paid

Written from the official text as downloaded (current through 2025).

* §§ 352.002–352.004 – an executor's or administrator's five percent commission on
  cash received or paid out, its cap and (b)(2) exclusions, alternate compensation,
  and denial.
* §§ 1155.001–1155.006 – a guardian of the person alone (§ 1155.002(a)), a guardian
  of the estate (§ 1155.003), the aggregate cap (§ 1155.005), and the
  unreasonably-low finding (§ 1155.006(a)(1), (b)), with § 1155.001's exclusions.

**Modelled.** Every figure in cents, for one estate administration
(ch. 352) or one year of a guardianship (ch. 1155). Five percent is rounded down
to the cent (`pct5`, a choice). The § 1155.001 exclusions are subtracted from
totals. A § 1155.006(a)(1) modification is recorded as the amount the court sets
(`LowFinding.modifiedTo`); the text puts no figure on it, so neither does this file.

**Stated as theorems rather than settled quietly.**
* Whether § 1155.005 limits a guardian of the person alone when there is no
  guardian of the estate (`person_alone_two_readings`); on the broad reading a ward
  whose only income is benefits and from whose estate no countable money is paid out
  can pay its guardians nothing without a § 1155.006 finding (`benefits_only_ward`).
* Whether a § 1155.006(a)(1) modification may go above the § 1155.002(a) ceiling
  (`ceiling_two_readings`).
* Whether a finding about one fee lifts the § 1155.005 cap on the other
  (`exception_scope_two_readings`).

**Not modelled.** What "reasonable compensation" is under §§ 352.003 and
1155.003(a), and so any amount under § 352.003; what "unreasonably low",
"prudently" or "compliance with the standards of this title" mean; the matters
the court "shall consider" under § 1155.004; county-funded compensation under
§ 1155.002(b); estimated quarterly payments (§ 1155.006(a)(2), § 1155.007);
denial of a guardian's fee (§ 1155.008); expenses and attorney's fees; the
Medicaid rules of § 1155.202.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ES.FiduciaryCompensation

/-! ## 1. Types -/

/-- Five percent of an amount in cents, rounded down to the cent.
**A choice:** none of these sections says how to round. Rounding down keeps
every computed figure at or under the five percent the text names. -/
def pct5 (c : Cents) : Cents := c * 5 / 100

/-- One amount of cash an executor or administrator received or paid out. § 352.002 -/
structure CashItem where
  /-- § 352.002(a): an amount the executor or administrator "actually receives or
  pays out in cash in the administration of the estate", in cents. -/
  amount : Cents
  /-- § 352.002(a): `true` if received, `false` if paid out. -/
  received : Bool := true
  /-- § 352.002(b)(2)(A): the funds belonged to the decedent and were, at death,
  on hand or held for the decedent in a financial institution (§ 352.001) or a
  brokerage firm. -/
  heldAtDeath : Bool := false
  /-- § 352.002(b)(2)(B): the proceeds of a life insurance policy. -/
  lifeInsurance : Bool := false
  /-- § 352.002(b)(2)(C): paid to an heir or legatee "in that person's capacity as
  an heir or legatee". -/
  toHeirAsHeir : Bool := false
  deriving DecidableEq, Repr

/-- What chapter 352 asks about an administration. -/
structure Estate where
  /-- § 352.002(b)(1): "the gross fair market value of the estate subject to
  administration", in cents. -/
  grossValue : Cents
  /-- § 352.002(a): every cash receipt and payment. -/
  items : List CashItem := []
  /-- § 352.002(a): the court finds the executor "to have taken care of and
  managed an estate in compliance with the standards of this title". Defaults to
  `false`: a witness that needs the finding says so. -/
  foundCompliant : Bool := false
  /-- § 352.003(a)(1): manages "a farm, ranch, factory, or other business of the estate". -/
  managesBusiness : Bool := false
  /-- § 352.003(a)(2): the court finds the § 352.002 compensation "unreasonably low". -/
  foundUnreasonablyLow : Bool := false
  /-- § 352.004(1): the court finds the executor has not managed estate property prudently. -/
  foundImprudent : Bool := false
  /-- § 352.004(2): removed under § 404.003 or Subchapter B, Chapter 361. -/
  removed : Bool := false
  deriving Repr

/-- What chapter 1155 asks about one year of a ward's money. -/
structure Ward where
  /-- §§ 1155.002(a), 1155.003(b): the ward's income for the year from every source,
  VA and social security benefits included, in cents. **A choice:** "the ward's gross
  income" (§ 1155.002(a)) and "the gross income of the ward's estate" (§§ 1155.003(b),
  1155.005) are read as one figure. -/
  totalIncome : Cents := 0
  /-- § 1155.001(1): the part of `totalIncome` that is "United States Department of
  Veterans Affairs ... benefits received by a ward". -/
  vaBenefits : Cents := 0
  /-- § 1155.001(1): the part of `totalIncome` that is "social security benefits
  received by a ward". -/
  socialSecurity : Cents := 0
  /-- §§ 1155.003(b), 1155.005: all money paid out of the estate in the year, the
  kinds listed in the next three fields included. -/
  totalPaidOut : Cents := 0
  /-- § 1155.001(2): the part of `totalPaidOut` that is "money loaned, invested". -/
  loanedOrInvested : Cents := 0
  /-- § 1155.001(2): the part "paid over on the settlement of a guardianship". -/
  paidOnSettlement : Cents := 0
  /-- § 1155.001(2): the part that is "a tax-motivated gift made by a ward". -/
  taxMotivatedGifts : Cents := 0
  deriving DecidableEq, Repr

/-- The excluded parts fit inside their totals. -/
def Ward.wf (w : Ward) : Bool :=
  w.socialSecurity + w.vaBenefits ≤ w.totalIncome &&
  w.loanedOrInvested + w.paidOnSettlement + w.taxMotivatedGifts ≤ w.totalPaidOut

/-- A § 1155.006(a)(1) review of one fee. Kept per fee: § 1155.005 excepts
"a fee the court determines is unreasonably low". -/
structure LowFinding where
  /-- § 1155.006(a)(1): the court finds the amount "unreasonably low when considering
  the services provided as guardian". -/
  found : Bool := false
  /-- § 1155.006(b): that finding rests "solely" on the amount being "less than the
  usual and customary charges" of the guardian. -/
  onlyBelowCustomary : Bool := false
  /-- § 1155.006(a)(1): the amount the court sets when it "modif[ies] the amount", in
  cents. The text gives no figure; the model takes the court's as given. -/
  modifiedTo : Cents := 0
  deriving DecidableEq, Repr

/-- One year of a guardianship and the fees asked for it. -/
structure Guardianship where
  /-- §§ 1155.001–1155.005: the ward's money for the year. -/
  ward : Ward
  /-- § 1155.002(a): the year's fee for "a guardian serving as a guardian of the
  person alone"; 0 if there is none. -/
  personFee : Cents := 0
  /-- § 1155.003: the year's fee for the guardian of the estate (who may also be
  guardian of the person); 0 if there is none. -/
  estateFee : Cents := 0
  /-- § 1155.005: whether the ward has a guardian of the estate. -/
  hasEstateGuardian : Bool := false
  /-- § 1155.003(b): the court finds the guardian of the estate "has taken care of and
  managed the estate in compliance with the standards of this title". -/
  estateFoundCompliant : Bool := false
  /-- § 1155.006(a)(1) as to the fee of the guardian of the person alone. -/
  personLow : LowFinding := {}
  /-- § 1155.006(a)(1) as to the fee of the guardian of the estate. -/
  estateLow : LowFinding := {}
  deriving DecidableEq, Repr

/-- Well-formed: the ward's figures fit, and with no guardian of the estate there is
no estate fee and no finding about one. -/
def Guardianship.wf (g : Guardianship) : Bool :=
  g.ward.wf && (g.hasEstateGuardian || (g.estateFee == 0 && !g.estateLow.found))

/-! ## 2. The text, clause by clause -/

/-! ### Chapter 352: executors and administrators -/

/-- § 352.002(b)(2)(A): no commission for "receiving funds belonging to the testator
or intestate that were, at the time of ... death, either on hand or held ... in a
financial institution or a brokerage firm". Receipts only: the words are "receiving". -/
def s352_002b2A (i : CashItem) : Bool := i.received && i.heldAtDeath

/-- § 352.002(b)(2)(B): no commission for "collecting the proceeds of a life
insurance policy". Receipts only. -/
def s352_002b2B (i : CashItem) : Bool := i.received && i.lifeInsurance

/-- § 352.002(b)(2)(C): no commission for "paying out cash to an heir or legatee in
that person's capacity as an heir or legatee". Payments only. -/
def s352_002b2C (i : CashItem) : Bool := !i.received && i.toHeirAsHeir

/-- § 352.002(b)(2): the commission "is not allowed for" any of (A)–(C). -/
def s352_002b2 (i : CashItem) : Bool := s352_002b2A i || s352_002b2B i || s352_002b2C i

/-- § 352.002(a): "all amounts that the executor ... actually receives or pays out
in cash", less what (b)(2) excludes. A dollar received and later paid out is
counted on both legs, as "receives or pays out" says. -/
def commissionBase : List CashItem → Cents
  | [] => 0
  | i :: is => (if s352_002b2 i then 0 else i.amount) + commissionBase is

/-- § 352.002(a): "a five percent commission" for an executor "a court finds to have
taken care of and managed an estate in compliance with the standards of this title".
Without that finding there is no entitlement under (a). **A choice:** five percent of
the total, rounded once, rather than of each amount. -/
def s352_002a (e : Estate) : Cents :=
  if e.foundCompliant then pct5 (commissionBase e.items) else 0

/-- § 352.002(b)(1): the commission "may not exceed, in the aggregate, more than five
percent of the gross fair market value of the estate subject to administration". -/
def s352_002b1 (e : Estate) : Cents := pct5 e.grossValue

/-- The standard commission: (a), held to the cap in (b)(1). -/
def standardCommission (e : Estate) : Cents :=
  if s352_002a e ≤ s352_002b1 e then s352_002a e else s352_002b1 e

/-- § 352.003(a): the court "may allow ... reasonable compensation" if (1) the executor
manages a farm, ranch, factory or other business of the estate, or (2) the § 352.002
compensation "is unreasonably low". Only whether the door is open; the amount is the
court's. -/
def s352_003a (e : Estate) : Bool := e.managesBusiness || e.foundUnreasonablyLow

/-- § 352.004: the court "may ... wholly or partly deny a commission" if (1) it finds
the property was not managed prudently, or (2) the executor was removed. -/
def s352_004 (e : Estate) : Bool := e.foundImprudent || e.removed

/-- The least the standard commission can come to: 0 if § 352.004 lets the court deny
it wholly, otherwise the full commission ("is entitled to receive", § 352.002(a)). -/
def leastStandard (e : Estate) : Cents := if s352_004 e then 0 else standardCommission e

/-! ### Chapter 1155: guardians -/

/-- § 1155.001(1): "'Gross income' does not include United States Department of
Veterans Affairs or social security benefits received by a ward". (Exact when
`Ward.wf`; otherwise Nat subtraction stops at 0.) -/
def g1155_001_1 (w : Ward) : Cents := w.totalIncome - w.socialSecurity - w.vaBenefits

/-- § 1155.001(2): "'Money paid out' does not include any money loaned, invested, or
paid over on the settlement of a guardianship or a tax-motivated gift". -/
def g1155_001_2 (w : Ward) : Cents :=
  w.totalPaidOut - w.loanedOrInvested - w.paidOnSettlement - w.taxMotivatedGifts

/-- § 1155.002(a): the court may set the fee of a guardian of the person alone "in an
amount not to exceed the greater of $3,000 per year or five percent of the ward's
gross income". A ceiling, not a floor. -/
def g1155_002a (w : Ward) : Cents :=
  if 3_000_00 ≤ pct5 (g1155_001_1 w) then pct5 (g1155_001_1 w) else 3_000_00

/-- § 1155.003(b): "a fee of five percent of the gross income of the ward's estate and
five percent of all money paid out of the estate ... is considered reasonable ... if
the court finds that the guardian has taken care of and managed the estate in
compliance with the standards of this title". `none` without that finding. The
"additional amount under Section 1155.006(a)" is `estateLow`. **A choice:** the two
five percents are rounded separately. -/
def g1155_003b (g : Guardianship) : Option Cents :=
  if g.estateFoundCompliant then some (pct5 (g1155_001_1 g.ward) + pct5 (g1155_001_2 g.ward))
  else none

/-- § 1155.005: "the aggregate fee of the guardian of the person and guardian of the
estate may not exceed an amount equal to five percent of the gross income of the
ward's estate plus five percent of all money paid out of the estate". -/
def g1155_005 (w : Ward) : Cents := pct5 (g1155_001_1 w) + pct5 (g1155_001_2 w)

/-- § 1155.006(b): a finding of unreasonably low compensation "may not be established
... solely because the amount of compensation is less than the usual and customary
charges" of the guardian. -/
def g1155_006b (f : LowFinding) : Bool := !f.onlyBelowCustomary

/-- § 1155.006(a)(1): the court finds the amount "unreasonably low when considering the
services provided as guardian", on a ground (b) allows. -/
def g1155_006a1 (f : LowFinding) : Bool := f.found && g1155_006b f

/-- The fee of a guardian of the person alone: the § 1155.002(a) ceiling, or, after a
§ 1155.006(a)(1) finding about this fee, the amount the court set.
**A choice:** after a finding the § 1155.002(a) ceiling no longer applies.
§ 1155.006(a)(1) lets the court "modify the amount of compensation authorized under
Section 1155.002(a)" without saying whether the new amount may pass that ceiling. The
text also points the other way: §§ 1155.003(b) and 1155.005 each name § 1155.006(a)
as an exception, and § 1155.002(a) does not, which supports keeping the ceiling
(`within1155_002aKept`). The two readings differ: `ceiling_two_readings`. -/
def within1155_002a (g : Guardianship) : Bool :=
  if g1155_006a1 g.personLow then g.personFee ≤ g.personLow.modifiedTo
  else g.personFee ≤ g1155_002a g.ward

/-- The other reading of § 1155.006(a)(1): the modified amount stays under the
§ 1155.002(a) ceiling. -/
def within1155_002aKept (g : Guardianship) : Bool :=
  g.personFee ≤ g1155_002a g.ward &&
  (!g1155_006a1 g.personLow || g.personFee ≤ g.personLow.modifiedTo)

/-- § 1155.006(a)(1) for the guardian of the estate: after a finding about this fee,
the fee is the amount the court set. -/
def within1155_006a1Estate (g : Guardianship) : Bool :=
  !g1155_006a1 g.estateLow || g.estateFee ≤ g.estateLow.modifiedTo

/-- A fee as § 1155.005 counts it: 0 if it is "a fee the court determines is
unreasonably low", otherwise the fee. -/
def counted (f : LowFinding) (fee : Cents) : Cents := if g1155_006a1 f then 0 else fee

/-- The § 1155.005 cap, "except as provided by Section 1155.006(a) for a fee the court
determines is unreasonably low". **A choice:** the excepted fee leaves the aggregate
and the other fee still answers to the cap. The other reading, that a finding about
either fee lifts the cap altogether, is `within1155_005Lifted`;
see `exception_scope_two_readings`. -/
def within1155_005 (g : Guardianship) : Bool :=
  counted g.personLow g.personFee + counted g.estateLow g.estateFee ≤ g1155_005 g.ward

/-- The other reading of the § 1155.005 exception: any finding lifts the cap. -/
def within1155_005Lifted (g : Guardianship) : Bool :=
  g1155_006a1 g.personLow || g1155_006a1 g.estateLow ||
  g.personFee + g.estateFee ≤ g1155_005 g.ward

/-- **Broad reading** of § 1155.005: it caps whatever guardian fees there are,
including those of a guardian of the person alone with no guardian of the estate.
**A choice** for the file's computations: both ceilings can be obeyed at once, so
there is no conflict for the rule that the specific controls the general to resolve.
See `person_alone_two_readings`. -/
def permittedBroad (g : Guardianship) : Bool :=
  within1155_002a g && within1155_006a1Estate g && within1155_005 g

/-- **Narrow reading** of § 1155.005: its words "the guardian of the person and guardian
of the estate" do not reach a guardian of the person alone, so with no guardian of the
estate the fee answers only to § 1155.002(a). With a guardian of the estate the cap
applies, whether or not the ward also has a guardian of the person.
**A choice:** a guardian of the estate of a ward with no guardian of the person is held
to the cap, as on the broad reading. The words could also be read to need both
guardians; see `CaseLaw.aggregateCapReachesEstateAlone`. -/
def permittedNarrow (g : Guardianship) : Bool :=
  within1155_002a g && within1155_006a1Estate g && (!g.hasEstateGuardian || within1155_005 g)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ES, "352.001"), (.ES, "352.002"), (.ES, "352.003"), (.ES, "352.004"),
   (.ES, "1155.001"), (.ES, "1155.002"), (.ES, "1155.003"), (.ES, "1155.004"),
   (.ES, "1155.005"), (.ES, "1155.006"), (.ES, "1155.007"), (.ES, "1155.008"),
   (.ES, "1155.202")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Executors and administrators -/

/-- **The § 352.002(b)(1) cap binds.** A $100,000 estate of stock: the executor sells
it (receives $100,000) and pays $100,000 of debts. Five percent of the cash handled is
$10,000; the cap is $5,000. -/
theorem cap_binds :
    ∃ e : Estate, s352_002b1 e < s352_002a e ∧ standardCommission e = 5_000_00 :=
  ⟨{ grossValue := 100_000_00, foundCompliant := true,
     items := [{ amount := 100_000_00 }, { amount := 100_000_00, received := false }] },
   by decide⟩

/-- The cap binds only when the commissionable cash is more than the estate's gross
value, which happens, for example, when the same money is counted coming in and going
out, or when receipts (a sale above date-of-death value, rents, interest) exceed the
estate's value. -/
theorem cap_binds_only_if_cash_exceeds_value (e : Estate) (h : s352_002b1 e < s352_002a e) :
    e.grossValue < commissionBase e.items := by
  simp only [s352_002b1, s352_002a, pct5, Cents] at *
  split at h <;> omega

/-- Cash received and paid out again is counted twice: "receives or pays out". -/
theorem received_and_paid_counts_twice (x : Cents) :
    commissionBase [{ amount := x }, { amount := x, received := false }] = 2 * x := by
  simp [commissionBase, s352_002b2, s352_002b2A, s352_002b2B, s352_002b2C, Cents]
  omega

/-- **Excluded receipts and payments contribute nothing.** Adding any item (b)(2)
excludes, of any amount, leaves the commission where it was. -/
theorem excluded_adds_nothing (e : Estate) (i : CashItem) (h : s352_002b2 i = true) :
    standardCommission { e with items := i :: e.items } = standardCommission e := by
  simp [standardCommission, s352_002a, s352_002b1, commissionBase, h, Cents] <;> rfl

/-- (b)(2)(A) excludes only *receiving* the decedent's bank or brokerage funds. When
the executor pays those same funds to a creditor, the payment counts in full. -/
theorem bank_funds_count_on_the_way_out (x : Cents) :
    commissionBase [{ amount := x, heldAtDeath := true }] = 0 ∧
    commissionBase [{ amount := x, received := false, heldAtDeath := true }] = x := by
  simp [commissionBase, s352_002b2, s352_002b2A, s352_002b2B, s352_002b2C]

/-- More cash handled never lowers the standard commission. -/
theorem more_cash_never_lowers (e : Estate) (i : CashItem) :
    standardCommission e ≤ standardCommission { e with items := i :: e.items } := by
  simp only [standardCommission, s352_002a, s352_002b1, commissionBase, pct5, Cents]
  repeat' split
  all_goals omega

/-- Sanity check of the encoding: § 352.004(2) needs no finding of imprudence; an
executor found compliant and owed a commission can still have it wholly denied after
removal. -/
theorem removal_alone_permits_denial :
    ∃ e : Estate, e.foundCompliant = true ∧ e.foundImprudent = false ∧
      0 < standardCommission e ∧ leastStandard e = 0 :=
  ⟨{ grossValue := 10_000_00, items := [{ amount := 1_000_00 }], foundCompliant := true,
     removed := true }, by decide⟩

/-- § 352.003(a)(1) does not turn on the standard commission: an executor who runs the
estate's business, in an estate whose only cash was bank money at death paid on to
heirs, earns no standard commission, yet alternate compensation is open without any
finding that the standard figure is unreasonably low. -/
theorem alternate_open_when_standard_zero :
    ∃ e : Estate, e.foundCompliant = true ∧ standardCommission e = 0 ∧
      e.foundUnreasonablyLow = false ∧ s352_003a e = true :=
  ⟨{ grossValue := 100_000_00, foundCompliant := true, managesBusiness := true,
     items := [{ amount := 100_000_00, heldAtDeath := true },
               { amount := 100_000_00, received := false, toHeirAsHeir := true }] },
   by decide⟩

/-! ### Guardians -/

/-- **Whether § 1155.005 reaches a guardian of the person alone gives two answers.**
A ward lives on $24,000 a year of social security, from which $20,000 is paid out for
care; there is no guardian of the estate. § 1155.002(a) allows the guardian of the
person up to $3,000 (the greater of $3,000 and 5% of a gross income that § 1155.001(1)
makes $0). The § 1155.005 figure is 0 + 5% of $20,000 = $1,000. Without a § 1155.006
finding, $3,000 is permitted on the narrow reading and not on the broad one. -/
theorem person_alone_two_readings :
    ∃ g : Guardianship, g.wf = true ∧ permittedNarrow g = true ∧ permittedBroad g = false :=
  ⟨{ ward := { totalIncome := 24_000_00, socialSecurity := 24_000_00,
               totalPaidOut := 20_000_00 },
     personFee := 3_000_00 }, by decide⟩

/-- On the broad reading, a ward whose only income is VA or social security benefits
and from whose estate no money counted by § 1155.001(2) is paid out can pay its
guardians nothing unless § 1155.006 applies to a fee, though § 1155.002(a) names
$3,000 a year. -/
theorem benefits_only_ward (g : Guardianship)
    (hi : g.ward.totalIncome = g.ward.socialSecurity + g.ward.vaBenefits)
    (hp : g.ward.totalPaidOut =
      g.ward.loanedOrInvested + g.ward.paidOnSettlement + g.ward.taxMotivatedGifts)
    (hfp : g1155_006a1 g.personLow = false) (hfe : g1155_006a1 g.estateLow = false)
    (h : permittedBroad g = true) :
    g.personFee = 0 ∧ g.estateFee = 0 := by
  have h0 : g1155_005 g.ward = 0 := by
    simp only [g1155_005, g1155_001_1, g1155_001_2, pct5, hi, hp, Cents] at *
    omega
  simp [permittedBroad, within1155_005, counted, hfp, hfe, h0] at h
  simp only [Cents] at *
  omega

/-- **§ 1155.001 at work.** Moving any amount from countable income into social
security, or from countable payments into loans or investments (raising the total and
the excluded part together), leaves the § 1155.005 cap where it was. VA benefits,
settlement payments and gifts enter `g1155_001_1`/`g1155_001_2` the same way. -/
theorem excluded_money_adds_nothing (w : Ward) (x : Cents) :
    g1155_005 { w with totalIncome := w.totalIncome + x,
                       socialSecurity := w.socialSecurity + x } = g1155_005 w ∧
    g1155_005 { w with totalPaidOut := w.totalPaidOut + x,
                       loanedOrInvested := w.loanedOrInvested + x } = g1155_005 w := by
  have i : w.totalIncome + x - (w.socialSecurity + x) = w.totalIncome - w.socialSecurity := by
    simp only [Cents] at *; omega
  have p : w.totalPaidOut + x - (w.loanedOrInvested + x) = w.totalPaidOut - w.loanedOrInvested := by
    simp only [Cents] at *; omega
  refine ⟨?_, ?_⟩ <;> simp only [g1155_005, g1155_001_1, g1155_001_2, i, p] <;> rfl

/-- **Whether a § 1155.006(a)(1) modification may pass the § 1155.002(a) ceiling
gives two answers.** A ward with no countable income; the court finds the guardian of
the person's fee unreasonably low and sets it at $5,000. The ceiling is $3,000. -/
theorem ceiling_two_readings :
    ∃ g : Guardianship, g.wf = true ∧
      within1155_002a g = true ∧ within1155_002aKept g = false :=
  ⟨{ ward := {}, personFee := 5_000_00,
     personLow := { found := true, modifiedTo := 5_000_00 } }, by decide⟩

/-- **Whether a finding about one fee lifts the § 1155.005 cap on the other gives two
answers.** The `person_alone_two_readings` ward, now with a guardian of the estate
whose $2,000 fee the court finds unreasonably low and keeps; the separate guardian of
the person asks $3,000 against a $1,000 cap. -/
theorem exception_scope_two_readings :
    ∃ g : Guardianship, g.wf = true ∧
      within1155_005 g = false ∧ within1155_005Lifted g = true :=
  ⟨{ ward := { totalIncome := 24_000_00, socialSecurity := 24_000_00,
               totalPaidOut := 20_000_00 },
     personFee := 3_000_00, estateFee := 2_000_00, hasEstateGuardian := true,
     estateLow := { found := true, modifiedTo := 2_000_00 } }, by decide⟩

/-- Sanity check of the encoding of § 1155.006(b): findings that rest only on the
guardians' usual charges do not lift the cap. -/
theorem below_customary_does_not_lift_cap (g : Guardianship)
    (hp : g.personLow.onlyBelowCustomary = true) (he : g.estateLow.onlyBelowCustomary = true)
    (h : permittedBroad g = true) :
    g.personFee + g.estateFee ≤ g1155_005 g.ward := by
  simp [permittedBroad, within1155_005, counted, g1155_006a1, g1155_006b, hp, he] at h
  simp only [Cents] at *
  omega

/-- The $3,000 branch of § 1155.002(a) is not dead on the broad reading: when much is
paid out, the § 1155.005 figure rises above 5% of income and a fee above 5% of income
fits under both. That is why the broad reading is not one that empties § 1155.002(a). -/
theorem three_thousand_branch_can_matter :
    ∃ g : Guardianship, g.wf = true ∧ permittedBroad g = true ∧
      pct5 (g1155_001_1 g.ward) < g.personFee :=
  ⟨{ ward := { totalIncome := 10_000_00, totalPaidOut := 60_000_00 },
     personFee := 3_000_00 }, by decide⟩

/-- **The guardian of the estate's safe-harbour fee uses up the whole cap.** If the
guardian of the estate takes the full § 1155.003(b) fee, any fee at all to a separate
guardian of the person breaks § 1155.005, on either reading, unless § 1155.006 applies
to one of the fees. -/
theorem estate_safe_harbour_exhausts_cap (g : Guardianship)
    (hfp : g1155_006a1 g.personLow = false) (hfe : g1155_006a1 g.estateLow = false)
    (he : g1155_003b g = some g.estateFee)
    (hp : 0 < g.personFee) (hg : g.hasEstateGuardian = true) :
    permittedBroad g = false ∧ permittedNarrow g = false := by
  unfold g1155_003b at he
  split at he
  · simp only [Option.some.injEq] at he
    simp only [permittedBroad, permittedNarrow, within1155_005, counted, hfp, hfe, hg,
      g1155_005]
    simp only [Cents] at *
    simp
    omega
  · simp at he

/-- Without a § 1155.006 finding about the estate fee, the § 1155.003(b) "reasonable"
fee is also the most a guardian of the estate can be paid on the broad reading:
§ 1155.005 turns the safe harbour into a ceiling. -/
theorem safe_harbour_is_ceiling (g : Guardianship) (x : Cents)
    (hfe : g1155_006a1 g.estateLow = false) (hx : g1155_003b g = some x)
    (h : permittedBroad g = true) :
    g.estateFee ≤ x := by
  unfold g1155_003b at hx
  split at hx
  · simp only [Option.some.injEq] at hx
    simp [permittedBroad, within1155_005, counted, g1155_005, hfe] at h
    have h2 := h.2
    simp only [Cents] at *
    split at h2 <;> omega
  · simp at hx

/-! ### Worked cases -/

-- A $500,000 estate: $200,000 in the bank at death (excluded), $50,000 of life
-- insurance (excluded), a house sold for $300,000, $40,000 of debts paid, and
-- $450,000 distributed to heirs (excluded). Base $340,000; commission $17,000,
-- under the $25,000 cap.
example : standardCommission
    { grossValue := 500_000_00, foundCompliant := true,
      items := [{ amount := 200_000_00, heldAtDeath := true },
                { amount := 50_000_00, lifeInsurance := true },
                { amount := 300_000_00 },
                { amount := 40_000_00, received := false },
                { amount := 450_000_00, received := false, toHeirAsHeir := true }] }
    = 17_000_00 := by decide

-- No finding of compliance under § 352.002(a): no standard commission.
example : standardCommission
    { grossValue := 500_000_00, items := [{ amount := 300_000_00 }] } = 0 := by decide

-- A ward with $110,000 of income, $30,000 of it social security; $300,000 paid out,
-- $200,000 of it invested. Guardian of the estate found compliant: 4,000 + 5,000 =
-- $9,000. A guardian of the person alone: the greater of $3,000 and $4,000.
example : g1155_003b
    { ward := { totalIncome := 110_000_00, socialSecurity := 30_000_00,
                totalPaidOut := 300_000_00, loanedOrInvested := 200_000_00 },
      estateFoundCompliant := true } = some 9_000_00 := by decide
example : g1155_002a { totalIncome := 110_000_00, socialSecurity := 30_000_00 } = 4_000_00 := by
  decide

-- The two-readings case, with a § 1155.006 finding on the person's fee at $3,000:
-- permitted on both readings.
example : permittedBroad
    { ward := { totalIncome := 24_000_00, socialSecurity := 24_000_00,
                totalPaidOut := 20_000_00 },
      personFee := 3_000_00,
      personLow := { found := true, modifiedTo := 3_000_00 } } = true := by decide

-- A guardian of the estate and no guardian of the person: $1,000 asked against a
-- § 1155.005 figure of $500. Over the cap on the narrow reading too.
example : permittedNarrow
    { ward := { totalIncome := 10_000_00 }, estateFee := 1_000_00,
      hasEstateGuardian := true } = false := by decide

namespace CaseLaw

/-- `Ward.totalIncome` and every use of `g1155_001_1` (`g1155_002a`, `g1155_003b`, `g1155_005`). -/
def grossIncomeOneFigure : OpenQuestion where
  sections := [(.ES, "1155.002"), (.ES, "1155.003"), (.ES, "1155.005")]
  question := "Is 'the ward's gross income' in § 1155.002(a) the same figure as 'the gross \
    income of the ward's estate' in §§ 1155.003(b) and 1155.005?"
  assumed := "Yes: one figure, `Ward.totalIncome` less the § 1155.001(1) exclusions \
    (`g1155_001_1`), used by `g1155_002a`, `g1155_003b` and `g1155_005`."

/-- `within1155_002a` against `within1155_002aKept` (`ceiling_two_readings`). -/
def modificationPassesCeiling : OpenQuestion where
  sections := [(.ES, "1155.002"), (.ES, "1155.006")]
  question := "When the court modifies the compensation of a guardian of the person alone \
    under § 1155.006(a)(1), may the modified amount exceed the § 1155.002(a) ceiling of the \
    greater of $3,000 or five percent of the ward's gross income?"
  assumed := "Yes: after a valid finding the court's amount replaces the ceiling \
    (`within1155_002a`), not the ceiling-preserving `within1155_002aKept`."

/-- `within1155_005` against `within1155_005Lifted` (`exception_scope_two_readings`). -/
def lowFeeExceptionScope : OpenQuestion where
  sections := [(.ES, "1155.005"), (.ES, "1155.006")]
  question := "Under the § 1155.005 exception 'for a fee the court determines is unreasonably \
    low', does a § 1155.006(a)(1) finding about one guardian's fee lift the aggregate cap \
    altogether, or only take that fee out of the aggregate?"
  assumed := "Only that fee leaves the aggregate; the other guardian's fee still answers to \
    the cap (`within1155_005`, via `counted`), not `within1155_005Lifted`."

/-- `permittedBroad` against `permittedNarrow` (`person_alone_two_readings`, `benefits_only_ward`). -/
def aggregateCapReachesPersonAlone : OpenQuestion where
  sections := [(.ES, "1155.002"), (.ES, "1155.005")]
  question := "Does the § 1155.005 aggregate cap on 'the guardian of the person and guardian \
    of the estate' also limit a guardian of the person alone when the ward has no guardian \
    of the estate, so that the fee must fit under both § 1155.002(a) and § 1155.005?"
  assumed := "Yes: `permittedBroad` applies § 1155.005 to a guardian of the person alone; \
    the narrow reading is `permittedNarrow`."

/-- `permittedBroad` and `permittedNarrow` for a ward with a guardian of the estate only. -/
def aggregateCapReachesEstateAlone : OpenQuestion where
  sections := [(.ES, "1155.003"), (.ES, "1155.005")]
  question := "Does the § 1155.005 cap on 'the aggregate fee of the guardian of the person and \
    guardian of the estate' limit a guardian of the estate when the ward has no guardian of \
    the person?"
  assumed := "Yes: `permittedBroad` and `permittedNarrow` both apply `within1155_005` \
    whenever there is a guardian of the estate."

theorem aggregateCapReachesEstateAlone_settled : Settled aggregateCapReachesEstateAlone := sorry
theorem grossIncomeOneFigure_settled : Settled grossIncomeOneFigure := sorry
theorem modificationPassesCeiling_settled : Settled modificationPassesCeiling := sorry
theorem lowFeeExceptionScope_settled : Settled lowFeeExceptionScope := sorry
theorem aggregateCapReachesPersonAlone_settled : Settled aggregateCapReachesPersonAlone := sorry

end CaseLaw

end TxLaw.Rules.ES.FiduciaryCompensation
