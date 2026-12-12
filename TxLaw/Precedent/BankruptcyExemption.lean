import TxLaw.Rules.BO.ChargingOrder
import TxLaw.Rules.PR.PersonalPropertyExemption

/-!
# Exempting property from a bankruptcy estate

11 U.S.C. §§ 541(a)(1) and 522(b) (not in this project: `words` are those the
Supreme Court of Texas used for them in No. 26-0127), the trustee's position
(*In re Jim Ross Tires, Inc.*, 379 B.R. 670, text likewise not here), the Texas
exemption of Prop. Code §§ 42.001–42.002, and *Klinek v. LuxeYard, Inc.*, 672
S.W.3d 830, on LLC interests.

The list of § 42.002 is not repeated here: `TxLaw.Rules.PR.PersonalPropertyExemption`
decides what it reaches. Not modelled: the federal exemption list, opt-out,
exemptions under other federal law claimed alongside the state's, homestead, and what a trustee may do with an interest in the estate.
-/

namespace TxLaw.Precedent.BankruptcyExemption

open TxLaw.Authority

def s541 : Node :=
  { key := "USC-11-541a1", kind := .statute
    cite := "11 U.S.C. § 541(a)(1)"
    supplies := "Filing creates an estate of all legal or equitable interests of the debtor in property at commencement."
    source := "data/raw/scotx/2026-12-04/txt/260127.txt"
    words := "“all legal or equitable interests of the debtor in property” as of the date of commencement" }

def s522 : Node :=
  { key := "USC-11-522b", kind := .statute
    cite := "11 U.S.C. § 522(b)"
    supplies := "A debtor may exempt property from the estate under federal law or the law of the domicile state."
    source := "data/raw/scotx/2026-12-04/txt/260127.txt"
    words := "a debtor may exempt certain property from the estate pursuant to either federal law or the law of the debtor’s domicile state"
    restsOn := ["USC-11-541a1"] }

def propCode42001 : Node :=
  { key := "PR-42.001", kind := .statute
    cite := "Tex. Prop. Code § 42.001(a)"
    supplies := "Personal property described in § 42.002 is exempt from seizure within the aggregate limits."
    source := "data/derived/text/PR.jsonl"
    words := "Personal property, as described in Section 42.002, is exempt from garnishment, attachment, execution, or other seizure if:"
    restsOn := ["PR-42.002"] }

def propCode42002 : Node :=
  { key := "PR-42.002", kind := .statute
    cite := "Tex. Prop. Code § 42.002(a)"
    supplies := "The list of exempt personal property."
    source := "data/derived/text/PR.jsonl"
    words := "The following personal property is exempt under Section 42.001(a):" }

def jimRossTires : Node :=
  { key := "379_BR_670", kind := .precedent
    cite := "In re Jim Ross Tires, Inc., 379 B.R. 670, 674 (S.D. Tex. 2007)"
    supplies := "A bankruptcy trustee generally stands in the debtor's shoes, with added power to avoid certain liens and transfers."
    source := "data/raw/scotx/2026-12-04/txt/260127.txt"
    words := "bankruptcy trustee “‘stands in the shoes’ of the debtor,”"
    restsOn := ["USC-11-541a1"] }

def klinek : Node :=
  { key := "672_SW3d_830", kind := .precedent
    cite := "Klinek v. LuxeYard, Inc., 672 S.W.3d 830, 839-40 (Tex. App.—Houston [14th Dist.] 2023, no pet.)"
    supplies := "An LLC membership interest is a non-exempt asset whose exclusive creditor's remedy is a charging order; turnover of it was an abuse of discretion where none of the circumstances in which some courts had allowed turnover was present."
    source := "data/raw/scotx/precedents/672_SW3d_830__9413689.txt"
    words := "A member's ownership interest in a limited liability company is a non-exempt asset."
    restsOn := ["BO-101.112"]
    alsoRelies := ["Gillet v. ZUPT, LLC, 523 S.W.3d 749 (Tex. App.—Houston [14th Dist.] 2017, no pet.)",
      "Heckert v. Heckert, No. 02-16-00213-CV, 2017 WL 5184840 (Tex. App.—Fort Worth, no pet.)"] }

/-- Which exemption system the debtor claims under (§ 522(b)). -/
inductive Scheme where
  | federal | domicileState
  deriving DecidableEq, Repr

/-- One piece of property and the debtor's claim to keep it. -/
structure Claim where
  /-- The debtor had a legal or equitable interest in it at commencement. -/
  interestAtCommencement : Bool
  scheme : Scheme
  /-- A federal law affirmatively exempts it. -/
  federalExempts : Bool := false
  /-- A law of the domicile state affirmatively exempts it from process. -/
  stateExempts : Bool := false
  deriving DecidableEq, Repr

def inEstate (c : Claim) : Bool := c.interestAtCommencement

/-- Property is withdrawn from the estate only by a law that exempts it. -/
def withdrawn (c : Claim) : Bool :=
  inEstate c &&
    match c.scheme with
    | .federal => c.federalExempts
    | .domicileState => c.stateExempts

/-- What stays for the trustee. -/
def availableToTrustee (c : Claim) : Bool := inEstate c && !withdrawn c

theorem no_exemption_stays (c : Claim) (hi : c.interestAtCommencement = true)
    (hf : c.federalExempts = false) (hs : c.stateExempts = false) :
    availableToTrustee c = true := by
  obtain ⟨i, s, f, st⟩ := c
  subst hi hf hs
  cases s <;> rfl

end TxLaw.Precedent.BankruptcyExemption
