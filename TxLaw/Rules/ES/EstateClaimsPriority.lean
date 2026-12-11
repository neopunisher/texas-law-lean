import TxLaw.Rules.Core

/-!
# Estates Code §§ 355.102–355.103: the classes of claims and the order of payment

Written from the official text as downloaded (current through 2025).

§ 355.102 sorts claims against an estate into eight classes; § 355.103 sets
the order in which a personal representative pays: (1) the capped funeral and
last-illness expenses, (2) allowances to the surviving spouse and children, (3)
expenses of administration and of preserving, safekeeping and managing the
estate, (4) "other claims against the estate in the order of the claims'
classifications". Read with them: § 353.104 (the family allowance is paid ahead
of everything but Class 1); §§ 353.053–353.054, 353.101–353.105 (the
allowances); § 355.108 (pro rata within a class); §§ 355.151, 355.153(a),
355.104 (secured claims); § 352.052 (named in (c)(2)); § 355.051 (allowance of
claims).

**Modelled.** Which subdivisions of § 355.102 describe a claim; the split of a
funeral or last-illness claim at the $15,000 cap; the tiers of § 355.103 in
payment order; a waterfall that pays them in turn, pays out exactly the lesser
of the funds and the demand, and never pays a later tier while an earlier one
is short.

**What the text does.** § 355.103 does not follow the class numbers: it puts
the allowances, which are no class at all, between Class 1 and Class 2
(`allowances_ahead_of_administration`). The two $15,000 caps are separate, not
pooled (`caps_not_pooled`). Both readings of "Any excess" in (b) end in Class 8,
because (i) takes in whatever (b)–(h) do not describe (`excess_readings_same_class`).

**Choices**, each marked "**A choice:**" and listed under `CaseLaw`: whether the
part of a funeral or last-illness claim the court does not approve as reasonable
under (b) stays a claim (here: yes, Class 8); which class governs a claim
described by more than one subdivision (`medicaid_last_illness_two_classes`);
and whether step (3) of § 355.103 reaches only (c)(1)–(2) or all of Class 2
(`class2_split_vs_pro_rata`).

**Not modelled.** Whether a claim is allowed or barred (§§ 355.051–355.066):
every amount here is taken to be an allowed claim; which statutes (f) and (g) name; what is "reasonable"; that Class 3 is paid from
the proceeds of its own collateral rather than a common fund (§ 355.104) — here
it is one tier whose amount is already limited to those proceeds; the order
among several liens on one property ((d), second sentence); preferred debts and
liens (§ 355.151(a)(2)); how a pro rata share is rounded; installments; how the
allowances are fixed or divided. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ES.EstateClaimsPriority

/-! ## 1. Types -/

/-- What § 355.102 asks about one claim: which descriptions it meets. A claim
may meet more than one. -/
structure ClaimFacts where
  /-- (b): funeral expenses, or a claim for reimbursement of them. -/ funeral : Bool := false
  /-- (b): expenses of the decedent's last illness, or reimbursement of them. -/
  lastIllness : Bool := false
  /-- (c)(1): expenses of administration. -/ administration : Bool := false
  /-- (c)(2): expenses of preserving, safekeeping and managing the estate,
  including § 352.052 fees and expenses. -/
  preservation : Bool := false
  /-- (c)(3): unpaid expenses of administration awarded in a guardianship of the decedent. -/
  guardianshipAdmin : Bool := false
  /-- (c)(4): court costs and commissions of a public probate administrator who
  has acted under Chapter 455. -/
  publicAdministrator : Bool := false
  /-- (d): a secured claim for money under § 355.151(a)(1), including a tax lien,
  to the extent the proceeds of the collateral can pay it. -/
  securedWithinProceeds : Bool := false
  /-- (e)(1)(A): child support confirmed by a court under Title 5, Family Code. -/
  childSupportJudgment : Bool := false
  /-- (e)(1)(B): child support administratively determined in a Title IV-D case. -/
  childSupportIVD : Bool := false
  /-- (e)(2): unpaid child support obligations under § 154.015, Family Code. -/
  childSupport154015 : Bool := false
  /-- (f): taxes, penalties and interest under the statutes (f) lists. -/ tax : Bool := false
  /-- (g): cost of confinement under § 501.017, Government Code. -/ confinement : Bool := false
  /-- (h): repayment of medical assistance paid by the state under Chapter 32,
  Human Resources Code, to or for the benefit of the decedent. -/
  medicaidRepayment : Bool := false
  deriving DecidableEq, Repr

