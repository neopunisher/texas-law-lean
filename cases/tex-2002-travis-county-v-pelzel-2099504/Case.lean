import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2002-travis-county-v-pelzel-2099504/case.md`, formalized. -/

namespace Cases.C2099504

def signed : Day := date 1999 6 1
def filed : Day := date 1998 6 1

#date "the trial court signed the order appealed" (date 1999 6 1)

def plea : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction, movant := .county,
    grounds := { governmentalImmunity := true }, outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions plea, dissent := true }

/-- Local Government Code § 89.004(a), a presentment requirement. -/
def presentment : Waiver := { saysWaived := false, readableWithImmunityKept := true }

#rules plea
#rules review
#rules presentment

#claim "The county's denied plea was appealable under § 51.014(a)(8)" :
  subdivisions { plea with signed := signed } = [8]

#claim "The disagreement below gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

#rejected "Court of appeals: § 89.004 waives the county's immunity" :
  waivesImmunity presentment = true

end Cases.C2099504
