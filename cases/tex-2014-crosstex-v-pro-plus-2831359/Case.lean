import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
import TxLaw.Rules.CP.CertificateOfMerit
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2014-crosstex-v-pro-plus-2831359/case.md`, formalized. -/

namespace Cases.C2831359

open TxLaw.Rules.CP

#date "the suit was filed" (date 2010 4 14)
def filed : Day := date 2010 4 14
def signedOn : Day := date 2011 1 15

/-- The petition for review: interlocutory, with a dissent below. -/
def review : AppellateJurisdiction.Review :=
  { orderSigned := signedOn, actionFiled := filed, interlocutory := true, dissent := true,
    statuteConstruction := true }

/-- The certificate, had it been filed on the last day of the extension. -/
def filing : CertificateOfMerit.Filing :=
  { complaintFiled := filed, how := .afterward (date 2011 4 8),
    limitationsExpires := some (date 2010 11 15), allegedNoTime := false,
    extendedThrough := some (date 2011 4 8) }

/-- § 150.002(e) as a condition: statutory, mandatory, due with the complaint. -/
def certificate : AppellateJurisdiction.Requirement :=
  { inStatute := true, required := true, dueBeforeSuit := true }

#rules review
#rules filing
#rules certificate

#claim "The Supreme Court had jurisdiction because of the dissent" :
  AppellateJurisdiction.supremeCourtHasJurisdiction { review with orderSigned := signedOn } = true

#claim "The good-cause extension does not save a certificate filed outside the ten-day window" :
  CertificateOfMerit.timely { filing with complaintFiled := filed } = some false

#claim "The certificate of merit requirement is not jurisdictional" :
  AppellateJurisdiction.jurisdictional certificate false (date 2014 3 28) = false

end Cases.C2831359
