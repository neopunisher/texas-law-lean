import TxLaw.Cases.Harness
import TxLaw.Rules.PE.MoneyLaundering
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.MoneyLaundering

/-! The facts of `cases/texcrimapp-2014-delay-v-state/case.md`, formalized. -/

namespace Cases.DeLayVState

#date "the $190,000 check to the national committee" (date 2002 9 13)
def committed : Day := date 2002 9 13

/-- The corporations' contributions to the Texas committee, not limited by the
contributor to administration. The Court of Criminal Appeals held it unproved
that anyone at the corporations actually realized they violated the Code. -/
def corporate : Contribution := { knewViolation := false }

/-- The two contributions expressly designated for administration (Philip Morris,
Lexmark). -/
def designated : Contribution := { designatedForAdministration := true }

/-- The committee's check for $190,000 of corporate money to the national
committee. `knewProceeds` is set to `true` here and below so that the claims
about the money do not pass merely because awareness is missing. -/
def toNationalCommittee : Transaction :=
  { source := some corporate, knewProceeds := true, value := 190_000_00 }

/-- The national committee's checks, from money given by individuals, to seven
Texas candidates. -/
def toCandidates : Transaction := { source := none, knewProceeds := true, value := 190_000_00 }

/-- The State's theory as the jury accepted it: tainted money, and the accused
aware of it. -/
def asTheJuryFound : Transaction :=
  { source := some { corporate with knewViolation := true }, knewProceeds := true,
    value := 190_000_00 }

#rules toNationalCommittee committed
#rules toCandidates committed

#claim "CCA: the transfer to the national committee did not involve proceeds of criminal activity, even assuming awareness" :
  gradeOn committed toNationalCommittee = none

#claim "CCA: the checks to the candidates did not involve the corporate money, so no laundering by them even assuming awareness" :
  gradeOn committed toCandidates = none

#claim "CCA: without awareness that the money was proceeds there is no offense, even if it was tainted" :
  gradeOn committed { asTheJuryFound with knewProceeds := false } = none

#claim "CCA: a felony under § 253.003(a) was not shown for the corporate contributions" :
  s253_003a corporate = false

#claim "CCA: a contribution designated for administration only (Philip Morris) was lawfully made" :
  s253_094a designated = false

#claim "As charged and found by the jury, $190,000 was then a first degree felony" :
  gradeOn committed asTheJuryFound = some .first

#claim "Conspiracy to commit it was then a second degree felony" :
  (gradeOn committed asTheJuryFound).map s15_02d = some .second

#rejected "Not accepted: recklessness, which would suffice under § 253.094 read alone, made the contributions felonious" :
  s253_003a { corporate with awareOfRisk := true } = true

#disputed "Footnote 1: in 2002 first degree laundering was of a value greater than $100,000"
  "the 1993 text of § 34.02(e) said '$100,000 or more', so exactly $100,000 was first degree" :
  s34_02e .v1993 100_000_00 = some .second

end Cases.DeLayVState
