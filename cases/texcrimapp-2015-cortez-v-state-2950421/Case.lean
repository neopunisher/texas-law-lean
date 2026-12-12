import TxLaw.Cases.Harness
import TxLaw.Rules.PE.IdentityAndCardFraud
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2015-cortez-v-state-2950421/case.md`, formalized. -/

namespace Cases.C2950421

open TxLaw.Rules.PE.IdentityAndCardFraud

#date "the offense was committed" (date 2010 11 25)

/-- The five people the indictment named. -/
def possession : Possession := { livingPersons := 5 }

/-- Items as the concurrence counts them for the two complainants whose papers
carried Cortez's fingerprints. -/
def itemsConcurrence : Nat := 7

/-- Items as the court of appeals counted them for the same two. -/
def itemsCourtOfAppeals : Nat := 9

#rules possession itemsConcurrence

#claim "Seven items of identifying information: third degree felony" :
  gradeC itemsConcurrence = .third

#claim "Nine items (court of appeals' count): third degree felony" :
  gradeC itemsCourtOfAppeals = .third

end Cases.C2950421
