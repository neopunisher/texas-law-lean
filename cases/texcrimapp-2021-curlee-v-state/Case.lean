import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! Curlee v. State, 620 S.W.3d 767 (Tex. Crim. App. 2021). See case.md. -/

namespace Cases.CurleeVState

#date "the offense was committed (December 2017; day not stated)" (date 2017 12 1)

/-- The tested baggie: methamphetamine, net weight 1.49 grams. -/
def weight : Nat := 1_490

#rules HS.ControlledSubstancePossession.Group.pg1 weight

#claim "Possession of 1 to 4 grams of methamphetamine is a third degree felony (§ 481.115(c))" :
  HS.ControlledSubstancePossession.grade .pg1 weight = .third ∧
  HS.ControlledSubstancePossession.sub .pg1 weight = .c

end Cases.CurleeVState
