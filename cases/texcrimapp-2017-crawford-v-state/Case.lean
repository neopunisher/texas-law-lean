import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2017-crawford-v-state/case.md`, formalized. -/

namespace Cases.CrawfordVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2013 1 1
#date "the offense was committed (not in the opinion; indicted 2013)" committed
/-- Failure-to-comply convictions of 2007 and 2009, alleged and found true for
§ 12.42(d). Offense and finality days are not in the opinion; they are set so
that the 2009 offense follows the 2007 conviction's finality, as the jury found. -/
def ftr2007 : Prior := { kind := .other, offenseDay := old 2006 6 1, daysToFinal := 365 }
def ftr2009 : Prior := { kind := .other, offenseDay := old 2008 6 1, daysToFinal := 365 }

/-- Failure to comply with registration, art. 62.102(b)(2): third degree. The
art. 62.102(c) increase is not modelled. -/
def crawford : Facts := { grade := .third, priors := [ftr2007, ftr2009] }

#rules crawford

#claim "CCA: two prior registration felonies may habitualize under § 12.42(d): life or 25 to 99 years" :
  punishmentOn committed crawford = some (.lifeOrTerm 25)

#rejected "Appellant's contention (rejected): only the second-degree range, via art. 62.102(c)" :
  punishmentOn committed crawford = some (.forGrade .second)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2011 (version v2011)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2011

end Cases.CrawfordVState
