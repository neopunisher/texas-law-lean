import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1987-wicker-v-state-1655134/case.md`, formalized. -/

namespace Cases.C1655134

#date "the written statement was made" (date 1984 4 9)

/-- 8 April: the telephone call he placed, admitting the act. -/
def phoneCall : Statement :=
  { medium := .oral, listener := .policeAgent, prompt := .volunteered }

/-- 9 April: written in his own hand at Thatiah's office, no warnings. The
office is a DHR office, not a police station. -/
def written : Statement :=
  { medium := .written, listener := .policeAgent, prompt := .expressQuestion,
    custody := { probableCauseManifested := true },
    writing := { ownHandwriting := true, showsWarnings := false, showsWaiver := false },
    offenseSection := "22.011" }

/-- The court's assumption: the office is the equivalent of the station house. -/
def writtenAsStationHouse : Statement :=
  { written with custody := { probableCauseManifested := true, atPoliceStation := true } }

#rules phoneCall (date 1984 4 8)
#rules written (date 1984 4 9)

#claim "The telephone admission is admissible" :
  barsOn (date 1984 4 8) phoneCall = []

#claim "Written statement is not barred by Miranda or art. 38.22" :
  barsOn (date 1984 4 9) written = []

#claim "Even treating the office as a station house, neither Miranda nor art. 38.22 bars it" :
  barsOn (date 1984 4 9) writtenAsStationHouse = []

end Cases.C1655134
