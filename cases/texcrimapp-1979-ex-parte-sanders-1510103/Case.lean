import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Sanders*, 588 S.W.2d 383 (Tex. Crim. App. 1979). Facts in `case.md`. -/

namespace Cases.C1510103

#date "the robbery trial at which the prior conviction was offered" (date 1968 12 9)

/-- What counsel did not do: object when the prior conviction was offered. -/
def omitted : CR.PleasAndWaivers.Right := .objectionToEvidence

#rules omitted

#claim "The failure to object to the prior conviction waived the complaint" :
  CR.PleasAndWaivers.lostBySilence omitted = true

end Cases.C1510103
