import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1975-cooper-v-state-1786239/case.md`, formalized. -/

namespace Cases.C1786239

#date "the offense was committed" (date 1968 7 10)

/-- Fraud in the sale of a security, Securities Act art. 581-29C: a felony. -/
def offense : CR.CriminalLimitations.Facts := { kind := .other, grade := .third }

/-- No pendency of an earlier indictment was proved. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 1968 7 10, presented := date 1973 11 21 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Three-year felony limitation applies" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 3

#claim "With the tolling allegation unproved, the prosecution was barred" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

#rejected "Trial court (reversed): conviction on a prosecution presented in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

end Cases.C1786239
