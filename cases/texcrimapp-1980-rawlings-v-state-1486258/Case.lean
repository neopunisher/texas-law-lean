import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-rawlings-v-state-1486258/case.md`, formalized. -/

namespace Cases.C1486258

/-- The opinion gives no offense date; 1 January 1977 is assumed. -/
def committed : Day := date 1977 1 1
#date "the theft was committed (assumed; not stated)" committed

/-- Theft of property worth less than $200 by a person with prior theft
convictions. No figure is given; $150 is used. Two is the fewest priors that make
it the felony the court describes. -/
def stolen : Theft.Facts := { value := 150_00, priorTheftConvictions := 2 }

#rules stolen

/-- The enhancement prior actually proved: a felony theft. `Prior` has no field
for what the earlier felony was. -/
def theftPrior : PE.RepeatFelonyOffenders.Prior := { kind := .other }

/-- The prior the State alleged and then abandoned: murder. -/
def murderPrior : PE.RepeatFelonyOffenders.Prior := { kind := .other }

/-- The third degree grade is the court's reading of former § 31.03(d)(4)(C). -/
def asTried : PE.RepeatFelonyOffenders.Facts := { grade := .third, priors := [theftPrior] }

def withMurderPrior : PE.RepeatFelonyOffenders.Facts := { grade := .third, priors := [murderPrior] }

#rules asTried

#claim "Theft under $200 with two or more prior theft convictions is a felony" :
  (Theft.grade stolen).isFelony = true

#claim "Held: a prior felony theft may not enhance this theft under § 12.42(a); third degree stands" :
  PE.RepeatFelonyOffenders.punishment asTried = .forGrade .third

#rejected "Trial court: punishment raised to second degree on the prior felony theft" :
  PE.RepeatFelonyOffenders.punishment asTried = .forGrade .second

#claim "Stated by the court: the murder conviction, had it been proved, would have enhanced under § 12.42(a)" :
  PE.RepeatFelonyOffenders.punishment withMurderPrior = .forGrade .second

end Cases.C1486258
