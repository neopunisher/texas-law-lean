import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-davis/case.md`, formalized. -/

namespace Cases.ExParteDavis

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2011 9 1
#date "the offenses were committed (not in the opinion; plea 7 May 2012; the relief granted rests on the 2011 text)" committed
/-- 2000 possession of 4 to 200 grams, a second-degree felony. Days assumed. -/
def possession : Prior := { kind := .other, offenseDay := old 1999 6 1, daysToFinal := 365 }
/-- 2004 tampering with a governmental record, a state jail felony whose
punishment was raised to the third-degree range by two prior state jail felonies
under former § 12.42(a)(1). The Court treats it as a "state jail felony
punishable under Section 12.35(a)", unusable under § 12.42(d). Days assumed. -/
def tampering : Prior := { kind := .stateJail, offenseDay := old 2003 6 1, daysToFinal := 365 }

/-- Evading arrest with a vehicle (§ 38.04(b)(2)(A)) and unlawful possession of
a firearm by a felon (§ 46.04(e)): each third degree. -/
def davis : Facts := { grade := .third, priors := [possession, tampering] }

#rules davis

#claim "Court (relief granted): habitual-offender range under § 12.42(d) was improper" :
  punishmentOn committed davis ≠ some (.lifeOrTerm 25)

#rejected "Trial court and the dissent: habitual range, 25 to 99 years or life" :
  punishmentOn committed davis = some (.lifeOrTerm 25)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2011 (version v2011)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2011

end Cases.ExParteDavis
