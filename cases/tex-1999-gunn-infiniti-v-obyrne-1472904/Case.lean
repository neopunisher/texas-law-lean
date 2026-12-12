import TxLaw.Cases.Harness
import TxLaw.Rules.BC.DtpaDamagesAndNotice
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1999-gunn-infiniti-v-obyrne-1472904/case.md`, formalized. -/

namespace Cases.C1472904

open TxLaw.Rules.BC.DtpaDamagesAndNotice

#date "the car was sold (year from the model year; day assumed)" (date 1993 6 1)

/-- The findings left after the mental anguish award was set aside. -/
def findings : Findings :=
  { economic := 10_500_00, mentalAnguish := 0, state := .knowing }

#rules findings

#claim "DTPA damages reformed to $31,500, three times actual damages" :
  maxAward findings = 31_500_00

#claim "The jury's $50,000 in additional damages exceeds the statutory limit" :
  additional findings < 50_000_00

#rejected "DTPA damages of $73,500 (trial court, affirmed by the court of appeals)" :
  73_500_00 ≤ maxAward findings

end Cases.C1472904
