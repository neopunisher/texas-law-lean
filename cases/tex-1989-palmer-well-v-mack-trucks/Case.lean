import TxLaw.Cases.Harness
import TxLaw.Rules.GV.JuryServiceQualificationsAndPay
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1989-palmer-well-v-mack-trucks/case.md`, formalized. -/

namespace Cases.PalmerWellVMackTrucks

#date "the trial (date not given; before July 1989)" (date 1988 1 1)

/-- The trial county is not named; its population affects nothing here. -/
def venue : GV.JuryServiceQualificationsAndPay.Venue := { population := 100_000 }

/-- Juror Ira Anderson: under a pending felony indictment (conceded). His age
is not given; any adult age gives the same result. Every other qualification
takes the block's default (qualified). -/
def anderson : GV.JuryServiceQualificationsAndPay.Person :=
  { age := 30, underAccusation := true }

#rules venue anderson

#claim "Anderson, under a pending felony indictment, was disqualified to serve (§ 62.102)" :
  GV.JuryServiceQualificationsAndPay.qualified venue anderson = false

#claim "His status under Chapter 62 was disqualified" :
  GV.JuryServiceQualificationsAndPay.status venue anderson = .disqualified

end Cases.PalmerWellVMackTrucks
