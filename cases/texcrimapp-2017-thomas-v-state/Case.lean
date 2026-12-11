import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2017-thomas-v-state/case.md`, formalized. -/

namespace Cases.ThomasVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2011 9 1
#date "the offense was committed (not in the opinion; between the 2011 enactment of § 12.425 and the 2015 theft-value amendments)" committed
/-- Third-degree felony escape. -/
def escape : Prior := { kind := .other }
/-- State-jail felony burglary of a building whose punishment was raised to the
third-degree range by two prior state-jail felonies (§ 12.425(a)). It remains a
"state jail felony punishable under Section 12.35(a)": not one of the kinds
`PriorKind.other` lists (first to third degree, § 12.35(c), out-of-code). The
court of appeals so held for § 12.425 and the CCA (fn. 2) for § 12.42(d). -/
def sjBurglary : Prior := { kind := .stateJail }

/-- State-jail felony theft ($1,500 to $20,000, former § 31.03(e)(4)(A)), the
offense pleaded to. -/
def theft : Facts := { grade := .stateJail, priors := [escape, sjBurglary] }

/-- Engaging in organized criminal activity, the offense charged: third degree. -/
def eoca : Facts := { grade := .third, priors := [escape, sjBurglary] }

#rules theft
#rules eoca

#claim "Court of appeals (unchallenged in the CCA): the theft could not be enhanced; state-jail range" :
  punishmentOn committed theft = some (.forGrade .stateJail)

#rejected "Trial court (illegal sentence): theft punished as a second-degree felony" :
  punishmentOn committed theft = some (.forGrade .second)

#claim "CCA fn. 2: § 12.42(d) habitual range not available for the organized-crime charge" :
  punishmentOn committed eoca ≠ some (.lifeOrTerm 25)

#rejected "The parties' mistaken belief: organized-crime charge punishable 25 to 99 years or life" :
  punishmentOn committed eoca = some (.lifeOrTerm 25)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2011 (version v2011)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2011

end Cases.ThomasVState
