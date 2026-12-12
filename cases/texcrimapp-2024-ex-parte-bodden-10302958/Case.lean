import TxLaw.Cases.Harness
import TxLaw.Rules.PE.IdentityAndCardFraud
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2024-ex-parte-bodden-10302958/case.md`, formalized. -/

namespace Cases.C10302958

open TxLaw.Rules.PE.IdentityAndCardFraud

#date "the offense was committed" (date 2014 3 5)

/-- Items properly alleged: name and birth date (10), license numbers (4),
account numbers (6), social security numbers (7), names with addresses (11). -/
def items : Nat := 10 + 4 + 6 + 7 + 11

/-- After removing only the name / birth date double count from the indictment:
10 + 4 + 10 + 8 + 12. -/
def itemsOneErrorOnly : Nat := 10 + 4 + 10 + 8 + 12

/-- The indictment named sixteen people. -/
def possession : Possession := { livingPersons := 16 }

#rules possession items

#claim "38 items: second degree felony" : punishedAs items false false = .second

#claim "44 items (only the double count removed): still second degree" :
  gradeC itemsOneErrorOnly = .second

#rejected "First degree felony, 50 or more items (the conviction)" :
  punishedAs items false false = .first

end Cases.C10302958