/-- The amounts on one estate's claim docket, in cents, one field per kind of
claim, and the allowances § 355.103(2) puts among them. -/
structure Claims where
  /-- (b): funeral expenses claimed (and allowed; allowance under §§ 355.051 and
  following is not modelled). -/
  funeral : Nat := 0
  /-- (b): "a reasonable amount approved by the court" for funeral expenses. -/
  funeralApproved : Nat := funeral
  /-- (b): last-illness expenses claimed. -/ illness : Nat := 0
  /-- (b): the reasonable amount approved for last-illness expenses. -/
  illnessApproved : Nat := illness
  /-- § 355.103(2): allowances to the surviving spouse and children (the family
  allowance, § 353.101, and any allowance in lieu of exempt property, § 353.053). -/
  allowances : Nat := 0
  /-- (c)(1) -/ administration : Nat := 0
  /-- (c)(2) -/ preservation : Nat := 0
  /-- (c)(3) -/ guardianshipAdmin : Nat := 0
  /-- (c)(4) -/ publicAdministrator : Nat := 0
  /-- (d): secured claims, only so far as the collateral's proceeds pay them. -/ secured : Nat := 0
  /-- (e) -/ childSupport : Nat := 0
  /-- (f) -/ taxes : Nat := 0
  /-- (g) -/ confinement : Nat := 0
  /-- (h) -/ medicaid : Nat := 0
  /-- (i): every other claim, apart from what is left of the funeral and
  last-illness claims beyond Class 1, which is added in `class8`. -/
  other : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (b): "not to exceed $15,000" for each of funeral and last-illness expenses. -/
def cap : Nat := 15_000_00

/-- (b): Class 1 "composed of funeral expenses and expenses of the decedent's last illness". -/
def b (k : ClaimFacts) : Bool := k.funeral || k.lastIllness

/-- (c)(1)–(4): Class 2. -/
def c (k : ClaimFacts) : Bool :=
  k.administration || k.preservation || k.guardianshipAdmin || k.publicAdministrator

/-- (d): Class 3, "each secured claim for money under Section 355.151(a)(1) ...
to the extent the claim can be paid out of the proceeds". -/
def d (k : ClaimFacts) : Bool := k.securedWithinProceeds

/-- (e)(1)(A)–(B) and (e)(2): Class 4. -/
def e (k : ClaimFacts) : Bool := k.childSupportJudgment || k.childSupportIVD || k.childSupport154015

/-- (f): Class 5. -/
def f (k : ClaimFacts) : Bool := k.tax

/-- (g): Class 6. -/
def g (k : ClaimFacts) : Bool := k.confinement

/-- (h): Class 7. -/
def h (k : ClaimFacts) : Bool := k.medicaidRepayment

/-- (i): Class 8, "any other claims not described by Subsections (b)-(h)". -/
def i (k : ClaimFacts) : Bool := !(b k || c k || d k || e k || f k || g k || h k)

/-- Every class whose subdivision describes the claim, in class order. -/
def classes (k : ClaimFacts) : List Nat :=
  [(1, b k), (2, c k), (3, d k), (4, e k), (5, f k), (6, g k), (7, h k), (8, i k)].filterMap
    fun (n, p) => if p then some n else none

/-- The class of a claim. **A choice:** where more than one subdivision
describes the claim, the lowest-numbered class governs. The text gives no rule;
for a tax lien (d) names it expressly, which points the same way, but for the
state's Medicaid claim for last-illness care (b) and (h) both apply
(`medicaid_last_illness_two_classes`). Class 8 is never chosen alongside
another class: (i) is only for claims "not described by Subsections (b)-(h)". -/
def classOf (k : ClaimFacts) : Nat := (classes k).headD 8

