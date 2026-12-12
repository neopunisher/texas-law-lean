import TxLaw.Cases.Harness
import TxLaw.Rules.FI.MoneyServices
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FI.MoneyServices

/-! The facts of `cases/dob-2026-coinflip-order/case.md`, formalized.
An agency consent order without admission, not a court holding. -/

namespace Cases.Dob2026CoinflipOrder

#date "the affiliate's stablecoin sales began" (date 2024 2 13)
def committed : Day := date 2024 2 13

def buyer : Customer := { givenAddressInTexas := true }

/-- The Order Desk sale of stablecoin. -/
def orderDeskSale : Dealing :=
  { customer := buyer, receives := some .claim, sendsBack := some stablecoin, spread := true }

/-- Contrast, not in the order: the same sale of bitcoin from the seller's stock. -/
def boughtBitcoin : Dealing :=
  { customer := buyer, receives := some .claim, sendsBack := some bitcoin, spread := true }

/-- Unlicensed, no delegate contract, no exemption (finding e). -/
def affiliate : Business := {}

def enforcement : Enforcement :=
  { pattern := true, transactions := 1,
    continuingDays := (date 2025 10 1).n - (date 2024 2 13).n }

#rules affiliate orderDeskSale enforcement committed

#claim "Selling stablecoin required a money transmission license" :
  needsTransmissionLicenseOn committed affiliate orderDeskSale = some true

#claim "No exclusion or exemption applied" : excusedTransmission affiliate = false

#claim "The sales were unlicensed money transmission" :
  unlicensed affiliate orderDeskSale = true ∧ inForceOn committed = true

#claim "Selling non-stablecoin virtual currency from stock is not money transmission (memorandum 1037; not decided in this order)" :
  needsTransmissionLicenseOn committed affiliate boughtBitcoin = some false

#claim "The $40,839.75 penalty is within the statutory maximum" :
  (maxAdminPenaltyOn committed enforcement).map (fun m => decide (40_839_75 ≤ m)) = some true

end Cases.Dob2026CoinflipOrder
