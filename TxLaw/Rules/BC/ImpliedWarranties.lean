import TxLaw.Rules.Core

/-!
# Business & Commerce Code §§ 2.314–2.316: implied warranties in a sale of goods

From the official text, current through 2025 (§ 2.316 last amended by Acts
1979, 66th Leg., ch. 99).

**What turns on the words.** A spoken disclaimer can exclude merchantability if
it mentions the word, but fitness can be excluded under (b) only "by a writing
and conspicuous" (`oral_disclaimer`). "As is" under (c)(1) excludes both without
either formality.

**Modelled.** When each warranty arises (§§ 2.314(a), 2.315); the six minimum
standards of merchantable goods (§ 2.314(b)); exclusion under § 2.316(b)–(c);
the defects an examination should have revealed ((c)(2)); (e) and (f).

**Not modelled.** Express warranties and construing them with disclaimers
((a)); warranties from course of dealing (§ 2.314(c)); limits on remedies (d);
conspicuousness itself (§ 1.201(b)(10), a finding); express warranties
displacing inconsistent implied ones (§ 2.317(3)); parol evidence (§ 2.202);
notice of breach (§ 2.607); the DTPA. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.ImpliedWarranties

inductive Warranty where
  | merchantability | fitness
  deriving DecidableEq, Repr

/-- What is sold. § 2.316(e)–(f). -/
inductive Subject where
  | goods
  /-- "human blood, blood plasma, or other human tissue or organs from a blood
  bank or reservoir". (e) -/
  | bloodOrTissue
  /-- "livestock or its unborn young". (f) -/
  | livestock
  deriving DecidableEq, Repr

structure Sale where
  subject : Subject := .goods
  /-- "the seller is a merchant with respect to goods of that kind". § 2.314(a) -/
  merchantOfKind : Bool
  /-- The seller "has reason to know any particular purpose for which the goods
  are required". § 2.315 -/
  sellerKnowsPurpose : Bool := false
  /-- And has reason to know "that the buyer is relying on the seller's skill or
  judgment". § 2.315 -/
  reasonToKnowBuyerRelies : Bool := false
  deriving DecidableEq, Repr

/-- The words and conduct said to exclude a warranty. A sale may carry several:
a spoken one and a written clause for each warranty. -/
structure Disclaimer where
  /-- Said aloud, and "the language must mention merchantability". (b) -/
  saidMerchantability : Bool := false
  /-- Fitness excluded aloud, which (b) does not allow: "by a writing". -/
  saidFitness : Bool := false
  /-- A written clause mentioning merchantability, with whether it is
  conspicuous; `none` if there is none. (b) -/
  merchantabilityClause : Option Bool := none
  /-- A written clause excluding fitness, with whether it is conspicuous. (b) -/
  fitnessClause : Option Bool := none
  /-- "as is", "with all faults" or other language that "calls the buyer's
  attention to the exclusion of warranties". (c)(1) -/
  asIs : Bool := false
  /-- "unless the circumstances indicate otherwise". (c)(1) -/
  circumstancesIndicateOtherwise : Bool := false
  /-- Excluded "by course of dealing or course of performance or usage of
  trade". (c)(3) -/
  byDealingOrUsage : Bool := false
  deriving DecidableEq, Repr

/-- (b): for merchantability, mention it, and "in case of a writing" be
conspicuous; for fitness, "by a writing and conspicuous". -/
def excludedByB (w : Warranty) (d : Disclaimer) : Bool :=
  match w with
  | .merchantability => d.saidMerchantability || d.merchantabilityClause == some true
  | .fitness => d.fitnessClause == some true

/-- (c)(1): "all implied warranties are excluded by expressions like 'as is'".
**A choice:** no conspicuousness is asked; see `CaseLaw.asIsConspicuous`. -/
def excludedByAsIs (d : Disclaimer) : Bool := d.asIs && !d.circumstancesIndicateOtherwise

/-- (b), (c)(1), (c)(3). -/
def excluded (w : Warranty) (d : Disclaimer) : Bool :=
  excludedByB w d || excludedByAsIs d || d.byDealingOrUsage

/-- §§ 2.314(a) and 2.315: does the warranty's own condition hold? -/
def conditions (w : Warranty) (s : Sale) : Bool :=
  match w with
  | .merchantability => s.merchantOfKind
  | .fitness => s.sellerKnowsPurpose && s.reasonToKnowBuyerRelies

