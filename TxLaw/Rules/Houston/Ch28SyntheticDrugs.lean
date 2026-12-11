import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XVII: illicit synthetic drugs

Written from the printed code (Supplement No. 92), §§ 28-571 to 28-576: what
an illicit synthetic drug and herbal incense are, the prohibition, the display
and label rules, the per-package fine and the defenses.

What the text leaves open, each stated as a theorem:

* **Fines multiply by the package.** § 28-574 makes "each separate package,
  container, or other separate unit" a separate offense at up to $2,000; a
  shelf of 50 packets can carry $100,000 (`fifty_packets`).
* **Labelled herbal incense can still be an illicit drug.** § 28-573's label
  rule and § 28-572's ban overlap: a product that lists its ingredients but
  contains a synthetic compound unrelated to its use breaks § 28-572 only
  (`label_does_not_save`).
* **§ 28-575 is headed "Affirmative defenses" but says "It is a defense"**;
  read as ordinary defenses.

Not modelled: whether a compound has a "legitimate relation" to the
advertised use, or whether packaging "suggests" a marihuana substitute (Bool
inputs); seizure and destruction (§ 28-576). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28SyntheticDrugs

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Health and Safety Code definition § 28-571 uses. -/
def cites : List (Code × String) := [(.HS, "481.002"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["28-571", "28-572", "28-573", "28-574", "28-575", "28-576"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- A plant product's facts. -/
structure Product where
  plantMaterial : Bool
  /-- (1) a synthetic chemical with no legitimate relation to the advertised use -/
  unrelatedSynthetic : Bool
  /-- (2) packaging implies a marihuana or controlled-substance substitute -/
  packagingImpliesSubstitute : Bool
  /-- (3) sales talk implies the same -/
  salesTalkImpliesSubstitute : Bool
  /-- herbal incense: smokable aromatic plant material -/
  herbalIncense : Bool
  displayed : Bool
  ingredientsLabelled : Bool

/-- § 28-571 "Illicit synthetic drug", items (1)–(3). -/
def isIllicit (p : Product) : Bool :=
  p.plantMaterial && (p.unrelatedSynthetic || p.packagingImpliesSubstitute || p.salesTalkImpliesSubstitute)

/-- § 28-572, with the § 28-575 defenses (police supervision; permitted by
state or federal law). -/
def offense572 (p : Product) (dealtWith policeSupervision lawful : Bool) : Bool :=
  dealtWith && isIllicit p && !policeSupervision && !lawful

/-- § 28-573: herbal incense for sale must be displayed and list "each active ingredient". -/
def offense573 (p : Product) (forSale : Bool) : Bool :=
  forSale && p.herbalIncense && !(p.displayed && p.ingredientsLabelled)

/-- § 28-574: "a fine not to exceed $2000.00"; each package a separate offense. -/
def maxFine (packages : Nat) : Cents := dollars 2_000 * packages

/-- § 28-576: seizable if dealt with in violation. -/
def seizable (p : Product) (dealtWith forSale : Bool) : Bool :=
  offense572 p dealtWith false false || offense573 p forSale

theorem fifty_packets : maxFine 50 = dollars 100_000 := by decide

theorem label_does_not_save :
    let p : Product := ⟨true, true, false, false, true, true, true⟩
    offense573 p true = false ∧ offense572 p true false false = true := by decide

/-- Plain potpourri with nothing synthetic and no sales talk is not illicit. -/
example : isIllicit ⟨true, false, false, false, true, true, true⟩ = false := by decide

/-- Under police supervision there is no § 28-572 offense. -/
theorem police_supervision_defense (p : Product) (d l : Bool) : offense572 p d true l = false := by
  simp [offense572]

end TxLaw.Rules.Houston.Ch28SyntheticDrugs
