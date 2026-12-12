import TxLaw.Cases.Harness
import TxLaw.Rules.FA.JuvenileTransfer
import TxLaw.Precedent.JuvenileWaiver
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent
open TxLaw.Rules.FA.JuvenileTransfer

/-! In re L.H., No. 25-0229 (Tex. Dec. 4, 2026). The facts of `case.md`,
formalized. -/

namespace Cases.Tex2026LH

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-the-matter-of-lh", kind := .decision
    cite := "In re L.H., No. 25-0229 (Tex. Dec. 4, 2026)"
    supplies := "In Family Code § 54.02(j)(4) \"practicable to proceed\" means to proceed toward adjudication; an earlier § 54.02(a) transfer attempt does not bar a (j) transfer."
    source := "data/raw/scotx/2026-12-04/txt/250229.txt"
    words := "We therefore hold that “practicable to proceed” means to proceed toward adjudication."
    restsOn := ["FA-54.02", "FA-51.0412", "997_SW2d_554", "711_SW3d_687", "443_SW3d_101",
      "532_SW3d_400"]
    alsoRelies := ["Brown v. City of Houston, 660 S.W.3d 749, 754 (Tex. 2023)",
      "Lowe v. State, 676 S.W.2d 658 (Tex. App.—Houston [1st Dist.] 1984)"] }

#date "the alleged offense (April 2021; day not stated)" (date 2021 4 1)

/-- L.H. at the (j) transfer hearing: 19, charged with a murder alleged at 16. -/
def lh : Respondent :=
  { ageNow := 19, ageAtOffense := 16, offense := .murder
    birthday18 := date 2022 7 15
    adjudicationMadeOrHeld := false
    practicableToAdjudicateFrom := none
    otherStep := some (date 2022 1 15)
    reasonBeyondStateControl := true
    dueDiligence := true
    probableCause := true }

#rules lh

#claim "The § 54.02(j) transfer was within the statute" :
  mayTransfer lh .adjudication = true

#rejected "Court of appeals: the transfer was unlawful because the State could 'do something' before the 18th birthday" :
  mayTransfer lh .adjudication = false

#claim "On the court of appeals' reading the same facts would not allow it" :
  mayTransfer lh .anyStep = false

#claim "Having sought transfer under § 54.02(a) first does not by itself make it practicable to proceed" :
  mayTransfer lh .adjudication = mayTransfer { lh with otherStep := none } .adjudication

/-- The court's hypothetical: a § 54.02(a) transfer reversed after the 18th
birthday. -/
def reversed : Respondent := { lh with previousTransferReversed := true, reasonBeyondStateControl := false }

#claim "Only the adjudication reading lets (j)(4)(B)(iii) reach a § 54.02(a) transfer reversed after the 18th birthday" :
  mayTransfer reversed .adjudication = true ∧ mayTransfer reversed .anyStep = false

/-! The juvenile court's retention of jurisdiction. Whether more than a scintilla
supports the finding is the Court's judgment and is not computed. -/

def pending : Pending :=
  { proceeding := .adjudication, birthday := date 2022 7 15, filed := date 2021 4 15
    diligenceFound := true }

#rules pending

end Cases.Tex2026LH
