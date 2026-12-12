import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-wages-v-state-1773842/case.md`, formalized. -/

namespace Cases.C1773842

open PE.RepeatFelonyOffenders

#date "the last of the three takings (13 June 1976)" (date 1976 6 13)

/-- The aggregated theft (third degree) with one previous felony conviction. -/
def wages : Facts := { grade := .third, priors := [{ kind := .other }] }

#rules wages

#claim "The aggregated third degree theft may be enhanced to a second degree felony" :
  punishment wages = .forGrade .second

#claim "Fifteen years and a day is within the enhanced range: two to twenty years" :
  minimum (punishment wages) = .years 2 ∧ maxConfinement .second = .years 20

#rejected "Appellant: the aggregated theft cannot also be enhanced, so it stays third degree" :
  punishment wages = .forGrade .third

end Cases.C1773842
