import TxLaw.Authority

/-!
# Invasion of privacy by intrusion

*Valenzuela v. Aquino*, 853 S.W.2d 512 (Tex. 1993), states two elements,
following Restatement § 652B; *Billings v. Atkinson*, 489 S.W.2d 858 (Tex.
1973), recognized the tort. *Billings* is not on disk: its words are taken from
*In re Liberty County Mutual* (Tex. Dec. 4, 2026), which quotes it.

*Liberty County* (2026) adds that an exchange of billing information a statute
permits without authorization is not an actionable invasion of privacy "absent
something more", and that the patient's own release also left the disclosure not
shown to be highly offensive. Both are in `shielded`. The Court does not define
"something more": it notes that no deception, no disclosure beyond the billing
information needed and no other use was alleged, and this module treats those
three as what would count, for the consent ground as well as the statutory one.
-/

namespace TxLaw.Precedent.IntrusionPrivacy

open TxLaw.Authority

def billings : Node :=
  { key := "489_SW2d_858", kind := .precedent
    cite := "Billings v. Atkinson, 489 S.W.2d 858, 859 (Tex. 1973)"
    supplies := "A willful, unwarranted invasion of privacy is actionable, including wrongful intrusion into private activities in such manner as to outrage or cause mental suffering, shame or humiliation to a person of ordinary sensibilities."
    source := "data/raw/scotx/2026-12-04/txt/250880_250932.txt"
    words := "or the wrongful intrusion into one’s private activities in such manner as to outrage or cause mental suffering, shame or humiliation to a person of ordinary sensibilities"
    alsoRelies := ["Restatement of Torts § 867 (1939)"] }

def valenzuela : Node :=
  { key := "853_SW2d_512", kind := .precedent
    cite := "Valenzuela v. Aquino, 853 S.W.2d 512, 513 (Tex. 1993)"
    supplies := "Intrusion requires an intentional intrusion on solitude, seclusion or private affairs that would be highly offensive to a reasonable person."
    source := "data/raw/scotx/precedents/853_SW2d_512.txt"
    words := "there are two elements to this cause of action: (1) an intentional intrusion"
    restsOn := ["489_SW2d_858"]
    alsoRelies := ["Restatement (Second) of Torts § 652B (1977)"] }

/-- One alleged intrusion. -/
structure Intrusion where
  intentional : Bool := true
  /-- Into another's solitude, seclusion, or private affairs or concerns. -/
  intoPrivateAffairs : Bool := true
  /-- A statute lets these parties exchange this information without the
  plaintiff's authorization. -/
  permittedByStatute : Bool := false
  /-- The plaintiff's own consent covers the exchange. -/
  consented : Bool := false
  deception : Bool := false
  disclosedMoreThanNeeded : Bool := false
  otherUse : Bool := false
  /-- Left to itself, whether a reasonable person would find it highly offensive:
  the court's or jury's judgment under the objective standard. -/
  offensiveToReasonablePerson : Bool := true
  deriving DecidableEq, Repr

/-- What this module counts as *Liberty County*'s "something more" (see the
module note). -/
def somethingMore (i : Intrusion) : Bool :=
  i.deception || i.disclosedMoreThanNeeded || i.otherUse

/-- A permitted or consented exchange with nothing more. -/
def shielded (i : Intrusion) : Bool :=
  (i.permittedByStatute || i.consented) && !somethingMore i

/-- *Valenzuela*'s second element, as *Liberty County* applies it. -/
def highlyOffensive (i : Intrusion) : Bool := !shielded i && i.offensiveToReasonablePerson

/-- Both elements. -/
def actionable (i : Intrusion) : Bool :=
  i.intentional && i.intoPrivateAffairs && highlyOffensive i

/-- A statute's permission is enough without consent, and consent is enough
without a statute. -/
theorem permission_or_consent_shields (i : Intrusion) (hm : somethingMore i = false)
    (h : i.permittedByStatute = true ∨ i.consented = true) : actionable i = false := by
  have : shielded i = true := by
    cases h with
    | inl h => simp [shielded, hm, h]
    | inr h => simp [shielded, hm, h]
  simp [actionable, highlyOffensive, this]

/-- With something more the shield is gone and the ordinary question returns. -/
theorem something_more_reopens (i : Intrusion) (hm : somethingMore i = true) :
    highlyOffensive i = i.offensiveToReasonablePerson := by
  simp [highlyOffensive, shielded, hm]

end TxLaw.Precedent.IntrusionPrivacy
