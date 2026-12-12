import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1985-moron-v-state-1775233/case.md`, formalized. -/

namespace Cases.C1775233

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the offense was committed" (date 1979 2 1)

/-- The Hurst employee who says he stole the cement for Joe. -/
def garcia : Witness := { affirmativeAct := true, sharedIntent := true }

/-- Everything against Joe apart from the accomplices' testimony. -/
def againstJoe : List Item := [.offenseOccurred, .associationOnly, .motiveOrOpportunity]

/-- The same with the second accomplice's testimony added. -/
def withFulgum : List Item := .anotherAccomplice :: againstJoe

/-- The deputies' observation and photographs of Frank taking the load. -/
def againstFrank : List Item := [.eyewitness, .offenseOccurred]

#rules garcia againstJoe

#claim "Garcia is an accomplice as a matter of law and must be corroborated" :
  accompliceStatus garcia = .asMatterOfLaw ∧ corroborationRequired garcia = true

#claim "Joe: nothing apart from the accomplices tends to connect him; acquittal" :
  maySustainConviction garcia againstJoe = false

#claim "Another accomplice's testimony does not supply the corroboration" :
  maySustainConviction garcia withFulgum = false

#claim "Frank: evidence apart from the accomplices connects him" :
  tendsToConnect againstFrank = true ∧ maySustainConviction garcia againstFrank = true

#rejected "Court of appeals: Joe's truck in the photographs corroborates Garcia" :
  maySustainConviction garcia againstJoe = true

end Cases.C1775233
