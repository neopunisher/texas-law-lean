import TxLaw.Cases.Harness
import TxLaw.Rules.FI.MoneyServices
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FI.MoneyServices

/-! The facts of `cases/dob-2023-blockchain-com-order/case.md`, formalized.
An agency consent order without admission, not a court holding. -/

namespace Cases.Dob2023BlockchainComOrder

#date "the current text: the same conduct done now" (date 2026 12 11)
def committed : Day := date 2026 12 11

def fiatWallet : Dealing :=
  { receives := some .claim, holdsForCustomer := true, fee := true }

def stablecoinWallet : Dealing :=
  { receives := some stablecoin, holdsForCustomer := true, fee := true }

/-- Contrast, not in the order: a wallet for bitcoin only. -/
def bitcoinWallet : Dealing :=
  { receives := some bitcoin, holdsForCustomer := true, fee := true }

def company : Business := {}

#rules company fiatWallet committed

#claim "Holding customers' dollars in a wallet is money transmission" :
  needsTransmissionLicenseOn committed company fiatWallet = some true

#claim "Holding customers' stablecoin in a wallet is money transmission" :
  needsTransmissionLicenseOn committed company stablecoinWallet = some true

#claim "Holding only non-stablecoin virtual currency is not (memorandum 1037; not decided in this order)" :
  needsTransmissionLicenseOn committed company bitcoinWallet = some false

end Cases.Dob2023BlockchainComOrder
