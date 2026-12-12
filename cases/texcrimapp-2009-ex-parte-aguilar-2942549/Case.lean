import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! Ex parte Aguilar, Nos. AP-76,076 & AP-76,077 (Tex. Crim. App. 2009). See case.md. -/

namespace Cases.C2942549

open TxLaw.Rules.PE.RepeatFelonyOffenders

#date "the burglaries of vehicles were committed (1993 cause numbers)" (date 1993 6 1)

/-- The first alleged prior. Offense and finality days are placeholders that keep
what the opinion says: both alleged priors were committed before he was
convicted of either one. -/
def alleged1 : Prior :=
  { kind := .other, offenseDay := (date 1991 12 1).n,
    daysToFinal := (date 1992 6 1).n - (date 1991 12 1).n }

/-- The second alleged prior. -/
def alleged2 : Prior :=
  { kind := .other, offenseDay := (date 1991 12 10).n,
    daysToFinal := (date 1992 6 1).n - (date 1991 12 10).n }

/-- The only other prior: committed before the offenses of the alleged two, final
only after them (probation after boot camp revoked a month later). -/
def other : Prior :=
  { kind := .other, offenseDay := (date 1991 1 1).n,
    daysToFinal := (date 1992 1 13).n - (date 1991 1 1).n }

/-- One of the two burglaries of a vehicle (third degree), as alleged. -/
def aguilar : Facts := { grade := .third, priors := [alleged1, alleged2] }

#rules aguilar

#claim "The two alleged priors are not sequential under § 12.42(d)" :
  sequenced aguilar.priors = false

#claim "No other prior could have been substituted to make a sequence" :
  sequenced (other :: aguilar.priors) = false

#claim "So the third degree felony could be punished at most as a second degree felony" :
  punishment aguilar = .forGrade .second

#claim "65 years exceeds the second degree maximum" :
  maxConfinement .second = .years 20 ∧ noShorter (maxConfinement .second) (.years 65) = false

#rejected "Original judgments: habitual offender, 25 to 99 years or life" :
  punishment aguilar = .lifeOrTerm 25

end Cases.C2942549
