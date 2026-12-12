import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-ex-parte-firo-5253048/case.md`, formalized. -/

namespace Cases.C5253048

/-- The opinion gives no offense date; 1 January 1988 is assumed. -/
def committed : Day := date 1988 1 1
#date "the theft was committed (assumed; not stated)" committed

/-- Property worth less than $750 (no figure given) and two prior theft
convictions. -/
def stolen : Theft.Facts := { value := 500_00, priorTheftConvictions := 2 }

#rules stolen

/-- The enhancement prior, a felony theft. `Prior` has no field for what the
earlier felony was. -/
def theftPrior : PE.RepeatFelonyOffenders.Prior := { kind := .other }

/-- The third degree grade is former § 31.03(e)(4)(E) as quoted. -/
def asPled : PE.RepeatFelonyOffenders.Facts := { grade := .third, priors := [theftPrior] }

#rules asPled

#claim "Theft under $750 with two or more prior theft convictions is a felony" :
  (Theft.grade stolen).isFelony = true

#claim "Held: a prior felony theft may not enhance it under § 12.42(a); third degree stands" :
  PE.RepeatFelonyOffenders.punishment asPled = .forGrade .third

#rejected "Plea judgment: fifteen years, punished as second degree on the prior felony theft" :
  PE.RepeatFelonyOffenders.punishment asPled = .forGrade .second

end Cases.C5253048