/-- Is the warranty implied in the sale? -/
def implied (w : Warranty) (s : Sale) (d : Disclaimer) : Bool :=
  s.subject == .goods && conditions w s && !excluded w d

/-- (c)(2): "before entering into the contract" the buyer examined "as fully as he
desired or has refused to examine", and this is a defect "which an examination
ought in the circumstances to have revealed". -/
structure Defect where
  examinedOrRefused : Bool := false
  examinationWouldReveal : Bool := false
  deriving DecidableEq, Repr

/-- Does an implied warranty reach this defect? -/
def reaches (w : Warranty) (s : Sale) (d : Disclaimer) (x : Defect) : Bool :=
  implied w s d && !(x.examinedOrRefused && x.examinationWouldReveal)

/-- § 2.314(b): "Goods to be merchantable must be at least such as" pass (1)–(6). -/
structure Quality where
  passWithoutObjection : Bool := true
  /-- "in the case of fungible goods, are of fair average quality". (2) -/
  fungible : Bool := false
  fairAverageQuality : Bool := true
  fitForOrdinaryPurposes : Bool := true
  evenKindQualityQuantity : Bool := true
  adequatelyPackagedAndLabeled : Bool := true
  conformsToLabel : Bool := true
  deriving DecidableEq, Repr

def merchantable (q : Quality) : Bool :=
  q.passWithoutObjection && (!q.fungible || q.fairAverageQuality) && q.fitForOrdinaryPurposes &&
    q.evenKindQualityQuantity && q.adequatelyPackagedAndLabeled && q.conformsToLabel

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BC, "2.314"), (.BC, "2.315"), (.BC, "2.316"), (.BC, "2.317"), (.BC, "2.202"),
   (.BC, "2.607"), (.BC, "1.201")]

#guard citesExist cites

/-- **A spoken disclaimer that names merchantability excludes it, and cannot
exclude fitness.** -/
theorem oral_disclaimer (s : Sale) :
    let d : Disclaimer := { saidMerchantability := true, saidFitness := true }
    implied .merchantability s d = false ∧ excluded .fitness d = false := by
  refine ⟨?_, by decide⟩
  simp [implied, excluded, excludedByB]

/-- **"As is" excludes both**, unless the circumstances indicate otherwise. -/
theorem as_is_excludes_all (w : Warranty) (s : Sale) (d : Disclaimer) (h : d.asIs = true)
    (hc : d.circumstancesIndicateOtherwise = false) : implied w s d = false := by
  simp [implied, excluded, excludedByAsIs, h, hc]

/-- No implied warranty in a sale of livestock or of blood and tissue. -/
theorem no_warranty_in_livestock (w : Warranty) (s : Sale) (d : Disclaimer)
    (h : s.subject ≠ .goods) : implied w s d = false := by
  simp [implied, h]

example : implied .merchantability { merchantOfKind := true } {} = true := by decide
example : implied .merchantability { merchantOfKind := false } {} = false := by decide
example : implied .fitness {
    merchantOfKind := false, sellerKnowsPurpose := true,
    reasonToKnowBuyerRelies := true } {} = true := by decide
/-- A written disclaimer in small print that mentions merchantability fails. -/
example : implied .merchantability { merchantOfKind := true }
    { merchantabilityClause := some false } = true := by decide
/-- Said aloud and repeated in small print: the spoken words still exclude it. -/
example : implied .merchantability { merchantOfKind := true }
    { saidMerchantability := true, merchantabilityClause := some false } = false := by decide
example : reaches .merchantability { merchantOfKind := true } {}
    { examinedOrRefused := true, examinationWouldReveal := true } = false := by decide
example : merchantable { fungible := true, fairAverageQuality := false } = false := by decide
example : merchantable { fairAverageQuality := false } = true := by decide

namespace CaseLaw

/-- `excludedByAsIs`. -/
def asIsConspicuous : OpenQuestion where
  sections := [(.BC, "2.316")]
  question := "§ 2.316(b) asks a written exclusion to be conspicuous; (c)(1), 'Notwithstanding \
    Subsection (b)', excludes implied warranties by expressions like 'as is' and says nothing \
    about conspicuousness. Must a written 'as is' clause be conspicuous?"
  assumed := "No (`excludedByAsIs`), as the words of (c)(1) stand. The case law has not been \
    searched for this block."

theorem asIsConspicuous_settled : Settled asIsConspicuous := sorry

end CaseLaw

end TxLaw.Rules.BC.ImpliedWarranties
