import TxLaw.Cases.Harness
import TxLaw.Rules.FI.MoneyServices
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FI.MoneyServices

/-! The facts of `cases/invented-currency-exchange/case.md`, formalized.
Invented facts; nothing here is a holding. -/

namespace Cases.InventedCurrencyExchange

#date "invented facts, dated today" (date 2026 12 11)
def committed : Day := date 2026 12 11

def pesos : Dealing :=
  { customer := { inPerson := true, atTexasLocation := true }, receives := some .currency,
    paysOtherGovernmentsCurrency := true, spread := true }

def booth : Business := {}
def bank : Business := { insuredDepository := true }

def boothVolume : ExchangeVolume := { inPersonOnly := true }
def mailVolume : ExchangeVolume :=
  { inPersonOnly := false, priorYearTexasVolume := 50_000_000_00 }

def sofa : Retailer := { purchase := 9_000_00, change := 80_00 }
def biggerSale : Retailer := { purchase := 12_000_00, change := 80_00 }

#rules booth pesos boothVolume sofa committed

#claim "The booth needs a currency exchange license and no transmission license" :
  needsExchangeLicenseOn committed booth pesos = some true ∧
  needsTransmissionLicenseOn committed booth pesos = some false

#claim "Its bond is $2,500" : exchangeBond boothVolume = 2_500_00

#claim "The mail-order company's bond is $500,000" : exchangeBond mailVolume = 500_000_00

#claim "The store may be exempted for a $9,000 sale with $80 change" :
  retailerExemptionAvailable sofa = true

#claim "Not for a $12,000 sale" : retailerExemptionAvailable biggerSale = false

#claim "The bank is exempt" :
  needsExchangeLicenseOn committed bank pesos = some false

end Cases.InventedCurrencyExchange
