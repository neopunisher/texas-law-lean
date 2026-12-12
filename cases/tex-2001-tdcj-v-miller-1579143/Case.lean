import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2001-tdcj-v-miller-1579143/case.md`, formalized. -/

namespace Cases.C1579143

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1996 6 1
def signed : Day := date 1999 6 1

#date "the trial court denied the plea and the motion (placeholder day)" (date 1999 6 1)

def pleaDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .pleaToJurisdiction, movant := .stateOrAgency,
    grounds := { governmentalImmunity := true }, outcome := .denied }

def summaryJudgmentDenied (d : Day) : Order :=
  { pleaDenied d with motion := .summaryJudgment }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [8],
    conflict := some { wouldOverrule := true } }

#rules (pleaDenied signed)
#rules (review signed)

#claim "The denial of the plea was appealable under § 51.014(a)(8)" :
  subdivisions (pleaDenied signed) = [8]

#claim "Conflicts jurisdiction over the interlocutory appeal" :
  supremeCourtHasJurisdiction (review signed) = true

#disputed "The denial of the alternative summary judgment motion was not appealable"
  "The footnote goes by the motion's title; later decisions (Thomas v. Long, Graham) look to its substance" :
  appealableByRight (summaryJudgmentDenied signed) = false

end Cases.C1579143
