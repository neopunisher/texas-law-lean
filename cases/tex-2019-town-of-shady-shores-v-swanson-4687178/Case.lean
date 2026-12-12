import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of
`cases/tex-2019-town-of-shady-shores-v-swanson-4687178/case.md`, formalized. -/

namespace Cases.C4687178

#date "the trial court signed the orders denying summary judgment" (date 2015 10 21)

/-- The Town's motions for summary judgment asserted immunity from suit. -/
def denial : Order :=
  { signed := date 2015 10 21, actionFiled := date 2014 6 1, motion := .summaryJudgment,
    movant := .municipality, grounds := { governmentalImmunity := true }, outcome := .denied }

/-- The petition for review without the conflict. -/
def noConflict : Review :=
  { orderSigned := date 2015 10 21, actionFiled := date 2014 6 1, interlocutory := true,
    under51_014a := subdivisions denial }

/-- With it: this court of appeals held the Open Meetings Act waives immunity for
declaratory relief; *Carowest* (Austin 2017) held it does not. -/
def review : Review := { noConflict with conflict := some { inconsistent := true } }

#rules denial
#rules review

#claim "The Town properly appealed under § 51.014(a)(8), although from a summary-judgment denial" :
  subdivisions denial = [8]

#claim "Under former § 22.225 the judgment on an interlocutory appeal is generally final" :
  finalInCourtOfAppeals noConflict = true

#claim "Because of the conflict with Carowest, the Supreme Court has jurisdiction" :
  supremeCourtHasJurisdiction review = true

#rejected "Swanson: § 51.014(a)(8) does not reach a denial of summary judgment on the merits" :
  appealableByRight denial = false

end Cases.C4687178
