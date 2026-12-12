import TxLaw.Cases.Harness
import TxLaw.Rules.TN.MotorVehicleRecords
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.TN.MotorVehicleRecords

/-! The facts of `cases/invented-motor-vehicle-records/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedMotorVehicleRecords

#date "the sale (invented)" (date 2026 3 2)

def today : Day := date 2026 3 2
def insurerAgent : Requestor := { regulatedBusiness := true }
def marketer : Requestor := {}

#rules today marketer Use.marketing

#claim "The agency may give the marketer neither name nor address" :
  agencyMayNot today marketer .marketing .name = true ∧
  agencyMayNot today marketer .marketing .address = true

#claim "The first release, for insurance, was permitted" :
  mayDiscloseUnder007 today insurerAgent .insurance .address = true

#claim "The sale is unlawful" : unlawfulSale today true false = true

#claim "Passing it on for marketing is not a permitted redisclosure" :
  mayRedisclose today insurerAgent false .marketing = false

#claim "With no proven loss the owner recovers $2,500 and the $350 costs" :
  civilRecovery 0 350_00 = 2_850_00

#claim "A satisfied fraud-prevention requestor must be given the number" :
  mustDisclose {} .preventIdentityTheftOrFraud .ssn = true

end Cases.InventedMotorVehicleRecords
