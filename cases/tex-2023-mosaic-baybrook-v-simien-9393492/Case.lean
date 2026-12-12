import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2023-mosaic-baybrook-v-simien-9393492/case.md`,
formalized. -/

namespace Cases.C9393492

#date "the trial court signed the class certification order" (date 2018 10 24)

/-- The order granting Simien's motion for class certification. -/
def certification : Order :=
  { signed := date 2018 10 24, actionFiled := date 2017 1 1, motion := .classCertification,
    outcome := .granted }

/-- Review of the class certification appeal (Simien 2); no dissent or conflict
is relied on. -/
def simien2 : Review :=
  { orderSigned := date 2018 10 24, actionFiled := date 2017 1 1, interlocutory := true,
    under51_014a := subdivisions certification }

/-- Review of the permitted appeal of the partial summary judgment (Simien 1),
which the court of appeals refused. -/
def simien1 : Review :=
  { orderSigned := date 2018 10 24, actionFiled := date 2017 1 1, interlocutory := true,
    permissive := true }

#rules certification
#rules simien2

#claim "The class certification order is appealable under § 51.014(a)(3)" :
  subdivisions certification = [3]

#claim "The Supreme Court may review the certification appeal without a conflict" :
  finalInCourtOfAppeals simien2 = false

#claim "It may review the permitted summary-judgment appeal although the court of appeals refused it" :
  finalInCourtOfAppeals simien1 = false

end Cases.C9393492
