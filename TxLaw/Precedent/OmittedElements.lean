import TxLaw.CourtRules.JuryCharge

/-!
# Omitted elements: *Ramos* and *Payne*

*Ramos v. Frito-Lay, Inc.*, 784 S.W.2d 667 (Tex. 1990), and *State Department
of Highways & Public Transportation v. Payne*, 838 S.W.2d 235 (Tex. 1992),
apply Tex. R. Civ. P. 279. Both share its Lean definition,
`TxLaw.CourtRules.JuryCharge.status`.
-/

namespace TxLaw.Precedent.OmittedElements

open TxLaw.Authority TxLaw.CourtRules.JuryCharge

def ramos : Node :=
  { key := "784_SW2d_667", kind := .precedent
    cite := "Ramos v. Frito-Lay, Inc., 784 S.W.2d 667, 668 (Tex. 1990)"
    supplies := "Elements omitted from a partly submitted ground are deemed found only if no objection was made and some evidence supports them; a wholly omitted theory is waived."
    source := "data/raw/scotx/precedents/784_SW2d_667.txt"
    words := "the omitted elements are deemed found in support of the judgment if no objection is made and they are supported by some evidence"
    restsOn := ["TRCP-279"]
    alsoRelies := ["Strauss v. LaMark, 366 S.W.2d 555 (Tex. 1963)"] }

def payne : Node :=
  { key := "838_SW2d_235", kind := .precedent
    cite := "State Dep't of Highways & Pub. Transp. v. Payne, 838 S.W.2d 235, 241 (Tex. 1992)"
    supplies := "A request or objection by the opposing party keeps an omitted element from being deemed found."
    source := "data/raw/scotx/precedents/838_SW2d_235.txt"
    words := "A finding on this one element cannot be deemed in Payne's favor because the State objected to the omission by requesting a jury question on that issue."
    restsOn := ["TRCP-279"]
    alsoRelies := ["Morris v. Holt, 714 S.W.2d 311 (Tex. 1986)"] }

/-- *Payne*: once the opposing party has objected to the omission, neither the
evidence nor how the omission is classified lets an unfound element support a
judgment. -/
theorem objection_is_fatal (e : Element) (hc : e.conclusive = false) (hf : e.found = false)
    (ho : e.requestOrObjection = true) : supportsJudgment e = false := by
  cases h : supportsJudgment e with
  | false => rfl
  | true =>
    have := ((unfound_needs_deeming e hc hf).1 h).2.1
    rw [ho] at this
    cases this

end TxLaw.Precedent.OmittedElements
