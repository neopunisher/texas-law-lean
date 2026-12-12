import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1988-bender-v-state-1562849/case.md`, formalized. -/

namespace Cases.C1562849

#date "the plea was tried (assumed)" (date 1984 6 1)
def tried : Day := date 1984 6 1

def elements : List String := ["penetration", "child younger than 14", "not his spouse"]

/-- The written stipulation: what the child would testify, penetration only. -/
def stipulation : Evidence := { form := .writtenStipulation, covers := ["penetration"] }

/-- The plea of nolo contendere, which admits the whole allegation. -/
def plea : Evidence := { form := .pleaItself, covers := elements }

def conviction : Conviction := { elements := elements, evidence := [stipulation, plea] }

#rules conviction tried

#claim "Art. 1.15 required evidence and the stipulation does not meet it" :
  needsEvidence conviction.waiver.charge conviction.beforeJury = true ∧
    evidenceSatisfied conviction tried = false

#claim "Age and marriage are the elements left unproved" :
  unproved elements conviction.evidence conviction.consent tried =
    ["child younger than 14", "not his spouse"]

#claim "The plea by itself is not evidence" :
  sufficientEvidence elements [plea] {} tried = false

end Cases.C1562849
