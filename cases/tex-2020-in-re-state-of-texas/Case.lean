import TxLaw.Cases.Harness
import TxLaw.Rules.EL.MailBallotEligibility
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.EL.MailBallotEligibility

/-! The questions of `cases/tex-2020-in-re-state-of-texas/case.md`, formalized.
The proceeding had no particular voter: each voter below is a described one. -/

namespace Cases.InReStateOfTexas

#date "the July 2020 primary runoff election" (date 2020 7 14)
def electionDay : Day := date 2020 7 14

def runoff : Election :=
  { day := electionDay, evStart := date 2020 6 30, evEnd := date 2020 7 10 }

/-- Under 65, at home, not in jail, with nothing but the voter's body to rely on. -/
def voter : Voter := { born := date 1985 1 1 }

/-- A healthy voter who has no immunity to COVID-19, with no finding that
voting in person would probably injure him. -/
def noImmunity : Health := { lacksImmunity := true }

/-- The same voter on the trial court's finding that voting in person while the
virus circulates "presents a likelihood of injuring" health. -/
def immunityOnly : Health := { lacksImmunity := true, probablyInjured := true }

/-- A voter who fears catching the disease, with a probable injury assumed, so
that only the lack of a bodily condition or sickness can keep him out. -/
def afraid : Health := { fearsInfection := true, probablyInjured := true }

/-- A voter with a bodily ailment (for example heart disease) who, for that
reason and the virus, would probably be injured by voting in person. -/
def atRisk : Health := { lacksImmunity := true, bodilyAilment := true, probablyInjured := true }

#rules runoff (withHealth immunityOnly voter)
#rules runoff (withHealth atRisk voter)

#claim "Supreme Court: lack of immunity alone is no disability, even where injury is found likely" :
  eligibleOn electionDay runoff (withHealth immunityOnly voter) = some false

#rejected "Trial court: any voter without established immunity meets the definition of disability" :
  eligibleOn electionDay runoff (withHealth immunityOnly voter) = some true

#claim "Boyd and Bland, JJ., concurring: on their reading of 'physical condition' that voter would have one; on the majority's he has none" :
  preventingConditionBroad immunityOnly = true ∧ preventingConditionOf immunityOnly = false

#claim "All opinions: without a likelihood of injury or of needing help, lack of immunity does not qualify" :
  preventingConditionBroad noImmunity = false ∧ preventingConditionOf noImmunity = false

#claim "Parties agreed, Court accepted: fear of the disease is not a physical condition" :
  eligibleOn electionDay runoff (withHealth afraid voter) = some false

#claim "Supreme Court: health history that is a physical condition, with a probability of injury, can qualify" :
  eligibleOn electionDay runoff (withHealth atRisk voter) = some true

#claim "Text, not a holding: in 2020 no statement had to be affirmed; since 1 September 2021 the same voter must" :
  eligibleOn electionDay runoff (withHealth atRisk voter) = some true ∧
    eligibleOn (date 2022 11 8) runoff (withHealth atRisk voter) = some false

/-! The report marks these claims stale (§ 84.007(e) was amended in 2021, which none
of them reads), and a stale claim cannot fail the check. So the results are also
guarded here: a block change that lost one would stop this file compiling. -/

#guard eligibleOn electionDay runoff (withHealth immunityOnly voter) = some false
#guard preventingConditionBroad immunityOnly = true
#guard preventingConditionBroad noImmunity = false
#guard eligibleOn electionDay runoff (withHealth afraid voter) = some false
#guard eligibleOn electionDay runoff (withHealth atRisk voter) = some true

end Cases.InReStateOfTexas
