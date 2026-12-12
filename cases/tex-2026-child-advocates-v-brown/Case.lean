import TxLaw.Cases.Harness
import TxLaw.Precedent.ElectronicSignature
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-child-advocates-v-brown/case.md`, formalized. -/

namespace Cases.ChildAdvocatesVBrown

open TxLaw.Rules.BC.ElectronicSignature TxLaw.Precedent.ElectronicSignature

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-child-advocates-v-brown", kind := .decision
    cite := "Child Advocates, Inc. v. Brown, No. 25-0994 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "A showing of the signing process sufficient to attribute an electronic signature shifts the burden; not recalling the signature raises no fact issue."
    source := "data/raw/scotx/2026-12-04/txt/250994pc.txt"
    words := "Child Advocates presented sufficient evidence to show that Brown electronically signed the arbitration agreement. Brown’s evidence in response failed to demonstrate that she did not."
    restsOn := ["BC-322.009", "BC-322.002", "624_SW3d_199", "564_SW3d_105"]
    alsoRelies := ["Rachal v. Reitz, 403 S.W.3d 840 (Tex. 2013)",
      "In re Poly-Am., L.P., 262 S.W.3d 337 (Tex. 2008)", "Tex. Bus. & Com. Code § 322.006(1)",
      "Tex. R. App. P. 59.1"] }

#date "the court of appeals' decision (the signing date is not given)" (date 2025 4 15)

/-- Insperity's site and app: a unique username and password; the block carries
the typed name, username, time stamp and last four social security digits. -/
def signing : Attribution :=
  { procedure := some { verifiesPerson := true }, efficacyShown := true }

#rules signing

/-- "I cannot confirm that the electronic signature is mine. I have no
recollection of signing", with no intent to arbitrate; nothing about the
process, and no explanation of how her details got there. -/
def browns : Response := { noRecollection := true, noIntent := true }

/-- Child Advocates' motion. Its proof is taken as sufficient, not conclusive. -/
def motion : Motion :=
  { signedCopy := true, attribution := signing, conclusive := false, response := browns }

#rules motion

#claim "Child Advocates met its initial burden: the signature is attributable to Brown on its showing" :
  initialBurdenMet motion = true

#claim "Brown raised no fact issue" : factIssue motion.response = false

#claim "The trial court could compel arbitration without an evidentiary hearing" :
  compel motion = true

#rejected "Court of appeals (reversed): a fact issue required an evidentiary hearing" :
  compel motion = false

#claim "A fortiori, an outright denial would not have been enough either" :
  compel { motion with response := { bareDenial := true } } = true

#claim "Evidence impugning the process would have raised one" :
  compel { motion with response := { impugnsProcess := true } } = false

end Cases.ChildAdvocatesVBrown
