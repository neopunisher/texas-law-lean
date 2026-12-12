import TxLaw.Cases.Harness
import TxLaw.CourtRules.Rule91a
import TxLaw.Precedent.TortiousInterference
import TxLaw.Precedent.IntrusionPrivacy
import TxLaw.Precedent.StandingAndMerits
import TxLaw.Rules.HS.PrivacyDisclosure
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-liberty-county-mutual/case.md`, formalized. -/

namespace Cases.Tex2026InReLibertyCountyMutual

open TxLaw.CourtRules
open TxLaw.Rules.HS

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-liberty-county-mutual", kind := .decision
    cite := "In re Liberty Cnty. Mut. Ins. Co., Nos. 25-0880, 25-0932 (Tex. Dec. 4, 2026)"
    supplies := "On a Rule 91a motion the court must consider and give effect to any undisputed instrument either party presents at the pleadings stage; these instruments and the medical-privacy statutes foreclosed the interference and privacy claims."
    source := "data/raw/scotx/2026-12-04/txt/250880_250932.txt"
    words := "the trial court must consider and give effect to the legal import of any undisputed instrument presented by either party at the pleadings stage."
    restsOn := ["TRCP-91a", "TRCP-59", "595_SW3d_651", "671_SW3d_653", "735_SW3d_719__10861437",
      "29_SW3d_74", "943_SW2d_426", "767_SW2d_686", "489_SW2d_858", "853_SW2d_512",
      "HS-181.001", "HS-181.154", "IN-602.001", "IN-602.053", "610_SW3d_763",
      "148_SW3d_124", "450_SW3d_524", "tex-2026-in-re-simon-property-group"]
    alsoRelies := ["MV Transp., Inc. v. GDS Transp., LLC, 740 S.W.3d 533 (Tex. 2026)",
      "Carden v. Minton, Bassett, Flores & Carsey, P.C., 740 S.W.3d 487 (Tex. 2026)",
      "Tex. Beef Cattle Co. v. Green, 921 S.W.2d 203 (Tex. 1996)",
      "Tex. R. Civ. P. 194.2"] }

#date "the complained-of communications with Fairfield (January 2023)" (date 2023 1 1)

/-! ### May the form be read? -/

/-- The "Consent for Treatment" form, with its assignment, release and direct
payment clauses, attached to Relators' answers. No one disputed, in the Court's
view, that the patient signed it or what it says; only what it does. -/
def consentForm : Rule91a.Exhibit :=
  { writtenInstrument := true, claimOrDefense := true, attachedAndReferred := true,
    attachedBy := .movant }

def motion : Rule91a.Motion := {}

#rules consentForm

#claim "The consent form attached to the answers may be considered and given effect" :
  Rule91a.givesLegalEffect consentForm = true
#rejected "Plaintiffs and the dissent: the form is excluded as evidence on a Rule 91a motion" :
  Rule91a.mayConsider consentForm = false

/-! ### Tortious interference -/

/-- What Relators did, given whether the form may be used: if it may, Fairfield
had the right to bill the auto insurer and take direct payment, and Liberty paid
the holder of that right as the patient had authorized. -/
def interference (formUsable : Bool) : TortiousInterference.Interference :=
  { obligorHadRight := formUsable, bonaFideOwnRight := formUsable }

/-- A claim whose other elements are taken as pleaded, so that only the legal
bar can sink it. -/
def pleaded (bar : Bool) : Rule91a.Claim := { elements := [.facts, .facts], barEstablished := bar }

def interferenceClaim : Rule91a.Claim :=
  pleaded (TortiousInterference.legalBar (interference (Rule91a.givesLegalEffect consentForm)))

#rules (interference (Rule91a.givesLegalEffect consentForm))

#claim "Tortious interference must be dismissed" :
  Rule91a.mustDismiss motion interferenceClaim = true
#claim "Even had Fairfield lacked the right, justification would defeat the claim" :
  TortiousInterference.liable
    { interference (Rule91a.givesLegalEffect consentForm) with obligorHadRight := false } = false

/-! ### Invasion of privacy -/

def fairfield : PrivacyDisclosure.Handler := { handlesPhi := true }
def liberty : PrivacyDisclosure.Handler := { handlesPhi := true, possessesPhi := true }
def claimTech : PrivacyDisclosure.Handler := { possessesPhi := true, agentOfCovered := true }

/-- Fairfield telling Liberty's claims administrator what is owed, to be paid.
The opinion does not say the exchange was electronic; it is taken to be, the
case in which § 181.154 could require an authorization. -/
def toClaimTech : PrivacyDisclosure.Disclosure :=
  { discloser := fairfield, recipient := claimTech, electronic := true, purpose := .payment }

/-- The same to Liberty itself, an insurer under Insurance Code § 602.001. -/
def toLiberty : PrivacyDisclosure.Disclosure :=
  { toClaimTech with recipient := liberty, recipientInsuranceEntity := true }

#rules toClaimTech

#claim "No separate authorization was needed to disclose to ClaimTECH for payment" :
  PrivacyDisclosure.authorizationRequired toClaimTech = false
#claim "Nor to Liberty" : PrivacyDisclosure.authorizationRequired toLiberty = false

/-- The intrusion alleged: no deception, nothing beyond billing information, no
other use. Left alone it is assumed offensive, so that only the statute and the
consent can shield it. -/
def intrusion (consented : Bool) : IntrusionPrivacy.Intrusion :=
  { permittedByStatute := !PrivacyDisclosure.authorizationRequired toClaimTech,
    consented := consented }

def privacyClaim : Rule91a.Claim :=
  pleaded (!IntrusionPrivacy.actionable (intrusion (Rule91a.givesLegalEffect consentForm)))

#rules (intrusion (Rule91a.givesLegalEffect consentForm))

#claim "Invasion of privacy must be dismissed" : Rule91a.mustDismiss motion privacyClaim = true
#claim "The statutory permission alone defeats it" :
  IntrusionPrivacy.actionable (intrusion false) = false
#claim "The patient's consent alone would too" :
  IntrusionPrivacy.actionable
    { intrusion (Rule91a.givesLegalEffect consentForm) with permittedByStatute := false } = false

/-! ### Standing -/

/-- The plaintiffs allege a smaller claim against the other driver and an
invasion of privacy; Relators say the assignment leaves them nothing to recover. -/
def standing : StandingAndMerits.Challenge :=
  { injuryIfClaimValid := true, presentToday := true, noRightToRecover := true }

#rules standing

#claim "Jurisdiction is secure" : StandingAndMerits.jurisdiction standing = true
#claim "The assignment argument goes to the merits" :
  StandingAndMerits.objectionGoesToMerits standing = true
#rejected "Relators: the assignment deprives the plaintiffs of constitutional standing" :
  StandingAndMerits.jurisdiction standing = false

/-! ### The writ -/

/-- The two claims the plaintiffs still pressed (five others were abandoned). -/
def claims : List Rule91a.Claim := [interferenceClaim, privacyClaim]

/-- That review now is worth its cost: the Court's judgment (the motions end the
whole case, and the theory is novel and clearly baseless). -/
def benefitsOutweigh : Bool := true

#claim "The motions dispose of the entire case" : Rule91a.disposesOfCase motion claims = true
#claim "Mandamus is conditionally granted" :
  Rule91a.mandamusIssues true (claims.any (Rule91a.mustDismiss motion)) benefitsOutweigh = true
#rejected "Trial court: neither claim had to be dismissed" :
  claims.all (fun c => !Rule91a.mustDismiss motion c) = true
#rejected "First Court of Appeals: no mandamus relief" :
  Rule91a.mandamusIssues true (claims.any (Rule91a.mustDismiss motion)) benefitsOutweigh = false

/-! ### What turns on the holding

On the dissent's reading of Rule 91a.6 the answer's exhibit drops out, and the
interference claim survives the motion. The privacy claim would still fall on
the Court's statutory ground, which the dissent also rejected. -/

example : Rule91a.mustDismiss motion (pleaded (TortiousInterference.legalBar
    (interference (Rule91a.mayConsiderPetitionOnly consentForm)))) = false := by decide

example : IntrusionPrivacy.actionable
    (intrusion (Rule91a.mayConsiderPetitionOnly consentForm)) = false := by decide

end Cases.Tex2026InReLibertyCountyMutual
