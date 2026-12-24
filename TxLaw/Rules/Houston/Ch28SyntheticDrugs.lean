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
* **Which charges police supervision answers.** § 28-575(a) is "a defense to
  prosecution under the provisions of this article" that the person "possessed"
  the drug under supervision; read as answering a charge of any act done while so
  possessing it, not of possession alone (`CaseLaw.supervisedOtherActs`).

Fines here can exceed $500 and §§ 28-572 and 28-573 prescribe no mental state
for possessing, selling or displaying, so § 1-6(b) requires knowledge (`knew`).

Not modelled: whether a compound has a "legitimate relation" to the
advertised use, or whether packaging "suggests" a marihuana substitute (Bool
inputs); destroying what has been seized (§ 28-576; `seizable` models the
seizure). A reading aid, not legal advice.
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

/-- § 28-572: the acts it forbids. "Offer, display, market or advertise for
sale" is one constructor. -/
inductive Act where
  | possess | provide | sell | barter | produce | manufacture | distribute
  | offerForSale | purchaseWithIntent
  deriving DecidableEq, Repr

/-- § 1-6(b): the fine exceeds $500 and no mental state is prescribed, so the
person must have "acted with knowledge". -/
def knowledgeOk (knew : Bool) : Bool := !knowledgeRequired (dollars 2_000) false || knew

/-- § 28-572, with the § 28-575 defenses: (a) "possessed ... under the lawful
supervision of an authorized law enforcement officer"; (b) "expressly permitted
by state or federal law". `act = none`: did none of the forbidden acts.
`policeSupervision`: in doing the act charged, the person possessed the drug
under that supervision "to enforce or ensure compliance with this article".
**A choice:** (a) answers any act so done, being "a defense to prosecution under
the provisions of this article" (`CaseLaw.supervisedOtherActs`). -/
def offense572 (p : Product) (act : Option Act) (policeSupervision lawful knew : Bool) : Bool :=
  act.isSome && isIllicit p && knowledgeOk knew && !policeSupervision && !lawful

/-- § 28-573: herbal incense for sale must be displayed and list "each active
ingredient"; § 28-575(b) reaches this offense too. -/
def offense573 (p : Product) (forSale lawful knew : Bool) : Bool :=
  forSale && p.herbalIncense && !(p.displayed && p.ingredientsLabelled) && knowledgeOk knew && !lawful

/-- § 28-574: "a fine not to exceed $2000.00"; each package a separate offense. -/
def maxFine (packages : Nat) : Cents := dollars 2_000 * packages

/-- § 28-576: seizable if dealt with in violation. The defenses are "to
prosecution" and knowledge goes to conviction, so seizure is modelled on the
conduct alone. -/
def seizable (p : Product) (act : Option Act) (forSale : Bool) : Bool :=
  offense572 p act false false true || offense573 p forSale false true

theorem fifty_packets : maxFine 50 = dollars 100_000 := by decide

theorem label_does_not_save :
    let p : Product := ⟨true, true, false, false, true, true, true⟩
    offense573 p true false true = false ∧ offense572 p (some .sell) false false true = true := by
  decide

/-- Plain potpourri with nothing synthetic and no sales talk is not illicit. -/
example : isIllicit ⟨true, false, false, false, true, true, true⟩ = false := by decide

/-- No act done while possessing the drug under police supervision is a
§ 28-572 offense. -/
theorem police_supervision_defense (p : Product) (act : Option Act) (l k : Bool) :
    offense572 p act true l k = false := by
  simp [offense572]

/-- A supervised purchase is excused and an unsupervised sale is not; without
knowledge there is no offense; express permission excuses § 28-573 too. -/
example :
    let p : Product := ⟨true, true, false, false, true, true, false⟩
    offense572 p (some .purchaseWithIntent) true false true = false ∧
    offense572 p (some .sell) false false true = true ∧
    offense572 p (some .possess) false false false = false ∧
    offense573 p true false true = true ∧ offense573 p true true true = false ∧
    offense573 p true false false = false := by decide

namespace CaseLaw

def supervisedOtherActs : OpenQuestion where
  sections := [(.HS, "481.002")]
  question := "Houston Code § 28-575(a) makes it 'a defense to prosecution under the provisions \
    of this article that the person possessed the illicit synthetic drug under the lawful \
    supervision' of an officer. Does it answer only a charge of possession, or also a charge of \
    selling or another act with the supervised drug?"
  assumed := "Any act done while possessing the drug under that supervision (`offense572`)."

theorem supervisedOtherActs_settled : Settled supervisedOtherActs := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28SyntheticDrugs
