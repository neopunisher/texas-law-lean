import TxLaw.Cases.Harness
import TxLaw.Precedent.DefaultJudgment

open TxLaw.Rules TxLaw.Cases
open TxLaw.Precedent.DefaultJudgment

/-! The facts of `cases/tex-2026-doc-properties-v-ewc-franchise/case.md`, formalized. -/

namespace Cases.Tex2026DocPropertiesVEwcFranchise

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-doc-properties-v-ewc-franchise", kind := .decision
    cite := "DOC Properties, LLC v. EWC Franchise, LLC, No. 25-1068 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "A non-lawyer owner's appearance in person for his LLC, acknowledged by the court and not objected to, entitles the LLC to notice and precludes a no-answer default judgment against it."
    source := "data/raw/scotx/2026-12-04/txt/251068pc.txt"
    words := "We hold that, just as a non-attorney’s written answer filed on behalf of a corporation is sufficient to avoid a no-answer default judgment, Lohmann’s personal appearance at the hearing on behalf of DOC was sufficient to preclude a default judgment under these circumstances."
    restsOn := ["777_SW2d_390", "399_SW3d_313", "369_SW3d_809", "650_SW3d_372__6448461",
      "622_SW3d_835", "735_SW3d_917"]
    alsoRelies := ["Tabakman v. Tabakman, 728 S.W.3d 703, 707-08 (Tex. 2025)",
      "Tex. R. App. P. 59.1"] }

/-- What Lohmann did at the temporary injunction hearing: he contested EWC's
allegations on the merits and objected to its evidence. -/
def atHearing : Conduct := { invokesJudgment := true, recognizesAction := true }

/-- For himself. -/
def lohmann : Participation := { entity := false, conduct := atHearing, acknowledged := true }

/-- For DOC Properties, LLC, as the trial court acknowledged and EWC let pass. -/
def doc : Participation := { entity := true, conduct := atHearing, acknowledged := true }

/-- The default: rendered on EWC's motion without a hearing or notice. The
opinion does not discuss any fault of theirs in that; none is assumed. -/
def theDefault : Default := { noticeGiven := false }

#date "default judgment, a month after the hearing (assumed)" (date 2024 6 1)

#rules doc

#claim "Lohmann made a general appearance for himself" : appears lohmann = some true

#claim "His default cannot stand" :
  defeatedForWantOfNotice (appears lohmann) theDefault = some true

#claim "DOC appeared through him" : appears doc = some true

#claim "The default against DOC cannot stand either" :
  defeatedForWantOfNotice (appears doc) theDefault = some true

#rejected "Court of appeals: a non-attorney's attempt to appear for an LLC has no legal effect" :
  appears doc = some false

#claim "That view does give the court of appeals' split result" :
  noLegalEffectView lohmann = true ∧ noLegalEffectView doc = false

#claim "Had he only sat in the courtroom, neither would have appeared" :
  appears { doc with conduct := {} } = some false ∧
    appears { lohmann with conduct := {} } = some false

#claim "Over EWC's objection, the case would not decide it" :
  appears { doc with objected := true } = none

end Cases.Tex2026DocPropertiesVEwcFranchise
