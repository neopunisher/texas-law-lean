import TxLaw.Cases.Harness
import TxLaw.Rules.BC.GeneticTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.GeneticTesting

/-! The invented facts of `cases/invented-biometric-capture/case.md`, formalized. -/

namespace Cases.InventedBiometricCapture

#date "the gym's prints were held and the faces captured" (date 2025 8 1)

def gymScan : Capture :=
  { identifier := .fingerprint, commercialPurpose := true,
    informedBefore := true, consented := true }

def departed : Retention := { purposeExpires := some (date 2024 6 30) }

def sale : Passing := { otherConsent := true }

def webFaces : Capture :=
  { identifier := .handOrFaceGeometry, commercialPurpose := true,
    publiclyAvailableMedia := true, postedByIndividual := true,
    use := { aiTraining := true, aiIdentifiesIndividual := true } }

def swab : Identifier := .dnaSample

#rules gymScan
#rules departed
#rules sale

#claim "The gym's capture with notice and consent does not violate § 503.001(b)" :
  captureViolates (date 2024 1 15) gymScan = some false

#claim "The departed member's print had to be destroyed by 30 June 2025" :
  destroyBy departed = some (date 2025 6 30)

#claim "A general consent does not permit selling the print" : mayDisclose sale = false

#claim "The 2026 face capture violates § 503.001(b)" :
  captureViolates (date 2026 2 1) webFaces = some true

#claim "The same capture in 2025 violated it too" :
  captureViolates (date 2025 2 1) webFaces = some true

#claim "A DNA sample is not a biometric identifier" : biometric swab = false

end Cases.InventedBiometricCapture
