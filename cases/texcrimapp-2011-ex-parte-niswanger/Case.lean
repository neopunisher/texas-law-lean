import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-ex-parte-niswanger/case.md`, formalized. -/

namespace Cases.ExParteNiswanger

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, many before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

#date "the offense was committed (per the police report)" (date 2008 8 29)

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
  punishment trial = .lifeOrTerm 25

#claim "The minimum sentence on conviction would be 25 years" :
  floor trial = .years 25

end Cases.ExParteNiswanger
