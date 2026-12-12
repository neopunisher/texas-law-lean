import TxLaw.Cases.Harness
import TxLaw.Rules.PE.IdentityAndCardFraud
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-ex-parte-warfield-4859900/case.md`, formalized. -/

namespace Cases.C4859900

open TxLaw.Rules.PE.IdentityAndCardFraud

#date "the offense was committed (date not stated; plea in 2013)" (date 2013 1 1)

def items : Nat := 6

/-- The opinion says nothing about whose information it was. -/
def possession : Possession := {}

#rules possession items

#claim "Six items: third degree felony" : gradeC items = .third

#rejected "Six items are a second degree felony (the conviction pleaded to)" :
  gradeC items = .second

#claim "A third degree felony allows up to ten years, so nine years is in range" :
  maxConfinement (gradeC items) = .years 10

end Cases.C4859900
