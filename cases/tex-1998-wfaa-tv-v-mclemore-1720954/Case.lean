import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1998-wfaa-tv-v-mclemore-1720954/case.md`, formalized. -/

namespace Cases.C1720954

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1994 6 1
def signed : Day := date 1996 6 1

#date "the trial court denied WFAA's motion (placeholder day)" (date 1996 6 1)

def mediaDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .summaryJudgment, movant := .media,
    grounds := { mediaFreeSpeech := true }, outcome := .denied }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [6] }

#rules (mediaDenied signed)
#rules (review signed)

#claim "The media defendant's denied motion was appealable under (a)(6)" :
  subdivisions (mediaDenied signed) = [6]

#claim "§ 22.225(d) allowed the petition for review" :
  d_petitionAllowed (review signed) = true

#claim "The court of appeals' judgment was not final" :
  finalInCourtOfAppeals (review signed) = false

end Cases.C1720954
