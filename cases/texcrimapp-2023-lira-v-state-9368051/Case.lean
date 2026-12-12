import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2023-lira-v-state-9368051/case.md`, formalized. -/

namespace Cases.C9368051

#date "the pleas were taken by videoconference (stand-in)" (date 2020 8 1)
def pleaded : Day := date 2020 8 1

/-- Felony plea by Zoom over objection; art. 27.19 not satisfied. -/
def waiver : Waiver :=
  { charge := .felony, pleadingGuilty := true, inPerson := false, inOpenCourt := false,
    under2719 := false }

/-- He objected in writing to appearing by videoconference. -/
def appeal : WaiverAppeal := { waiver := waiver, objectedToAbsence := true }

#rules waiver pleaded

#claim "The jury waiver did not meet art. 1.13(a)" : validWaiver waiver pleaded = false

#claim "The trial court had no authority to proceed without a jury" :
  mayTryWithoutJury waiver pleaded = false

#claim "The pleas are voidable: affirmed, despite the State's harmless-error argument" :
  waiverReversed appeal pleaded (date 2023 1 11) = true

end Cases.C9368051
