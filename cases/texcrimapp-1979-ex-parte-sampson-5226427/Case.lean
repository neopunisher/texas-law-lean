import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1979-ex-parte-sampson-5226427/case.md`, formalized. -/

namespace Cases.C5226427

def committed : Day := date 1977 1 1
#date "the offense was committed (assumed; not in the opinion)" committed

/-- Theft of property worth over $20 and under $200; one prior theft
conviction found true. -/
def sampson : Theft.Facts := { value := 150_00, priorTheftConvictions := 1 }
/-- The same at the low end of the pleaded range. -/
def sampsonLow : Theft.Facts := { sampson with value := 50_00 }
/-- With both alleged priors. -/
def asIndicted : Theft.Facts := { sampson with priorTheftConvictions := 2 }

#rules sampson

#claim "Only a Class A misdemeanor is supported" :
  Theft.grade sampson = .classA

#claim "With both priors the indictment properly alleged a third degree felony" :
  Theft.grade asIndicted = .third

#rejected "Judgment below: a felony (18 years) on one prior found true" :
  (Theft.grade sampson).isFelony = true ∨ (Theft.grade sampsonLow).isFelony = true

end Cases.C5226427
