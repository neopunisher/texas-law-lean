import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1994-thomason-v-state/case.md`, formalized. -/

namespace Cases.ThomasonVState

-- January–October 1990; the earliest day is used.
#date "the offense was committed (9 Jan. – 22 Oct. 1990; the first day)" (date 1990 1 9)
def committed : Day := date 1990 1 9

/-- Theft of United States currency "of the value of at least Twenty Thousand
dollars" (a single theft, not aggregated under § 31.09); the least value
alleged is used. -/
def theft : Theft.Facts := { value := 20_000_00 }

#rules theft committed

#claim "Theft of property over $20,000, § 31.03(e)(5)(B), punished under § 12.33: a second-degree felony (dated rule)" :
  Theft.gradeOn committed theft = some .second

#claim "The same under today's text (undated rule)" :
  Theft.grade theft = .second

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "No modelled version of § 31.03(e)–(f-2) reaches 9 January 1990 (the earliest is from 1 September 2011)" :
  Theft.versionOn committed = none

end Cases.ThomasonVState
