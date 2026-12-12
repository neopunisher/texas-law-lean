import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-casanova-v-state-2945788/case.md`, formalized. -/

namespace Cases.C2945788

open TxLaw.Rules.CR

#date "the offense was committed" (date 2007 1 3)

/-- Esther Garza: testified for the State; herself indicted for, and pleaded
guilty to, possession of the identical cocaine. -/
def garza : StatementsAndSuppression.Witness := { chargedSameOrLesser := true }

/-- The evidence apart from hers: the cocaine was in the hotel room he shared
with her, and an officer testified he admitted smoking crack that day. -/
def otherEvidence : List StatementsAndSuppression.Item :=
  [.presentNearScene, .ownAdmission]

#rules garza otherEvidence

#claim "Garza was an accomplice as a matter of law" :
  StatementsAndSuppression.accompliceStatus garza = .asMatterOfLaw

#claim "The accomplice-witness instruction had to be given" :
  StatementsAndSuppression.accompliceCharge garza = .instructAccomplice

#claim "Her testimony needed corroboration" :
  StatementsAndSuppression.corroborationRequired garza = true

#claim "The non-accomplice evidence tends to connect him with the offense" :
  StatementsAndSuppression.maySustainConviction garza otherEvidence = true

#rejected "Court of appeals: the evidence failed to tend to connect him" :
  StatementsAndSuppression.maySustainConviction garza otherEvidence = false

#claim "No objection: some harm is not enough to reverse" :
  JuryChargeAndPunishment.s3619 false .some = false

#claim "No objection: egregious harm would reverse" :
  JuryChargeAndPunishment.s3619 false .egregious = true

#claim "Possession of less than one gram of cocaine is a state jail felony" :
  TxLaw.Rules.HS.ControlledSubstancePossession.grade .pg1 500 = .stateJail

end Cases.C2945788
