import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! (Written when `Day` began in 2000; it now reaches any year. The 400-year shift below is still exact, since the Gregorian calendar repeats every 400 years.)
 The facts of `cases/texcrimapp-2004-hernandez-v-state/case.md`, formalized.

Every day is shifted forward by 400 years (`day 2397 7 19` is 19 July 1997):
`Day` cannot express days before 2000, and the Gregorian calendar repeats every
400 years, so differences between days are exact. -/

namespace Cases.HernandezVState

#date "the offense was committed (19 July 1997)" (date 1997 7 19)

/-- Possession with intent to deliver 4–200 g of methamphetamine,
Health & Safety Code § 481.112(d): a felony not named in art. 12.01(1)–(10). -/
def offense : CR.CriminalLimitations.Facts :=
  { kind := .other, grade := .first }

/-- Arrest 19 July 1997; first indictment (amphetamine) 24 July 1997, still
pending when the second (methamphetamine) was presented on 27 September 2000. -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 2397 7 19,
    pendingDays := day 2400 9 27 - day 2397 7 24,
    presented := date 2400 9 27 }

/-- The court of appeals' view: the first indictment, for a different statutory
offense, does not toll. -/
def datesNoTolling : CR.CriminalLimitations.Dates :=
  { committed := date 2397 7 19, presented := date 2400 9 27 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Three-year felony limitation (art. 12.01, other felonies)" :
  CR.CriminalLimitations.subdivision offense = .s11

#claim "The first indictment tolled limitations; the second indictment was timely" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

#rejected "Court of appeals (reversed): the second indictment was barred by the three-year statute" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = false

#claim "Without any tolling, the second indictment would be late" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) datesNoTolling = false

end Cases.HernandezVState
