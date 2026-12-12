import TxLaw.Cases.Harness
import TxLaw.Rules.BC.DataPrivacyAct
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.DataPrivacyAct

/-! The facts of `cases/invented-data-privacy-request/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedDataPrivacyRequest

#date "the request arrives (invented)" (date 2026 3 5)

def received : Day := date 2026 3 5
def retailer : Business := { conductsBusinessInTexas := true }
def smallShop : Business := { conductsBusinessInTexas := true, sbaSmallBusiness := true }
def resident : Individual := {}
def diagnosis : Data := { revealsProtectedTrait := true }

#rules retailer resident diagnosis received

#claim "The chapter reaches the retailer's data about her" :
  covered retailer resident diagnosis {} = true

#claim "The 45th day is a Sunday, so the answer is due Monday 20 April" :
  (respondBy received = date 2026 4 20) = true

#claim "Told in time and with a reason, the extension runs to 3 June" :
  (respondBy received (some { informedOn := date 2026 4 20 }) = date 2026 6 3) = true

#claim "The first request of the year is free" : mustBeFree 1 false = true

#claim "Keeping and using the diagnosis needs consent" :
  maySensitiveProcess diagnosis false = false

#claim "The small business may not sell it without consent either" :
  smallBusinessViolation smallShop diagnosis true false = true

#claim "The agent's opt-out of sales must be honored" :
  mustHonorAgent { on_ := date 2026 3 5, right := .optOutSale } = true

#claim "The agent cannot require deletion" :
  mustHonorAgent { on_ := date 2026 3 5, right := .delete } = false

#claim "A cure on the 30th day with a complete statement bars the suit" :
  cureBars (date 2026 5 1)
    { curedOn := some (date 2026 5 31), statementProvided := true, saysCured := true,
      consumerContactAvailable := true, saysConsumerNotified := true, documentation := true,
      policyChangesNeeded := true, saysPoliciesChanged := true } = true

#claim "She has no private suit" : maySue .consumerSelf = false

end Cases.InventedDataPrivacyRequest