/-- The class of the part of a Class 1 claim above the cap: "classified and
paid as other unsecured claims". If (c) or (e)–(h) still describes that part,
(i) keeps it out of Class 8, so it takes the class that describes it (the
lowest, by the same choice as `classOf`); otherwise it is Class 8. (d) is left
out because (b) calls the excess "unsecured". For an ordinary funeral or
medical bill that is Class 8. -/
def excessClass (k : ClaimFacts) : Nat :=
  if c k then 2 else if e k then 4 else if f k then 5 else if g k then 6
  else if h k then 7 else 8

/-- (b), first sentence: the part of one claim that is Class 1 — the amount
approved, never above the claim, "not to exceed $15,000". -/
def b1 (claimed approved : Nat) : Nat := min (min claimed approved) cap

/-- (b), last sentence, "Any excess", read narrowly: the approved amount above
the cap. -/
def bExcess (claimed approved : Nat) : Nat := min claimed approved - b1 claimed approved

/-- The broad reading of "Any excess": everything claimed beyond the Class 1
part, including what the court did not find reasonable. -/
def bExcessAll (claimed approved : Nat) : Nat := claimed - b1 claimed approved

/-- (i): the part of a funeral or last-illness claim the court did not approve
as "a reasonable amount". On the narrow reading of "excess" it is not in (b)'s
last sentence, and it is not Class 1, so (i) makes it Class 8 as a claim "not
described by Subsections (b)-(h)". **A choice:** the court's not approving it
under (b) is not itself a disallowance; the part stays a claim. Whether it is
allowed is for §§ 355.051 and following, not modelled. -/
def iUnapproved (claimed approved : Nat) : Nat := claimed - min claimed approved

/-- Class 1 on the docket: the two capped parts. -/
def class1 (x : Claims) : Nat := b1 x.funeral x.funeralApproved + b1 x.illness x.illnessApproved

/-- Class 2: (c)(1)–(4). -/
def class2 (x : Claims) : Nat :=
  x.administration + x.preservation + x.guardianshipAdmin + x.publicAdministrator

/-- Class 8: (i), plus the Class 1 excess under (b)'s last sentence, plus the
unapproved part under (i) (`iUnapproved`). Assumes the funeral and last-illness
claims meet no other subdivision. -/
def class8 (x : Claims) : Nat :=
  x.other + bExcess x.funeral x.funeralApproved + iUnapproved x.funeral x.funeralApproved
    + bExcess x.illness x.illnessApproved + iUnapproved x.illness x.illnessApproved

/-- § 355.103, as tiers in payment order: (1) funeral and last illness, each
"not to exceed $15,000" (read with (b)'s "reasonable amount approved", `b1`);
(2) "allowances made to the decedent's surviving spouse and children"; (3)
"expenses of administration and expenses incurred in preserving, safekeeping,
and managing the estate"; (4) "other claims ... in the order of the claims'
classifications". **A choice:** step (3) is read as (c)(1)–(2), whose words it
repeats, leaving (c)(3)–(4) to step (4) ahead of Class 3. But step (3) has no
qualifier: (c)(3), "unpaid expenses of administration awarded in a
guardianship", repeats "expenses of administration", and the (c)(4)
commissions are arguably administration expenses too. On that reading all of
Class 2 is paid at step (3), pro rata under § 355.108(a) (`class2ProRataTail`,
`class2_split_vs_pro_rata`). -/
def tiers (x : Claims) : List Nat :=
  [class1 x, x.allowances, x.administration + x.preservation,
   x.guardianshipAdmin + x.publicAdministrator,
   x.secured, x.childSupport, x.taxes, x.confinement, x.medicaid, class8 x]

/-- Paying tiers in turn from the funds on hand: each tier gets what it asks or
what is left, whichever is less. -/
def waterfall : Nat → List Nat → List Nat
  | _, [] => []
  | funds, t :: ts => min funds t :: waterfall (funds - min funds t) ts

/-- What each tier of § 355.103 is paid from `funds`. -/
def pay (funds : Nat) (x : Claims) : List Nat := waterfall funds (tiers x)

/-- The other reading of step (3): all of Class 2 is paid there as one tier
after the allowances, and § 355.108(a), "claims in that class shall be paid pro
rata", divides it. The share of the (c)(3)–(4) claims (rounded down). -/
def class2ProRataTail (funds : Nat) (x : Claims) : Nat :=
  let left := funds - min funds (class1 x) - min (funds - min funds (class1 x)) x.allowances
  let paid2 := min left (class2 x)
  if class2 x = 0 then 0 else paid2 * (x.guardianshipAdmin + x.publicAdministrator) / class2 x

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ES, "355.102"), (.ES, "355.103"), (.ES, "355.104"), (.ES, "355.108"),
   (.ES, "355.151"), (.ES, "355.153"), (.ES, "353.053"), (.ES, "353.054"),
   (.ES, "353.101"), (.ES, "353.102"), (.ES, "353.103"), (.ES, "353.104"),
   (.ES, "353.105"), (.ES, "352.052"), (.ES, "355.051")]

