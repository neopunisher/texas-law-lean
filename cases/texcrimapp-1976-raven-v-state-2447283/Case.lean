import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.JuryChargeAndPunishment

/-! Raven v. State (Tex. Crim. App. 1976). See case.md. -/

namespace Cases.C2447283

#date "the offense was committed" (date 1974 2 6)

/-- The elements of § 43.02(a)(1), which § 43.01(2) makes the meaning of
"prostitution" in § 43.05. -/
def prostitution : List String :=
  ["offers or agrees to engage or engages in sexual conduct",
   "in return for a fee payable to the one engaging"]

/-- Engaging in prostitution, § 43.02(a)(1): knowingly. -/
def engaging : Offense := { mental := .knowing, elements := prostitution }

/-- Compelling prostitution as indicted, § 43.05(a)(2). -/
def compelling : Offense :=
  { mental := .knowing,
    elements := ["causes by any means", "a person younger than 17 years"] ++ prostitution }

#rules engaging compelling

#claim "Engaging in prostitution may be a lesser included offense of compelling prostitution" :
  lesserIncluded engaging compelling = true

end Cases.C2447283
