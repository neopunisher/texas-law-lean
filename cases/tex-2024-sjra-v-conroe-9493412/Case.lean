import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2024-sjra-v-conroe-9493412/case.md`, formalized. -/

namespace Cases.C9493412

#date "the Supreme Court ruled" (date 2024 4 12)

/-- The contracts' pre-suit mediation clause. -/
def mediationClause : Requirement :=
  { inStatute := false, required := true, dueBeforeSuit := true }

/-- Local Gov't Code § 271.154, which makes such a clause enforceable. -/
def s271154 : Requirement :=
  { inStatute := true, required := false, dueBeforeSuit := false }

#rules mediationClause
#rules s271154

#claim "The contractual mediation requirement is not jurisdictional" :
  jurisdictional mediationClause true (date 2024 4 12) = false

#claim "§ 271.154 is not a statutory prerequisite to suit" :
  isStatutoryPrerequisite s271154 = false ∧ jurisdictional s271154 true (date 2024 4 12) = false

#rejected "Court of appeals: failing to mediate deprived the trial court of jurisdiction" :
  jurisdictional mediationClause true (date 2024 4 12) = true

end Cases.C9493412