#guard citesExist cites

/-! ### Classification -/

/-- **Two classes for one claim.** The state's claim to be repaid Medicaid paid
for the last illness is a claim "for reimbursement of" last-illness expenses
under (b) and "for repayment of medical assistance payments" under (h) (the
legal point, entered here as facts). The text does not say whether the part
within the cap is Class 1 or Class 7; `classOf` picks Class 1. The part above
the cap is settled: (h) describes it, so (i) keeps it out of Class 8. -/
theorem medicaid_last_illness_two_classes :
    let k : ClaimFacts := { lastIllness := true, medicaidRepayment := true }
    classes k = [1, 7] ∧ classOf k = 1 ∧ i k = false ∧ excessClass k = 7 := by
  decide

/-- An ordinary funeral home's bill: Class 1, its excess Class 8. -/
example : classOf { funeral := true } = 1 ∧ excessClass { funeral := true } = 8 := by decide

/-! ### The $15,000 caps -/

/-- The Class 1 part of a claim never exceeds $15,000. -/
theorem b1_le_cap (cl ap : Nat) : b1 cl ap ≤ cap := by
  simp only [b1]; omega

/-- Splitting at the cap and at the approved amount loses nothing: the Class 1
part, the excess and the unapproved part add up to the whole claim. -/
theorem split_preserves_total (cl ap : Nat) :
    b1 cl ap + bExcess cl ap + iUnapproved cl ap = cl := by
  simp only [b1, bExcess, iUnapproved, cap]; omega

/-- **Both readings of "Any excess" end in Class 8.** Whatever the narrow
reading leaves out of (b)'s last sentence is the unapproved part, which (i)
takes in. So the amount that falls to Class 8 is the same on both readings. -/
theorem excess_readings_same_class (cl ap : Nat) :
    bExcess cl ap + iUnapproved cl ap = bExcessAll cl ap := by
  simp only [bExcess, iUnapproved, bExcessAll, b1, cap]; omega

/-- A $20,000 funeral bill of which the court approves $12,000 as reasonable:
$12,000 is Class 1, nothing is "excess" on the narrow reading, and the other
$8,000 is Class 8 by (i). -/
theorem unapproved_part_class8 :
    class1 { funeral := 20_000_00, funeralApproved := 12_000_00 } = 12_000_00 ∧
      bExcess 20_000_00 12_000_00 = 0 ∧
      class8 { funeral := 20_000_00, funeralApproved := 12_000_00 } = 8_000_00 := by
  simp [class1, class8, b1, bExcess, iUnapproved, cap]

/-- **The caps are separate.** $20,000 of funeral expenses and $5,000 of
last-illness expenses: $25,000 is under $30,000, yet $5,000 of the funeral bill
is Class 8. -/
theorem caps_not_pooled :
    class1 { funeral := 20_000_00, illness := 5_000_00 } = 20_000_00 ∧
      class8 { funeral := 20_000_00, illness := 5_000_00 } = 5_000_00 := by
  simp [class1, class8, b1, bExcess, iUnapproved, cap]

/-! ### The waterfall -/

theorem waterfall_zero (ts : List Nat) : waterfall 0 ts = ts.map (fun _ => 0) := by
  induction ts with
  | nil => rfl
  | cons t ts ih => simp [waterfall, ih]

theorem getD_map_zero (ts : List Nat) (m : Nat) : (ts.map (fun _ => (0 : Nat))).getD m 0 = 0 := by
  induction ts generalizing m with
  | nil => simp
  | cons u us ih => cases m <;> simp_all

