import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! Ex parte Carpenter, WR-95,319-01 (Tex. Crim. App. Jan. 10, 2024)
(Yeary, J., concurring). See case.md. -/

namespace Cases.ExParteCarpenter

#date "the offense was committed (not stated; plea in May 2023)" (date 2023 1 1)

/-- The plea: "between one and four grams" of methamphetamine; 1 g stands for the band. -/
def pleaded : Nat := 1_000
/-- The lab: "0.72 grams (plus or minus 0.09 grams)". -/
def tested : Nat := 720
/-- The top of the lab's margin. -/
def testedHigh : Nat := 810

#rules HS.ControlledSubstancePossession.Group.pg1 pleaded
#rules HS.ControlledSubstancePossession.Group.pg1 tested

#claim "Possession of 1 to 4 grams is a third degree felony (§ 481.115(c))" :
  HS.ControlledSubstancePossession.grade .pg1 pleaded = .third

#claim "On the lab weight he is at most guilty of possessing less than one gram (§ 481.115(b))" :
  HS.ControlledSubstancePossession.sub .pg1 tested = .b ∧
  HS.ControlledSubstancePossession.sub .pg1 testedHigh = .b

end Cases.ExParteCarpenter
