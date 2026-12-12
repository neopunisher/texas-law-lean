import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ExemplaryDamagesCap
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.ExemplaryDamagesCap

/-! The facts of `cases/tex-2010-bennett-v-reynolds-2829160/case.md`, formalized. -/

namespace Cases.C2829160

#date "the cattle were sold (day not given)" (date 2000 9 1)

/-- Thirteen head of cattle sold in one transaction for $5,327.11. -/
def cattle : TxLaw.Rules.Theft.Facts :=
  { value := 5_327_11, livestock := some { kind := .cattle, head := 13, singleTransaction := true } }

/-- The conversion claim: $5,327.11 economic damages, conduct described in
Chapter 31 at the grade the theft rules give, committed intentionally. -/
def claim : Claim :=
  { findings := { economic := 5_327_11 },
    conduct := some { item := .c13, grade := TxLaw.Rules.Theft.grade cattle,
                      mental := .intentional } }

#rules cattle
#rules claim

#claim "Stealing the cattle is a third-degree felony" :
  TxLaw.Rules.Theft.grade cattle = .third

#claim "The $250,000 award against Bennett is not limited by § 41.008" :
  limited claim 250_000_00 = 250_000_00

#claim "The $1,000,000 award against the Corporation is not limited by § 41.008" :
  limit claim = none ∧ withinLimit claim 1_000_000_00 = true

#claim "Without the cap-lifting conduct the cap on these findings is $200,000" :
  limit { claim with conduct := none } = some 200_000_00

-- Not a holding: shows that the result turns on the cattle provision of § 31.03(e)(5)(A).
def otherProperty : TxLaw.Rules.Theft.Facts := { cattle with livestock := none }

def otherClaim : Claim :=
  { findings := { economic := 5_327_11 },
    conduct := some { item := .c13, grade := TxLaw.Rules.Theft.grade otherProperty,
                      mental := .intentional } }

#claim "Property of the same value that was not cattle would leave the cap in place" :
  limit otherClaim = some 200_000_00

end Cases.C2829160