/-- The waterfall pays out exactly the lesser of the funds and the total demand. -/
theorem waterfall_sum (funds : Nat) (ts : List Nat) :
    (waterfall funds ts).sum = min funds ts.sum := by
  induction ts generalizing funds with
  | nil => simp [waterfall]
  | cons t ts ih => simp only [waterfall, List.sum_cons, ih]; omega

/-- No tier is paid more than it asks. -/
theorem waterfall_le (funds : Nat) (ts : List Nat) (n : Nat) :
    (waterfall funds ts).getD n 0 ≤ ts.getD n 0 := by
  induction ts generalizing funds n with
  | nil => simp [waterfall]
  | cons t ts ih =>
    cases n with
    | zero => simp only [waterfall, List.getD_cons_zero]; omega
    | succ n => simp only [waterfall, List.getD_cons_succ]; exact ih _ _

/-- **No later tier is paid while an earlier one is short.** If tier `n` gets
less than it asks, every later tier gets nothing. -/
theorem waterfall_no_skip (funds : Nat) (ts : List Nat) (n m : Nat) (hnm : n < m)
    (hshort : (waterfall funds ts).getD n 0 < ts.getD n 0) :
    (waterfall funds ts).getD m 0 = 0 := by
  induction ts generalizing funds n m with
  | nil => simp [waterfall] at hshort
  | cons t ts ih =>
    cases m with
    | zero => omega
    | succ m =>
      cases n with
      | zero =>
        simp only [waterfall, List.getD_cons_zero] at hshort
        have h0 : funds - min funds t = 0 := by omega
        simp only [waterfall, List.getD_cons_succ, h0, waterfall_zero]
        exact getD_map_zero ts m
      | succ n =>
        simp only [waterfall, List.getD_cons_succ] at hshort ⊢
        exact ih _ n m (by omega) hshort

/-- More money on hand never pays any tier less. -/
theorem waterfall_mono (f₁ f₂ : Nat) (hf : f₁ ≤ f₂) (ts : List Nat) (n : Nat) :
    (waterfall f₁ ts).getD n 0 ≤ (waterfall f₂ ts).getD n 0 := by
  induction ts generalizing f₁ f₂ n with
  | nil => simp [waterfall]
  | cons t ts ih =>
    cases n with
    | zero => simp only [waterfall, List.getD_cons_zero]; omega
    | succ n => simp only [waterfall, List.getD_cons_succ]; exact ih _ _ (by omega) n

/-! ### § 355.103 against the class numbers -/

/-- The tiers of § 355.103 cover Classes 1–8 and the allowances exactly once:
splitting Class 2 between steps (3) and (4) neither drops nor doubles a claim. -/
theorem tiers_cover_classes (x : Claims) :
    (tiers x).sum = class1 x + x.allowances + class2 x + x.secured + x.childSupport
      + x.taxes + x.confinement + x.medicaid + class8 x := by
  simp only [tiers, class2, List.sum_cons, List.sum_nil]; omega

/-- **The allowances come ahead of Class 2.** If any expense of administration
or preservation is paid, the allowances (tier 1) were paid in full. -/
theorem allowances_ahead_of_administration (funds : Nat) (x : Claims)
    (h : 0 < (pay funds x).getD 2 0) : (pay funds x).getD 1 0 = x.allowances := by
  have hle := waterfall_le funds (tiers x) 1
  by_cases hs : (pay funds x).getD 1 0 < (tiers x).getD 1 0
  · have := waterfall_no_skip funds (tiers x) 1 2 (by omega) hs
    simp only [pay] at h; omega
  · simp only [pay, tiers, List.getD_cons_succ, List.getD_cons_zero] at hle hs ⊢; omega

/-- The same in a case: $10,000 on hand, a $10,000 family allowance and $10,000
of administration expenses. The allowance takes it all; the Class 2 claim gets
nothing. A feature of § 355.103(2) and § 353.104, not a defect. -/
theorem allowance_witness :
    pay 10_000_00 { allowances := 10_000_00, administration := 10_000_00 }
      = [0, 10_000_00, 0, 0, 0, 0, 0, 0, 0, 0] := by
  simp [pay, tiers, waterfall, class1, class8, b1, bExcess, iUnapproved, cap]

