import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1992-marks-v-state-1767051/case.md`, formalized. -/

namespace Cases.C1767051

#date "the trial commenced" (date 1990 1 22)
def trialDay : Day := date 1990 1 22

/-- The offense day is not stated (it predates the 1 September 1989 repeal of
art. 4476-15). -/
def offenseDay : Day := date 1989 1 1

/-- Possession of a controlled substance, a felony, with two enhancement
allegations found true, punishment assessed by the jury. The degree is not
stated; third is used. -/
def marks : Convicted := { grade := .third, enhancement := .s1242bcd }

#rules marks offenseDay trialDay

#claim "Instruction on parole law and good conduct time was properly given (trial 22 January 1990)" :
  paroleCharge offenseDay trialDay marks ≠ .notOwed

#claim "It is the § 4(b) instruction for a habitual-offender range (quarter or 15 years, good conduct time)" :
  paroleCharge offenseDay trialDay marks = .quarterOrFifteen

#claim "The result does not turn on the unstated degree" :
  ([.third, .second, .first] : List Punishable).all
    (fun g => paroleCharge offenseDay trialDay { marks with grade := g } == .quarterOrFifteen) = true

#rejected "Appellant: art. 37.07 § 4 is unconstitutional, so no parole instruction could be given" :
  paroleCharge offenseDay trialDay marks = .notOwed

end Cases.C1767051
