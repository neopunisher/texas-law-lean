import TxLaw.Cases.Harness
import TxLaw.Rules.BC.DataBrokers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.DataBrokers

/-! The facts of `cases/invented-data-broker/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedDataBroker

#date "the company operates (invented)" (date 2026 3 1)

def company : Business :=
  { totalRevenue := 2_000_000_00, indirectDataRevenue := 800_000_00, individuals := 60_000 }

#rules company

#claim "Since S.B. 2121 the company is a covered data broker" :
  coveredOn (date 2026 3 1) company = some true

#claim "Under the 2023 words it was not: data was not its principal source of revenue" :
  coveredOn (date 2025 8 31) company = some false

#claim "30 days and one unpaid fee: at least $3,300" : minimumPenalty 30 1 = 3_300_00

#claim "The penalty stops at $10,000" : minimumPenalty 365 1 = 10_000_00

end Cases.InventedDataBroker
