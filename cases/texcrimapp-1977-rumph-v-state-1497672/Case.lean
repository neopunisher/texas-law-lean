import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-rumph-v-state-1497672/case.md`, formalized. -/

namespace Cases.C1497672

open PE.RepeatFelonyOffenders

#date "the offense was committed (not in the opinion; 1974-1976)" (date 1975 1 1)

/-- The one previous felony conviction alleged and found true (no dates given). -/
def prior : Prior := { kind := .other }

/-- Aggravated assault on a peace officer, a third-degree felony, one prior. -/
def rumph : Facts := { grade := .third, priors := [prior] }

#rules rumph

#claim "Punished for a second-degree felony under § 12.42(a)" :
  punishment rumph = .forGrade .second

#rejected "The judgment's recital: habitual offender under § 12.42(d)" :
  S42.d rumph = true

end Cases.C1497672
