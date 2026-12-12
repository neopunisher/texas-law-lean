import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2010-bennett-v-reynolds/case.md`, formalized. -/

namespace Cases.BennettVReynolds

-- The sale of the cattle: "summer and fall of 2000"; the day is not given.
#date "the conversion (summer or fall 2000; 1 June 2000 used)" (date 2000 6 1)
def committed : Day := date 2000 6 1

/-- Thirteen head of cattle sold in one transaction, netting $5,327.11. -/
def theft : Theft.Facts :=
  { value := 5_327_11, livestock := some { kind := .cattle, head := 13, singleTransaction := true } }

#rules theft committed

#claim "Stealing ten or more head of cattle under $100,000: a third-degree felony (§ 31.03(e)(5)(A), as in 2000)" :
  Theft.gradeOn committed theft = some .third

#claim "The same under the undated rule (today's text)" :
  Theft.grade theft = .third

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "No modelled version of § 31.03(e)–(f-2) reaches 1 June 2000 (the earliest is from 1 September 2011)" :
  Theft.versionOn committed = none

end Cases.BennettVReynolds
