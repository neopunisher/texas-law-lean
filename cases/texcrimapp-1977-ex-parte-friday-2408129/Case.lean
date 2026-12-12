import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-ex-parte-friday-2408129/case.md`, formalized. -/

namespace Cases.C2408129

open PE.RepeatFelonyOffenders

#date "the offense was committed (not in the opinion; before September 1975)" (date 1975 1 1)

/-- Burglary, cause 1456 (1946), not used before. -/
def cause1456 : Prior := { kind := .other }

/-- Aggravated assault with a deadly weapon: third degree. -/
def friday : Facts := { grade := .third, priors := [cause1456] }

#rules friday

#claim "With the one usable prior, punishment is that of a second degree felony" :
  punishment friday = .forGrade .second

#rejected "The life sentence (vacated)" :
  punishment friday = .life

end Cases.C2408129
