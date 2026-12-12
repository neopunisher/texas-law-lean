import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2429203

#date "the appeal was decided" (date 1991 9 25)

/-- James Woodley, indicted for the same conspiracy; dismissed for testimony. -/
def woodley : TxLaw.Rules.CR.StatementsAndSuppression.Witness := { chargedSameOrLesser := true }

def omitted : Instruction := { subject := .accompliceWitness }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 1989 1 1
def decided : Day := date 1991 9 25

def review : Review := { trial := tried, appealDecided := decided }

#rules woodley
#rules review omitted

#claim "Woodley's testimony called for an accomplice instruction" :
  TxLaw.Rules.CR.StatementsAndSuppression.accompliceCharge woodley = .instructAccomplice
#claim "Omitting it was error although not requested" : isError omitted = true
#claim "With some other evidence, however weak, the harm is weighed on the record" :
  accompliceHarm true true = none
#claim "Unobjected: only egregious harm reverses" :
  s3619 (preserved tried none) .some = false
#rejected "With nothing corroborating, the unobjected omission invariably reverses (Gonzales rule)" :
  (accompliceHarm false true).map (s3619 (preserved tried none)) = some true

end Cases.C2429203
