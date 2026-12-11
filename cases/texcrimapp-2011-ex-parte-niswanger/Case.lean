import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-ex-parte-niswanger/case.md`, formalized. -/

namespace Cases.ExParteNiswanger

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, many before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2008 8 29
#date "the offense was committed (per the police report)" committed
/-- Priors, footnote 5: credit card abuse and two forgeries (convicted August 1987),
then forgeries convicted July 1989, October 1992, February 1993. Offense days are
not in the opinion; the 1989 forgery is taken as committed after the August 1987
convictions became final (the court: "some of which were sequential"). -/
def p1987 : Prior := { kind := .other, offenseDay := old 1987 1 1, daysToFinal := old 1987 8 31 - old 1987 1 1 }
def p1989 : Prior := { kind := .other, offenseDay := old 1988 6 1, daysToFinal := old 1989 7 31 - old 1988 6 1 }
def p1992 : Prior := { kind := .other, offenseDay := old 1992 1 1, daysToFinal := old 1992 10 31 - old 1992 1 1 }
def p1993 : Prior := { kind := .other, offenseDay := old 1992 6 1, daysToFinal := old 1993 2 28 - old 1992 6 1 }

/-- Impersonating a public servant, § 37.11(a)(1): a felony of the third degree. -/
def trial : Facts := { grade := .third, priors := [p1987, p1989, p1992, p1993] }

#rules trial

#claim "On conviction he would be punished by 25 years to life under § 12.42(d)" :
  punishmentOn committed trial = some (.lifeOrTerm 25)

#claim "The minimum sentence on conviction would be 25 years" :
  floorOn committed trial = some (.years 25)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2007 (version v2007)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2007

end Cases.ExParteNiswanger