/-- **The two readings of step (3) differ.** $1,000 left after the allowances;
$1,000 of administration expenses ((c)(1)) and $1,000 of guardianship
administration expenses ((c)(3)), both Class 2. On this file's reading of step
(3) (`tiers`), the (c)(1) claim is paid in full and the (c)(3) claim gets
nothing; if step (3) takes all of Class 2, pro rata under § 355.108(a), each
gets $500. A witness for `CaseLaw.class2StepOrder`, not a defect in the text. -/
theorem class2_split_vs_pro_rata :
    let x : Claims := { administration := 1_000_00, guardianshipAdmin := 1_000_00 }
    (pay 1_000_00 x).getD 2 0 = 1_000_00 ∧ (pay 1_000_00 x).getD 3 0 = 0 ∧
      class2ProRataTail 1_000_00 x = 500_00 := by
  simp [pay, tiers, waterfall, class1, class8, class2, class2ProRataTail, b1, bExcess,
    iUnapproved, cap]

/-! ### Worked case -/

/-- $40,000 on hand; an $18,000 funeral, $4,000 of last-illness care, a $10,000
family allowance, $5,000 of administration expenses, $20,000 of credit cards.
Class 1 takes $19,000 ($15,000 + $4,000), the allowance $10,000, administration
$5,000, and Class 8 — the cards plus the $3,000 funeral excess, $23,000 — gets
the last $6,000. -/
example :
    pay 40_000_00 { funeral := 18_000_00, illness := 4_000_00, allowances := 10_000_00,
                    administration := 5_000_00, other := 20_000_00 }
      = [19_000_00, 10_000_00, 5_000_00, 0, 0, 0, 0, 0, 0, 6_000_00] := by
  simp [pay, tiers, waterfall, class1, class8, b1, bExcess, iUnapproved, cap]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `iUnapproved`, `class8` and everything built on them (`unapproved_part_class8`). -/
def whatIsTheExcess : OpenQuestion where
  sections := [(.ES, "355.102"), (.ES, "355.051")]
  question := "Under § 355.102(b), when the court approves as reasonable less than the funeral \
    or last-illness expenses claimed, is the court's not approving the rest a disallowance of \
    that part, or does the rest remain a claim, Class 8 either as \"excess\" under (b) or \
    under (i)?"
  assumed := "It remains a claim and is Class 8 (`iUnapproved`, `class8`); disallowance comes \
    only from §§ 355.051 and following, not modelled."

/-- `classOf`, `excessClass` (`medicaid_last_illness_two_classes`). -/
def overlappingClasses : OpenQuestion where
  sections := [(.ES, "355.102")]
  question := "When a claim is described by more than one of § 355.102(b)-(h), such as the \
    state's claim for Medicaid paid for the last illness (a claim 'for reimbursement of' \
    last-illness expenses under (b) and for repayment of medical assistance under (h)), is the \
    part within the $15,000 cap Class 1 or Class 7?"
  assumed := "The lowest-numbered class governs (`classOf`): Class 1. (The part above the cap \
    is Class 7, since (i) excludes claims (h) describes; `excessClass`.)"

/-- `tiers`, `pay` (`class2_split_vs_pro_rata`). -/
def class2StepOrder : OpenQuestion where
  sections := [(.ES, "355.103"), (.ES, "355.108")]
  question := "Does § 355.103(3), 'expenses of administration and expenses incurred in \
    preserving, safekeeping, and managing the estate', reach only § 355.102(c)(1)-(2), leaving \
    (c)(3) guardianship administration expenses and (c)(4) public probate administrator costs \
    and commissions to step (4); or does it reach all of Class 2 ((c)(3) repeats 'expenses of \
    administration'), so that when funds run out all of Class 2 is paid together at step (3), \
    pro rata under § 355.108(a)?"
  assumed := "Step (3) is (c)(1)-(2) only, and (c)(3)-(4) are paid at step (4) ahead of Class 3 \
    (`tiers`); § 355.108 applies only within a step (not modelled). The other reading is \
    `class2ProRataTail`."

theorem whatIsTheExcess_settled : Settled whatIsTheExcess := sorry
theorem overlappingClasses_settled : Settled overlappingClasses := sorry
theorem class2StepOrder_settled : Settled class2StepOrder := sorry

end CaseLaw

end TxLaw.Rules.ES.EstateClaimsPriority
