import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2945787

#date "the case was tried (stand-in)" (date 2009 6 1)

/-- Esther Garza, indicted for and convicted of possessing the same cocaine. -/
def garza : TxLaw.Rules.CR.StatementsAndSuppression.Witness := { chargedSameOrLesser := true }

def omitted : Instruction := { subject := .accompliceWitness }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 2009 6 1
def decided : Day := date 2012 11 21

def review : Review := { trial := tried, appealDecided := decided }

#rules garza
#rules review omitted

#claim "Garza is an accomplice as a matter of law and the jury had to be instructed" :
  TxLaw.Rules.CR.StatementsAndSuppression.accompliceCharge garza = .instructAccomplice
#claim "Omitting the instruction was error although nobody asked for it" :
  isError omitted = true
#claim "Without an objection, less than egregious harm does not reverse" :
  s3619 (preserved tried none) .some = false
#claim "With other evidence that could be disbelieved, the court weighs the record" :
  accompliceHarm true true = none
#rejected "Failure to read the charge aloud is structural error that reverses without a harm analysis" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C2945787
