import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-ford-v-state/case.md`, formalized. -/

namespace Cases.FordVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2008 1 1
#date "the offense was committed (year not in the opinion; before the 2010 court of appeals opinion)" committed
/-- The arson conviction, the prior used under § 12.42. The earlier
failure-to-register conviction is used only under Code of Criminal Procedure
art. 62.102(c), which this block does not model, so it is left out here. -/
def arson : Prior := { kind := .other }

/-- Failure to comply with sex-offender registration, a third-degree felony
"under the facts of this case" (art. 62.102(b)). -/
def ford : Facts := { grade := .third, priors := [arson] }

#rules ford

#claim "CCA: art. 62.102(c) raises only the punishment; the offense stays third degree, so § 12.42(b) does not apply" :
  (versionOn committed).map (Dated.bIn · committed ford) = some false

#claim "CCA: the first-degree range under § 12.42(b) was not authorized on these facts" :
  punishmentOn committed ford ≠ some (.forGrade .first)

#rejected "Court of appeals (reversed): punished in the first-degree range under § 12.42(b)" :
  punishmentOn committed ford = some (.forGrade .first)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2007 (version v2007)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2007

end Cases.FordVState
