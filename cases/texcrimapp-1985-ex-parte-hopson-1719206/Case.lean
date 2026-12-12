import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1985-ex-parte-hopson-1719206/case.md`, formalized. -/

namespace Cases.C1719206

open PE.RepeatFelonyOffenders

#date "the escape" (date 1980 10 30)

/-- The one enhancement paragraph; its date is not given. -/
def prior : Prior := { kind := .other }

/-- Escape by a person convicted of a felony, third degree (§ 38.07(c)(1)). -/
def escapeThird : Facts := { grade := .third, priors := [prior] }

/-- Escape using a deadly weapon, second degree (§ 38.07(d)). -/
def escapeArmed : Facts := { grade := .second, deadlyWeapon := true, priors := [prior] }

/-- The longest term a punishment allows. -/
def longest : Punishment → Term
  | .forGrade g => maxConfinement g
  | _ => .life

#rules escapeThird
#rules escapeArmed

#claim "Third degree escape with one prior: punished as second degree (§ 12.42(a))" :
  punishment escapeThird = .forGrade .second

#claim "Escape with a deadly weapon and one prior: punished as first degree (§ 12.42(b))" :
  punishment escapeArmed = .forGrade .first

#claim "The most for an enhanced third degree felony is twenty years" :
  longest (punishment escapeThird) = .years 20

#rejected "Applicant: a plea to third degree escape, enhanced, in return for life" :
  longest (punishment escapeThird) = .life

end Cases.C1719206
