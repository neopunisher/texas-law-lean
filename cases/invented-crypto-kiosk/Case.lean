import TxLaw.Cases.Harness
import TxLaw.Rules.FI.MoneyServices
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FI.MoneyServices

/-! The facts of `cases/invented-crypto-kiosk/case.md`, formalized.
Invented facts testing a published agency position; nothing here is a holding. -/

namespace Cases.InventedCryptoKiosk

#date "invented facts, dated today" (date 2026 12 11)
def committed : Day := date 2026 12 11

def atKiosk : Customer := { inPerson := true, atTexasLocation := true }

def ownStock : Dealing :=
  { customer := atKiosk, receives := some .currency, sendsBack := some bitcoin, spread := true }

def thirdParty : Dealing := { ownStock with passesOn := true }

def sellsStable : Dealing := { ownStock with sendsBack := some stablecoin }

def operator : Business := {}

def licensedOperator : Business := { moneyTransmissionLicense := true }

#rules operator ownStock committed

#claim "(a) A two-party sale of bitcoin needs no license" :
  needsTransmissionLicenseOn committed operator ownStock = some false

#claim "(b) Forwarding the cash to a third-party exchange needs one" :
  needsTransmissionLicenseOn committed operator thirdParty = some true

#claim "(c) Selling a stablecoin needs one" :
  needsTransmissionLicenseOn committed operator sellsStable = some true

#claim "(d) A licensee doing (a) does nothing unlicensed" :
  unlicensed licensedOperator ownStock = false

#claim "Cash for bitcoin is not currency exchange" :
  needsExchangeLicenseOn committed operator ownStock = some false

end Cases.InventedCryptoKiosk
