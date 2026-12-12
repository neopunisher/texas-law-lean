import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-foster-v-state-1623960/case.md`, formalized. -/

namespace Cases.C1623960

/-- The opinion gives no offense date; 1 January 1977 is assumed. -/
def committed : Day := date 1977 1 1
#date "the tires were taken (date assumed; not stated)" committed

/-- Theft of over $20 and under $200; $150 is used. Three prior theft
convictions alleged: two felony, one misdemeanor. -/
def tires : Theft.Facts := { value := 150_00, priorTheftConvictions := 3 }

#rules tires

/-- The two enhancement priors, burglary and possession of heroin. Their dates
are not stated; the sequence § 12.42(d) asks for is taken from the pleas of
true. -/
def foster : PE.RepeatFelonyOffenders.Facts :=
  { grade := .third,
    priors := [{ offenseDay := day 1965 1 1, daysToFinal := 365 },
               { offenseDay := day 1970 1 1, daysToFinal := 365 }] }

#rules foster

#claim "Theft of $20 to $200 with two or more prior theft convictions is properly charged as a felony" :
  (Theft.grade tires).isFelony = true

#claim "Held: the non-theft felonies may also enhance the theft under § 12.42(d)" :
  PE.RepeatFelonyOffenders.S42.d foster = true

#claim "Affirmed: punishment of life" :
  PE.RepeatFelonyOffenders.punishment foster = .life

end Cases.C1623960
