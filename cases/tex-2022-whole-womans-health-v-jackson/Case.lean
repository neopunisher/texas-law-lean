import TxLaw.Cases.Harness
import TxLaw.Rules.HS.Abortion
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.Abortion

/-! The facts of `cases/tex-2022-whole-womans-health-v-jackson/case.md`, formalized. -/

namespace Cases.Tex2022WholeWomansHealthVJackson

#date "the certified question was answered" (date 2022 3 11)
def asked : Day := date 2022 3 11

/-- The conduct the question supposes: a physician performs an abortion after a
fetal heartbeat was detected, with no belief in a medical emergency. -/
def abortion : Act := { byLicensedPhysician := true }
def heartbeat : Heartbeat := {}
def none_found : Judgments := []
def manner : Manner := {}

#rules abortion asked heartbeat none_found manner

#claim "The supposed abortion violates subchapter H, so there is something to enforce" :
  violatesSubchapterHOn asked abortion heartbeat none_found manner = true

#claim "No state agency named in the question may discipline a licensee for violating the Act" :
  ([Actor.attorneyGeneral, .medicalBoard, .nursingBoard, .pharmacyBoard, .healthAndHumanServices].all
    fun who => barredBy207On asked who .licenceDiscipline .subchapterH) = true

#claim "A private person may bring the section 171.208 action" :
  mayBringSuitOn asked .privatePerson = true ∧ barredBy207On asked .privatePerson .civilAction .subchapterH = false

#claim "State officials cannot bring that action" :
  mayBringSuitOn asked .medicalBoard = false ∧ mayBringSuitOn asked .attorneyGeneral = false

#claim "The savings clause leaves enforcement of other abortion laws, including by discipline" :
  barredBy207On asked .medicalBoard .licenceDiscipline .otherAbortionLaw = false

#claim "No homicide or assault prosecution in response to a violation of the Act" :
  barredBy207On asked .prosecutor .homicideOrAssaultCharge .subchapterH = true

end Cases.Tex2022WholeWomansHealthVJackson
