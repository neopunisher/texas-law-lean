import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! In re Lock, 54 S.W.3d 305 (Tex. 2001). See case.md. -/

namespace Cases.InReLock

#date "the offense was committed (not stated; before the 1999 disciplinary judgment)" (date 1999 1 1)

/-- Pleaded guilty to possession of "one gram or more but less than four grams
of cocaine"; 1 g stands for the band. -/
def weight : Nat := 1_000

#rules HS.ControlledSubstancePossession.Group.pg1 weight

#claim "Possession of 1 to 4 grams of cocaine is a third degree felony (§ 481.115(c))" :
  HS.ControlledSubstancePossession.grade .pg1 weight = .third ∧
  HS.ControlledSubstancePossession.sub .pg1 weight = .c

end Cases.InReLock
