import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2023-ercot-v-panda-9409296/case.md`, formalized. -/

namespace Cases.C9409296

def cpsSigned : Day := date 2021 4 1
def pandaSigned : Day := date 2017 12 1

/-- CPS v. ERCOT: ERCOT's plea (PUC exclusive jurisdiction, immunity) denied. -/
def cps : Order :=
  { signed := cpsSigned, actionFiled := date 2021 3 1, motion := .pleaToJurisdiction,
    movant := .ercot, grounds := { governmentalImmunity := true, agencyFirst := true },
    outcome := .denied }

/-- Panda v. ERCOT: the same, in the other suit. -/
def panda : Order :=
  { cps with signed := pandaSigned, actionFiled := date 2016 3 1 }

#date "the order denying ERCOT's plea in the Panda suit was signed" (date 2017 12 1)

#rules cps

#claim "Panda: the denial of ERCOT's plea is appealable under (a)(8)" :
  subdivisions { panda with signed := pandaSigned } = [8]

#rejected "Dallas Court of Appeals (2018): ERCOT is no governmental unit, so no interlocutory appeal lies" :
  appealableByRight { panda with signed := pandaSigned } = false

#date "the order denying ERCOT's plea in the CPS suit was signed" (date 2021 4 1)

#claim "CPS: the denial of ERCOT's plea is appealable under (a)(8)" :
  subdivisions { cps with signed := cpsSigned } = [8]

end Cases.C9409296
