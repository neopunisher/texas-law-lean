import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! (Written when `Day` began in 2000; it now reaches any year. The 400-year shift below is still exact, since the Gregorian calendar repeats every 400 years.)
 The facts of `cases/texcrimapp-2005-ex-parte-smith/case.md`, formalized.

`Day` and `day` count from 1 January 2000 and cannot express earlier days, so
every day below is shifted forward by exactly 400 years (`day 2398 6 1` is
1 June 1998). The Gregorian calendar repeats every 400 years, so every
difference between two days, which is all arts. 12.04–12.05 use, is exact. -/

namespace Cases.ExParteSmith

-- 1 June 1998 cannot be written as a `Day` (it would read as 1 January 2000);
-- the earliest expressible day is used, so every amendment since is listed.
#date "the offense was committed (1 June 1998)" (date 1998 6 1)

/-- Misdemeanor assault (bodily injury), Penal Code § 22.01. -/
def offense : CR.CriminalLimitations.Facts :=
  { kind := .assault, grade := .classA }

/-- Offense 1 June 1998; aggravated-assault indictment for the same conduct
pending 30 July 1998 to 21 March 2002; information presented at the January
Term 2003 (last day of January used). -/
def dates : CR.CriminalLimitations.Dates :=
  { committed := date 2398 6 1,
    pendingDays := day 2402 3 21 - day 2398 7 30,
    presented := date 2403 1 31 }

#rules offense dates (CR.CriminalLimitations.periodOf offense)

#claim "Misdemeanor: two years from commission (art. 12.02)" :
  CR.CriminalLimitations.periodOf offense = .fromCommission 2

#claim "Not barred: 'this is not a case in which the statute of limitations actually had run'" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf offense) dates = true

end Cases.ExParteSmith
