import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-prudholm-v-state/case.md`, formalized. -/

namespace Cases.PrudholmVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

#date "the offense was committed (not in the opinion; before the 2008 court of appeals opinion)" (date 2006 1 1)

/-- The 1996 California conviction for felony sexual battery (Cal. Penal Code
§ 243.4(a)): a felony from outside the code (§ 12.41(1)). -/
def calSexualBattery : Prior := { kind := .other, offenseDay := old 1996 1 1 }

/-- Sexual assault of a child, § 22.011(a)(2): second degree, listed in
§ 12.42(c)(2)(A). The CCA held the California offense not "substantially
similar" to any offense listed in (c)(2)(B), so `c2B` is false. -/
def prudholm : Facts :=
  { grade := .second, c2A := true, c2B := false, priors := [calSexualBattery] }

#rules prudholm

#claim "CCA: the mandatory life sentence of § 12.42(c)(2) does not apply" :
  punishment prudholm ≠ .life

#rejected "Trial court (reversed): automatic life under § 12.42(c)(2)" :
  punishment prudholm = .life

end Cases.PrudholmVState
