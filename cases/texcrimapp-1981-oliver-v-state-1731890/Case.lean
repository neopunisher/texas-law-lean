import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1981-oliver-v-state-1731890/case.md`, formalized. -/

namespace Cases.C1731890

def committed : Day := date 1975 9 27
#date "the two pistols were taken (27 September 1975)" committed

/-- The lower end of each owner's testimony on fair market value: $150 and $60. -/
def amounts : List Nat := [150_00, 60_00]

/-- One offense under § 31.09, one scheme: the amounts aggregated. -/
def scheme : Theft.Facts := { value := Theft.aggregate amounts }

def defoorPistol : Theft.Facts := { value := 150_00 }

#rules scheme

#claim "Aggregated, the value is $200 or more (§ 31.09)" :
  200_00 ≤ scheme.value

#claim "Without aggregation the larger theft alone is a misdemeanor" :
  (Theft.grade defoorPistol).isMisdemeanor = true

#claim "Affirmed: the two thefts together are a felony of the third degree" :
  Theft.grade scheme = .third

#claim "No modelled version of § 31.03(e) reaches 1975 (the earliest is from 1 September 2011)" :
  Theft.versionOn committed = none

/-- Punishment: two prior felony convictions, pleaded true. Their dates are not
in the opinion; the sequence is taken from the judgment under § 12.42(d). -/
def oliver : PE.RepeatFelonyOffenders.Facts :=
  { grade := .third,
    priors := [{ offenseDay := day 1965 1 1, daysToFinal := 365 },
               { offenseDay := day 1970 1 1, daysToFinal := 365 }] }

#rules oliver

#claim "Affirmed: punishment of life under § 12.42(d) on the two priors" :
  PE.RepeatFelonyOffenders.punishment oliver = .life

end Cases.C1731890
