import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2015-donaldson-v-state/case.md`, formalized. -/

namespace Cases.DonaldsonVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2010 1 1
#date "the offenses were committed (not in the opinion; cause numbers F10-, so by 2010)" committed
/-- 1992 Texas credit-card abuse: committed December 1991, convicted July 1992;
then a third-degree felony, so `other`. The only prior the trial court found true. -/
def creditCard : Prior :=
  { kind := .other, offenseDay := old 1991 12 1, daysToFinal := old 1992 7 1 - old 1991 12 1 }

/-- 1990 federal mail fraud: sentenced 8 November 1990 to boot camp and
supervised release, revoked 24 January 1992. The offense day is not in the
opinion (1 January 1990 assumed). Under Texas law, the court says, it was not
final until the revocation, so `daysToFinal` runs to 24 January 1992. -/
def mailFraud : Prior :=
  { kind := .other, offenseDay := old 1990 1 1, daysToFinal := old 1992 1 24 - old 1990 1 1 }

/-- The two state-jail felonies (false statement to obtain property or credit,
tampering with a governmental record), with the one prior found true. -/
def asFound : Facts := { grade := .stateJail, priors := [creditCard] }

/-- The same, with both alleged priors and Texas finality. -/
def asAlleged : Facts := { grade := .stateJail, priors := [mailFraud, creditCard] }

#rules asFound
#rules asAlleged

#claim "CCA: with one prior found true, the punishment range is that of a state jail felony" :
  punishmentOn committed asFound = some (.forGrade .stateJail)

#rejected "Court of appeals (reversed): 10-year sentences, on an implied second finding (second-degree range)" :
  punishmentOn committed asFound = some (.forGrade .second)

#claim "CCA: under Texas law the mail-fraud conviction was not final before the credit-card abuse, so no § 12.425(b) sequence" :
  punishmentOn committed asAlleged = some (.forGrade .stateJail)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2007 (version v2007)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2007

end Cases.DonaldsonVState
