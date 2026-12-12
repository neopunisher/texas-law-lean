import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2007-sfa-v-flynn-894881/case.md`, formalized. -/

namespace Cases.C894881

def signed : Day := date 2003 3 1
def filed : Day := date 2002 6 1

#date "the trial court signed the order appealed" (date 2003 3 1)

def plea : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .publicUniversity, grounds := { governmentalImmunity := true },
    outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions plea, conflict := some { wouldOverrule := true } }

#rules plea
#rules review

#claim "SFA's denied plea was appealable under § 51.014(a)(8)" :
  subdivisions { plea with signed := signed } = [8]

#claim "The former definition applies: inconsistency alone is not a conflict" :
  holdsDifferently { inconsistent := true } filed = false

#claim "Without a conflict the interlocutory appeal is final in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed, conflict := none } = true

#claim "The conflict with Pitonyak gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894881
