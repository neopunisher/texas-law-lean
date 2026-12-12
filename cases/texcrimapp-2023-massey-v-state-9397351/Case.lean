import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! Massey v. State (Tex. Crim. App. April 26, 2023). See case.md. -/

namespace Cases.C9397351

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the evidence was obtained" (date 2020 2 16)
def obtained : Day := date 2020 2 16

/-- The methamphetamine found on the ground. It was reached through a pat-down
without reasonable suspicion (the trial court's finding); appellant then pulled
away and grabbed the officer's arm, and moved off (resisting search and evading
detention); the officer acted from a concern for his safety, not as a pretext. -/
def meth : Evidence :=
  { act := .personSearch, warrant := none, consent := false,
    incidentToLawfulArrest := false, sawOrSmelledContraband := false, plainView := false,
    interveningEvent := true, flagrantMisconduct := false }

/-- The same without the new offenses: what the new offenses decide. -/
def noNewOffense : Evidence := { meth with interveningEvent := false }

#rules meth obtained
#rules noNewOffense obtained

#claim "The new offense attenuates the taint: the methamphetamine is not suppressed" :
  excludedOn obtained meth = false

#claim "The pat-down itself was a violation (the finding the court worked from)" :
  violation meth = true

#claim "Without an intervening new offense the taint would not be broken" :
  excludedOn obtained noNewOffense = true

#rejected "Court of appeals: petty, predictable new offenses are no intervening circumstance, so the methamphetamine is suppressed" :
  excludedOn obtained meth = true

end Cases.C9397351
