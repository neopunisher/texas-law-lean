import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2010-ex-parte-amador-2291805/case.md`, formalized. -/

namespace Cases.C2291805

#date "the act" (date 2006 9 22)

/-- Indecency with a child by exposure, § 21.11(a)(2)(A). -/
def indecency : Offense :=
  { mental := .knowing,
    elements := ["exposes anus or genitals", "intent to arouse or gratify",
      "another is present", "the one present is a child under 17", "not the actor's spouse"] }

/-- Indecent exposure, § 21.08. -/
def indecentExposure : Offense :=
  { mental := .reckless,
    elements := ["exposes anus or genitals", "intent to arouse or gratify",
      "another is present", "the one present will be offended or alarmed"] }

/-- Indecent exposure without the offended-or-alarmed element. -/
def withoutAlarm : Offense :=
  { indecentExposure with
    elements := ["exposes anus or genitals", "intent to arouse or gratify", "another is present"] }

#rules indecentExposure indecency

#disputed "Indecent exposure is a lesser-included offense of indecency with a child by exposure"
  "§ 21.08 requires a person 'who will be offended or alarmed'; § 21.11 requires no such fact, so art. 37.09(1) on the words does not include it" :
  lesserIncluded indecentExposure indecency = true

#claim "Apart from offense or alarm, indecent exposure is included" :
  lesserIncluded withoutAlarm indecency = true

end Cases.C2291805
