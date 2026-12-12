import TxLaw.Cases.Harness
import TxLaw.Rules.FI.MoneyServices
import TxLaw.Rules.FI.DigitalAssetServiceProviders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.FI

/-! The facts of `cases/invented-crypto-exchanges/case.md`, formalized.
Invented facts; nothing here is a holding. -/

namespace Cases.InventedCryptoExchanges

#date "invented facts, dated today" (date 2026 12 11)
def committed : Day := date 2026 12 11

open MoneyServices (Dealing Business Balance Portfolio Enforcement)

def lanternDeposit : Dealing :=
  { receives := some .claim, holdsForCustomer := true, fee := true }

def lanternStablecoin : Dealing :=
  { receives := some MoneyServices.stablecoin, holdsForCustomer := true, fee := true }

def cedarDeposit : Dealing :=
  { receives := some MoneyServices.bitcoin, holdsForCustomer := true,
    sendsBack := some MoneyServices.bitcoin, fee := true }

/-- Neither company has a license or an exemption yet. -/
def unlicensedCo : Business := {}

def lanternBalance : Balance :=
  { totalAssets := 250_000_000_00, tangibleNetWorth := 7_000_000_00,
    texasDailyLiability := 3_000_000_00 }

def lanternPortfolio : Portfolio :=
  { cash := 10_000_000_00, securityPosted := 500_000_00, texasDailyLiability := 3_000_000_00,
    stablecoinHeld := 3_000_000_00, owedInThatStablecoin := 2_000_000_00,
    other := 50_000_000_00 }

def lantern : DigitalAssetServiceProviders.Platform :=
  { tradesForCustomers := true, holdsCustomerAssets := true, texasCustomers := 2_000,
    customerFunds := 40_000_000_00, applyingForLicense := true }

def lanternLicensed : DigitalAssetServiceProviders.Platform :=
  { lantern with moneyTransmissionLicense := true, applyingForLicense := false }

def cedar : DigitalAssetServiceProviders.Platform :=
  { tradesForCustomers := true, holdsCustomerAssets := true, texasCustomers := 10_000,
    customerFunds := 80_000_000_00 }

def lanternCustody : DigitalAssetServiceProviders.Custody :=
  { ownFundsMixedIn := 500_000_00 }

#rules unlicensedCo lanternDeposit lanternBalance lanternPortfolio committed
#rules lanternLicensed lanternCustody committed

#claim "Lantern needs a money transmission license" :
  MoneyServices.needsTransmissionLicenseOn committed unlicensedCo lanternDeposit = some true ∧
  MoneyServices.needsTransmissionLicenseOn committed unlicensedCo lanternStablecoin = some true

#claim "Trading crypto for dollars is not currency exchange" :
  MoneyServices.needsExchangeLicenseOn committed unlicensedCo lanternDeposit = some false

#claim "Cedar needs no money services license" :
  MoneyServices.needsTransmissionLicenseOn committed unlicensedCo cedarDeposit = some false ∧
  MoneyServices.needsExchangeLicenseOn committed unlicensedCo cedarDeposit = some false

#claim "Licensed, Lantern is under chapter 160" :
  DigitalAssetServiceProviders.appliesOn committed lanternLicensed = some true

#claim "Cedar is a digital asset service provider but chapter 160 does not reach it" :
  DigitalAssetServiceProviders.isProvider cedar = true ∧
  DigitalAssetServiceProviders.appliesOn committed cedar = some false

#claim "Lantern applying for the license files the chapter 160 report" :
  DigitalAssetServiceProviders.applicantMustReport lantern = true

#claim "Lantern's least net worth is $6 million, and it has it" :
  MoneyServices.minNetWorth lanternBalance = 6_000_000_00 ∧
  MoneyServices.netWorthMet lanternBalance = true

#claim "Lantern's bond is $500,000" :
  MoneyServices.transmissionBond lanternBalance = 500_000_00

#claim "Permissible investments of $12 million cover the obligations; the bitcoin does not count" :
  MoneyServices.countable lanternPortfolio = 12_000_000_00 ∧
  MoneyServices.investmentsSufficeOn committed lanternPortfolio 12_000_000_00 = some true

#claim "Lantern's own bitcoin in customer wallets breaks the commingling ban" :
  DigitalAssetServiceProviders.violations lanternLicensed lanternCustody = ["160.004(a)(1)"]

#claim "Running Lantern knowingly without a license is a third degree felony" :
  MoneyServices.unlicensedOffenseOn committed unlicensedCo { lanternDeposit with knowing := true }
    = some (some .third)

/-- The same deposit of a stablecoin whose reserve falls short. -/
def shortLantern : Dealing :=
  { receives := some MoneyServices.underReserved, holdsForCustomer := true, fee := true }

#claim "Under the words, holding an under-reserved stablecoin alone is not transmission" :
  MoneyServices.needsTransmissionLicenseOn committed unlicensedCo shortLantern = some false

#claim "Under the Department's reading it is" :
  MoneyServices.needsTransmissionLicenseOn committed unlicensedCo shortLantern
    MoneyServices.isMoneyAsDepartment = some true

end Cases.InventedCryptoExchanges
