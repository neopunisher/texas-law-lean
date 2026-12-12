import TxLaw.Cases.Harness
import TxLaw.Precedent.StreamOfExport
import TxLaw.Precedent.InterestedWitnessAffidavit
import TxLaw.Rules.TX.FederalExemption
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent
open TxLaw.Rules.TX.FederalExemption TxLaw.Precedent.StreamOfExport

/-! San Patricio County Appraisal District v. Devon Gas Services, L.P. and v.
Gunvor USA LLC, Nos. 26-0153, 26-0157 (Tex. Dec. 4, 2026). The facts of
`case.md`, formalized. Volumes are barrels. -/

namespace Cases.Tex2026SanPatricio

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-san-patricio-cad-v-devon-gas", kind := .decision
    cite := "San Patricio Cnty. Appraisal Dist. v. Devon Gas Servs., L.P., Nos. 26-0153, 26-0157 (Tex. Dec. 4, 2026)"
    supplies := "Oil delivered to a common carrier, committed to foreign buyers before storage, held in tanks only to await ships and later exported is in the stream of export and exempt, despite a power to divert it and year-round presence."
    source := "data/raw/scotx/2026-12-04/txt/260153_260157.txt"
    words := "We hold that Devon and Gunvor established that the assessed volumes of oil had begun actual movement to precommitted foreign destinations and therefore were in the stream of export when the District assessed the disputed tax."
    restsOn := ["USConst-I-10-2", "329_US_69", "279_US_95", "910_SW2d_905", "528_SW3d_70",
      "289_SW2d_547", "949_SW2d_308", "TX-11.12", "TX-23.12"]
    alsoRelies := ["Michelin Tire Corp. v. Wages, 423 U.S. 276 (1976) (held not to govern goods in transit)",
      "United States v. Int'l Bus. Machs. Corp., 517 U.S. 843, 862 (1996)",
      "Marathon Ashland Petroleum L.L.C. v. Galveston Cent. Appraisal Dist., 236 S.W.3d 335 (Tex. App.—Houston [1st Dist.] 2007)",
      "Mich.-Wis. Pipe Line Co. v. Calvert, 347 U.S. 157 (1954)"] }

/-! ## Devon: taxed as of 1 January 2023 -/

#date "Devon's oil was appraised" (date 2023 1 1)

def devon : Goods :=
  { deliveredToCommonCarrier := true, ultimatelyExported := true, rightToDivert := true
    committedBeforeStop := true, committedBeforeEnteringPipeline := true
    committedVolume := 1_355_000, taxedVolume := 219_546
    stop := .awaitingTransport, constantPresence := true }

def devonAssessment : Assessment :=
  { exemptByFederalLaw := inStreamOfExport devon, taxYear := 2023 }

#rules devon

#claim "Devon's assessed oil is not taxable" : taxable devonAssessment = false

#rejected "District: the year-round presence makes the oil taxable inventory" :
  taxable devonAssessment = true

#claim "Devon's power to divert the oil changes nothing" :
  inStreamOfExport devon = inStreamOfExport { devon with rightToDivert := false }

#claim "The oil is exempt although it is not found to have crossed a state line" :
  devon.crossedStateLine = false ∧ taxable devonAssessment = false

/-! ## Gunvor: elected 1 September appraisal -/

#date "Gunvor's oil was appraised" (date 2022 9 1)

/-- Only "the vast majority" was sold abroad before it entered the pipelines. -/
def gunvor : Goods :=
  { deliveredToCommonCarrier := true, ultimatelyExported := true, rightToDivert := true
    committedBeforeStop := true, committedBeforeEnteringPipeline := false
    committedVolume := 1_180_000, taxedVolume := 428_576
    stop := .awaitingTransport, constantPresence := true }

def gunvorAssessment : Assessment :=
  { exemptByFederalLaw := inStreamOfExport gunvor, septemberElection := true, taxYear := 2023 }

#rules gunvor

#claim "Gunvor's appraisal date for tax year 2023 is 1 September 2022" :
  appraisalDate gunvorAssessment = date 2022 9 1

#claim "Gunvor's oil was precommitted although not all of it was sold abroad before the pipeline" :
  precommitted gunvor = true ∧ gunvor.committedBeforeEnteringPipeline = false

#claim "Gunvor's assessed oil is not taxable" : taxable gunvorAssessment = false

/-! ## The case distinguished: ETC Marketing's gas -/

/-- Surplus gas held with no destination until ETC chose to ship it. It was bound
for customers in other states, not abroad; *ETC* applied the in-transit analysis
by analogy. The volume is a placeholder. -/
def etcGas : Goods :=
  { deliveredToCommonCarrier := true, ultimatelyExported := false, rightToDivert := true
    committedBeforeStop := false, committedVolume := 0, taxedVolume := 1
    stop := .timingTheMarket }

#claim "A stop to time the market, with no committed destination, is not in transit" :
  continuityOfTransit etcGas = false ∧ precommitted etcGas = false

end Cases.Tex2026SanPatricio
