import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texapp-2017-pavon-v-state-4390791/case.md`. -/

namespace Cases.C4390791

#date "the offense was committed (not stated)" (date 2015 1 1)
def committed : Day := date 2015 1 1

/-- Contact of the actor's sexual organ with an 11-year-old's anus, no penetration shown. -/
def pavon : Facts := { victimAge := 11, victimAnusContact := true, monthsActorOlder := 240 }

#rules pavon committed

#claim "Contact without penetration is aggravated sexual assault of a child, first degree" :
  grade22021On committed pavon = some .first

end Cases.C4390791
