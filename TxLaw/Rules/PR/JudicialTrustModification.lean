import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Property Code § 112.054: judicial modification, reformation or termination of
a trust

On the petition of a trustee or beneficiary a court "may order" a trust
modified or terminated (a) or reformed (b-1) on the listed grounds. The text is
today's (last amended 2019). Subsection (f) says (b-1) is not the exclusive
basis for reformation. Whether the section excludes other ways to *continue* a
trust is case law: `TxLaw.Precedent.RemedialExclusivity`.

Not modelled: deemed consent under (d), retroactivity under (c), and the (b)
direction to follow the settlor's probable intention.
-/

namespace TxLaw.Rules.PR.JudicialTrustModification

open TxLaw.Rules TxLaw.Authority

def s112_054 : Node :=
  { key := "PR-112.054", kind := .statute, cite := "Tex. Prop. Code § 112.054"
    supplies := "On a trustee's or beneficiary's petition a court may modify, terminate or reform a trust on the listed grounds."
    source := "data/derived/text/PR.jsonl"
    words := "On the petition of a trustee or a beneficiary, a court may order that the trustee be changed, that the terms of the trust be modified" }

structure Petition where
  /-- The petitioner is a trustee or a beneficiary. -/
  byTrusteeOrBeneficiary : Bool
  /-- (a)(1): purposes fulfilled, illegal or impossible. -/
  purposesFulfilledOrImpossible : Bool := false
  /-- (a)(2): unanticipated circumstances; the order furthers the purposes. -/
  unanticipatedCircumstances : Bool := false
  /-- (a)(3), (b-1)(1): administrative terms, to prevent waste or impairment. -/
  preventsWaste : Bool := false
  /-- (a)(4), (b-1)(2): tax objectives or governmental benefits. -/
  taxOrBenefits : Bool := false
  /-- (a)(5): continuance not necessary to, or the order not inconsistent with,
  a material purpose. -/
  noMaterialPurposeHarmed : Bool := false
  /-- (d): all beneficiaries consented or are deemed to have. -/
  allBeneficiariesConsent : Bool := false
  /-- (b-1)(3): a scrivener's error. -/
  scrivenerError : Bool := false
  /-- (e): the settlor's intent shown by clear and convincing evidence. -/
  intentClearAndConvincing : Bool := false
  deriving DecidableEq, Repr

/-- § 112.054(a), (d): the court may modify or terminate. -/
def mayModify (p : Petition) : Bool :=
  p.byTrusteeOrBeneficiary &&
    (p.purposesFulfilledOrImpossible || p.unanticipatedCircumstances || p.preventsWaste
      || p.taxOrBenefits || (p.noMaterialPurposeHarmed && p.allBeneficiariesConsent))

/-- § 112.054(b-1), (e): the court may reform. -/
def mayReform (p : Petition) : Bool :=
  p.byTrusteeOrBeneficiary &&
    (p.preventsWaste || p.taxOrBenefits || (p.scrivenerError && p.intentClearAndConvincing))

def cites : List (Code × String) := [(.PR, "112.054")]

#guard citesExist cites

/-- The material-purpose ground alone needs every beneficiary's consent. -/
theorem material_purpose_needs_consent :
    mayModify { byTrusteeOrBeneficiary := true, noMaterialPurposeHarmed := true } = false := by
  decide

theorem stranger_cannot_petition (p : Petition) (h : p.byTrusteeOrBeneficiary = false) :
    mayModify p = false ∧ mayReform p = false := by
  simp [mayModify, mayReform, h]

end TxLaw.Rules.PR.JudicialTrustModification
