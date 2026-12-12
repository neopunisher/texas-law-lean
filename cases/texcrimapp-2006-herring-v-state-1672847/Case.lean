import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/texcrimapp-2006-herring-v-state-1672847/case.md`, formalized. -/

namespace Cases.C1672847

#date "the offense was committed (a Saturday in December 2002)" (date 2002 12 7)
def committed : Day := date 2002 12 7

/-- A knife spoken of and never seen or felt, with a threat to kill. -/
def unseenKnife : RobberyFacts :=
  { timing := .duringTheft, threatened := true, putInFear := true, threatMental := .intentional,
    weapon := { possessed := true, capableAsUsed := true, spokenOf := true } }

#rules unseenKnife committed

#claim "Trial court's judgment reinstated: aggravated robbery, first degree" :
  robberyGradeOn committed unseenKnife = some .first

#claim "The knife was used or exhibited although never seen or felt" :
  aggravatedRobberyOn committed unseenKnife = true

#rejected "Court of appeals: only the lesser included robbery, second degree" :
  robberyGradeOn committed unseenKnife = some .second

end Cases.C1672847
