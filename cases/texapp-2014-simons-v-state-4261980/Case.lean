import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4261980

open CR.StatementsAndSuppression

#date "the offense was committed" (date 2008 4 11)

/-- Justin Smith, charged as a co-defendant, testifying for the State. -/
def smith : Witness :=
  { chargedSameOrLesser := true, affirmativeAct := true }

/-- The evidence other than Smith's testimony. -/
def items : List Item :=
  [.ownAdmission, .fruitsOrWeapon, .withAccompliceNearOffense, .suspiciousConduct]

#rules smith items

#claim "Smith is an accomplice as a matter of law" :
  accompliceStatus smith = .asMatterOfLaw

#claim "Art. 38.14 asks for corroboration of Smith" : corroborationRequired smith = true

#claim "The non-accomplice evidence tends to connect appellant, so the conviction may stand" :
  maySustainConviction smith items = true

end Cases.C4261980
