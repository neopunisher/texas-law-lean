import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ProportionateResponsibility
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2834258

open TxLaw.Rules.CP.ProportionateResponsibility

#date "the death (the cause of action accrued)" (date 1999 11 15)

def city : Defendant := { pct := 25 }
def jcw : Defendant := { pct := 15 }

/-- Jury percentages: decedent 60, City 25, JCW 15. The damages figure is a
placeholder; the opinion states none. -/
def verdict : Case :=
  { damages := 1_000_000_00, claimant := 60, defendants := [city, jcw] }

#rules verdict jcw

#claim "The findings are a proper apportionment (no more than 100 percent)" :
  s003 verdict = true

#claim "Montez's 60 percent bars recovery" : s001 verdict = true

#claim "Judgment that the claimants take nothing" : s012 verdict = 0

#claim "JCW owes nothing" : exposure verdict jcw = 0

#rejected "REVERSED (court of appeals): the claimants recover on the warranty finding" :
  0 < s012 verdict

end Cases.C2834258
