import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XXI: exterior security cameras

Written from the printed code (Supplement No. 92), §§ 28-671 to 28-673: which
businesses must run exterior cameras, the camera's specifications, 72-hour
production of footage, 30 days of storage, signs, and the § 1-6 fine.

What the text leaves open, each stated as a theorem:

* **"Two megapixels" and 1920 by 1080.** § 28-672(a) requires "a minimum
  resolution of two megapixels" and "a minimum aspect ratio of 1920 horizontal
  pixels by 1080 vertical pixels". 1920 × 1080 = 2,073,600 pixels: enough if a
  megapixel is 1,000,000, short if it is 2^20 (`full_hd_and_megapixels`). The
  "aspect ratio" is given as pixel counts, which read literally is 16:9.
* **The nightclub definition is missing.** § 28-671(1) takes "nightclubs and
  bars, as defined in section 21-17". § 21-17(a) defines "bar" (50 percent or
  more of gross revenues from alcohol) and, separately, "restaurant bar" (an
  area of a restaurant), besides two cigarette terms, all "as used in this
  section". No definition of nightclub is there (`CaseLaw.nightclub`), and
  nothing says whether a restaurant bar is one of the "bars".

Not modelled: camera placement "in consultation with HPD" and whether the
cameras give "an overall view" (Bool inputs). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28SecurityCameras

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state cap the § 1-6 fine sits under. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["28-671", "28-672", "28-673"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- § 28-671: covered businesses. -/
inductive Business where
  | nightclubOrBar | sexuallyOriented | convenienceStore | gameRoom | other
  deriving DecidableEq, Repr

def covered : Business → Bool
  | .other => false
  | _ => true

/-- Camera specifications. -/
structure Camera where
  width : Nat
  height : Nat
  fps : Nat
  wdr : Bool
  mp4Export : Bool
  timestamp : Bool

/-- A megapixel, under either reading. -/
def megapixel (binary : Bool) : Nat := if binary then 1_048_576 else 1_000_000

/-- § 28-672(a). -/
def cameraOk (binary : Bool) (c : Camera) : Bool :=
  2 * megapixel binary ≤ c.width * c.height && 1920 ≤ c.width && 1080 ≤ c.height && 30 ≤ c.fps &&
    c.wdr && c.mp4Export && c.timestamp

/-- § 28-672(b)–(e): always operating; footage "within 72 hours"; library
"not less than 30 days"; signs at public entrances and exits. -/
def operationOk (alwaysOn : Bool) (hoursToProduce libraryDays : Nat) (signs : Bool) : Bool :=
  alwaysOn && hoursToProduce ≤ 72 && 30 ≤ libraryDays && signs

/-- § 28-673: an offense under § 1-6 (fine up to $500). -/
def offense (b : Business) (camerasOk operating : Bool) : Bool := covered b && !(camerasOk && operating)

/-- § 28-673 states no fine of its own, so § 1-6(a)'s applies, each day a separate offense. -/
def maxFineForDays (days : Nat) : Cents := generalMaxFine days

def fullHd : Camera := ⟨1920, 1080, 30, true, true, true⟩

theorem full_hd_and_megapixels :
    1920 * 1080 = 2_073_600 ∧ cameraOk false fullHd = true ∧ cameraOk true fullHd = false := by decide

/-- A 2560 × 1440 camera passes on either reading. -/
example : cameraOk true ⟨2560, 1440, 30, true, true, true⟩ = true := by decide

example : operationOk true 72 30 true = true ∧ operationOk true 73 30 true = false ∧
    operationOk true 72 29 true = false := by decide

theorem other_businesses_free (c o : Bool) : offense .other c o = false := by simp [offense, covered]

namespace CaseLaw

def nightclub : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-671(1) covers 'nightclubs and bars, as defined in section \
    21-17'. Section 21-17 defines 'bar' for that section only and does not define 'nightclub'. \
    Which businesses are covered?"
  assumed := "Coverage is an input (`Business.nightclubOrBar`)."

theorem nightclub_settled : Settled nightclub := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28SecurityCameras
