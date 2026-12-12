import TxLaw.Cases.Harness
import TxLaw.Precedent.CertificateOfMerit
import TxLaw.Precedent.MootnessSettlement

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CertificateOfMerit
open TxLaw.Precedent.CertificateOfMerit
open TxLaw.Precedent.MootnessSettlement

/-! The facts of `cases/tex-2026-zody-v-aran-and-franklin/case.md`, formalized. -/

namespace Cases.Tex2026ZodyVAranAndFranklin

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-zody-v-aran-and-franklin", kind := .decision
    cite := "Zody v. Aran & Franklin Eng'g, Inc., No. 25-0374 (Tex. Dec. 4, 2026)"
    supplies := "A certificate-of-merit affiant needs the license that brings the defendant within Chapter 150 and must practise in that discipline, not hold the defendant's administrative designation; settling only the issues on appeal while the judgment bars the live claims does not moot the appeal."
    source := "data/raw/scotx/2026-12-04/txt/250374.txt"
    words := "The “same professional license or registration” in § 150.002(a)(2) requires the certificate-of-merit affiant to have the license or registration that brings the defendant within the statute’s protection."
    restsOn := ["CP-150.002", "CP-150.001", "OC-1001.003", "IN-2210.254", "520_SW3d_887",
      "513_SW3d_487", "741_SW3d_67", "717_SW3d_854", "601_SW3d_785", "315_US_257",
      "TRAP-56.2", "TRAP-56.3"]
    alsoRelies := ["28 Tex. Admin. Code § 5.4612", "Rattray v. City of Brownsville, 662 S.W.3d 860 (Tex. 2023)",
      "Megatel C90-2, Inc. v. Bank of Utah, 712 S.W.3d 625, 626 (Tex. 2025) (Sullivan, J., concurring)",
      "U.S. Bancorp Mortg. Co. v. Bonner Mall P'ship, 513 U.S. 18 (1994)"] }

/-! ## The certificate of merit -/

/-- The day the third-party claim was commenced is not in the opinion. The
Court applies the current words of (a)(3), so it is taken to be after June 10,
2019. -/
def commenced : Day := date 2020 1 2

#date "the third-party claim was commenced (assumed)" (date 2020 1 2)

/-- The claim against Aran & Franklin, a professional engineering firm that was
also the project's appointed qualified inspector. -/
def claim : Claim :=
  { commenced, defendant := .professionalEngineer,
    defendantDesignations := [.windstormQualifiedInspector] }

/-- Jason P. Haisler: licensed Texas professional engineer since 2008, windstorm
investigations with an emphasis on roofing; not an AQI. -/
def haisler : Affiant :=
  { license := .professionalEngineer, licensedInTexas := true, competent := true,
    activelyEngaged := [.engineering] }

/-- Attached to the second original third-party petition. Its contents on each
theory were not challenged. -/
def haislerAffidavit : Affidavit × Filing :=
  ({ affiant := haisler, statesEachTheory := true },
   { complaintFiled := date 2023 3 1, how := .withComplaint })

/-- Rolando Rubiano, engineer and AQI: on file from the first round, not
attached to the live pleading. -/
def rubianoAffidavit : Affidavit × Filing :=
  ({ affiant := { haisler with designations := [.windstormQualifiedInspector] },
     statesEachTheory := true },
   { complaintFiled := date 2023 3 1, how := .onFileFromEarlier })

def offered : List (Affidavit × Filing) := [haislerAffidavit, rubianoAffidavit]

#rules claim offered

#claim "A certificate of merit was required" : required claim = true

#claim "Haisler holds the license that brings Aran & Franklin within Chapter 150" :
  sameLicense claim haisler = true

#claim "Haisler practises in the defendant's area: engineering" :
  practicesInArea claim haisler = true

#claim "Haisler's certificate complies, so the trial court rightly denied the motion" :
  test claim haislerAffidavit.1 haislerAffidavit.2 = .survives ∧
    motion claim offered = .survives

#rejected "Court of appeals: Haisler is not a qualified affiant because he is not an AQI" :
  qualified claim haisler = false

#claim "The court of appeals' designation test would have failed him, which the statute's test does not" :
  designationReading claim haisler = false ∧ qualified claim haisler = true

#claim "Whether Rubiano's affidavit on file counted need not be decided" :
  motion claim [rubianoAffidavit] = .undecided

/-! ## The joint motion to dismiss -/

/-- The parties settled "issues and questions" only; the claims are pending and
the court of appeals' judgment orders them dismissed. -/
def posture : Posture :=
  { wholeCaseSettled := false, appealIssuesSettled := true, judgmentBarsClaims := true }

#rules posture

#claim "The appeal is not moot" : moot posture = some false

#rejected "The parties: the proceeding is moot" : moot posture = some true

#claim "The Court keeps jurisdiction to decide the merits" : mayDecideMerits posture = some true

#claim "Dismissing the petition, as asked, would leave the parties unable to proceed below" :
  canProceedBelow posture .dismissPetition = false

#claim "Had the whole case been settled, the appeal would have been moot" :
  moot { posture with wholeCaseSettled := true } = some true

end Cases.Tex2026ZodyVAranAndFranklin
