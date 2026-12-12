import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2014-aekins-v-state-2949082/case.md`, formalized. -/

namespace Cases.C2949082

#date "the offenses were committed" (date 2012 2 2)

def mouthPenetration : Act := .penetration .sexualOrgan .mouth
def mouthContact : Act := .contact .sexualOrgan .mouth true
def fingerPenetration : Act := .penetration .sexualOrgan .hand

#rules mouthContact mouthPenetration

#claim "Contact and penetration by mouth in one act are one offense" :
  separateOffenses mouthContact mouthPenetration = some false

#rejected "Jury: contacting and penetrating by mouth are two offenses" :
  separateOffenses mouthContact mouthPenetration = some true

#claim "Penetration by finger and penetration by mouth may both be punished" :
  separateOffenses fingerPenetration mouthPenetration (distinctActs := true) = some true

end Cases.C2949082
