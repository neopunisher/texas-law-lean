import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-state-v-west/case.md`, formalized. -/

namespace Cases.StateVWest

#date "the offense (count 3) was committed" (date 2015 6 5)

/-- Obtaining or attempting to possess a Schedule II drug (oxycodone) by
fraud, Health & Safety Code § 481.129(a)(5)(A), (d)(1): a felony not named in
art. 12.01(1)–(10). -/
def offense : CR.CriminalLimitations.Facts :=
  { kind := .other, grade := .second }

/-- Count 3, committed 5 June 2015; third indictment presented 26 June 2018.
Art. 12.05(b) as written: every pending indictment counts. The Tramadol
indictment was pending 13 September 2016 to 13 June 2018, the first Oxycodone
indictment 5 to 21 June 2018; together, 13 September 2016 to 21 June 2018. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 2015 6 5,
    pendingDays := day 2018 6 21 - day 2016 9 13,
    presented := date 2018 6 26 }

/-- The court's reading (Hernandez): the Tramadol indictment does not toll.
At most the first Oxycodone indictment (5–21 June 2018) does. -/
def datesCourt : CR.CriminalLimitations.Dates :=
  { committed := date 2015 6 5,
    pendingDays := day 2018 6 21 - day 2018 6 5,
    presented := date 2018 6 26 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Three-year limitation (art. 12.01, other felonies)" :
  CR.CriminalLimitations.subdivision offense = .s11

#claim "Not tolled by the Tramadol indictment: the third indictment is barred (motion to quash rightly granted)" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

#claim "Barred, on the pendency the court allows" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) datesCourt = false

#rejected "Court of appeals (reversed): tolled by the first indictment, so timely" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

end Cases.StateVWest
