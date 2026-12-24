import TxLaw.Rules.Core

/-!
# Health and Safety Code §§ 161.081, 161.082, 161.252: tobacco and e-cigarettes, age 21

Written from the official text as downloaded (current through 2025).

**Modelled.** § 161.081(1-a) (what an e-cigarette is, and the prescription
exclusion of (1-a)(B)) and (1-b) ("minor"); § 161.082(a)(1)–(2) (selling or
giving to someone under 21, directly or through a person who means to pass it
on), (c) (Class C), (d)–(e) (the identification defense), (f) (the military
identification exception); the affirmative defenses of § 161.0825(e), which
reach all of § 161.082. § 161.252(a)(1)–(2) (possession, purchase,
consumption, acceptance, and false proof of age by someone under 21), the
exceptions of (b), (c) and (c-1), the $100 fine of (d), and expunction from the
21st birthday under (e) and § 161.255(a), with its $30 fee (§ 161.255(b)).
Section 161.0815 (approved cessation products), which takes such a product out
of subchapter H (§ 161.082) but not out of subchapter N (§ 161.252).

**Shown.** The age lines that define who is protected and who offends
(§ 161.081(1-b), § 161.082(a), § 161.251(1-b), § 161.252(a)) and when
expunction opens (§ 161.255(a)) are drawn at 21 and they agree
(`age_cutoffs_agree`, `expunction_exactly_when_out_of_class`). The two military
exceptions draw another line, at 18 (§ 161.082(f)(1), § 161.252(c-1)(1)).
The military exception of § 161.082(f) reaches only (a)(1) sales: never a gift
(`gift_has_no_military_exception`) and never (a)(2) (`a2_only_scan_defenses`);
it turns on the same facts as the buyer's exception in § 161.252(c-1)
(`military_exceptions_match`). Both need a purchase at which the card was
presented, so a soldier aged 18 to 20 who is given cigarettes, and the giver,
are excepted by neither (`military_card_needs_a_purchase`). (f) changes the
outcome only for buyers aged 18, 19 or 20 (`military_exception_ages`). The
employment exception of § 161.252(b) needs actual possession
(`employer_exception_needs_possession`). The possession fine is below the
Class C maximum (`possession_fine_below_class_C`). § 161.0815 can excuse the
seller of an approved cessation product while its buyer under 21 still
commits an offense (`cessation_product_seller_and_buyer_differ`).

**Stated as theorems rather than settled quietly.** Whether § 161.082(d) asks
for any apparently valid identification or one that shows the buyer is 21
(`d_two_readings`); whether "unrelated to the cessation of smoking" in
§ 161.081(1-a)(B) qualifies every item of the list or only the last
(`ecig_two_readings`). Each choice is recorded in `CaseLaw` at the end.

**Not modelled.** Whether the actor was criminally negligent (taken as a fact);
what a cigarette or tobacco product is (Tax Code §§ 154.001, 155.001; taken as
a fact); § 161.082(b) (employee responsibility), which says who is liable, not
whether; § 161.083 (ID for buyers under 30); the minor-decoy rules of § 161.088;
§ 161.253 (awareness program, dismissal); procedure under Penal Code §§ 2.02–2.04
for exceptions and defenses. Age is in completed years. This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.HS.TobaccoAge21

/-! ## 1. Types -/

/-- How a prescription relates to the item. § 161.081(1-a)(B) lists "a
prescription medical device, prescription medication, or other prescribed substance". -/
inductive Rx where
  | none | medicalDevice | medication | otherSubstance
  deriving DecidableEq, Repr

/-- The three kinds of thing § 161.081(1-a)(A) and (C)(ii) call an e-cigarette. -/
inductive EcigKind where
  /-- (1-a)(A)(i): "an electronic cigarette or any other device that simulates
  smoking by using a mechanical heating element, battery, or electronic circuit
  to deliver nicotine or other substances". -/
  | device
  /-- (1-a)(A)(ii): "a consumable liquid solution or other material aerosolized
  or vaporized during the use of" such a device, "regardless of whether" it
  contains nicotine. -/
  | consumable
  /-- (1-a)(C)(ii): "a component, part, or accessory for the device". -/
  | componentOrAccessory
  deriving DecidableEq, Repr

/-- What § 161.081(1-a) and § 161.0815 ask about an item. For a cigarette or a
tobacco product, taken as findings, only the two § 161.0815 fields are read. -/
structure Item where
  /-- (1-a)(A), (C)(ii): which of the three the item is; `none` if none. -/
  kind : Option EcigKind := none
  /-- (1-a)(B): whether, and as what, the item is prescribed. -/
  rx : Rx := .none
  /-- (1-a)(B): the prescription is related to the cessation of smoking. -/
  rxForCessation : Bool := false
  /-- § 161.0815(1): FDA-approved for treating nicotine or smoking addiction. -/
  fdaApprovedCessation : Bool := false
  /-- § 161.0815(2): labeled with a "Drug Facts" panel. -/
  drugFactsPanel : Bool := false
  deriving DecidableEq, Repr

/-- "A cigarette, e-cigarette, or tobacco product", § 161.082(a) and
§ 161.252(a). What a cigarette or a tobacco product is (Tax Code §§ 154.001,
155.001) is given as a finding; anything else is tested against § 161.081(1-a).
§ 161.0815 speaks of any "product", so each carries the facts it asks about. -/
inductive Product where
  | cigarette (i : Item := {})
  /-- Tax Code § 155.001(15), which can reach an article "made of tobacco or a
  tobacco substitute", (15)(E). -/
  | tobaccoProduct (i : Item := {})
  /-- Anything else: covered only if § 161.081(1-a) makes it an e-cigarette. -/
  | other (i : Item)
  deriving DecidableEq, Repr

/-- Whether the item was purchased, and whether a military card was shown at
that purchase. § 161.082(f)(2) and § 161.252(c-1)(2) both ask for a card
presented "at the time of purchase", so a card can be presented only where there
was a purchase; one inductive, rather than two Bools, keeps out the impossible
case of a card presented at a purchase that never happened. -/
inductive Purchase where
  /-- No purchase: a gift, or an item otherwise come by. -/
  | none
  /-- A purchase, no military card presented at it. -/
  | plain
  /-- A purchase at which a valid U.S. or state military identification card was presented. -/
  | showingMilitaryId
  deriving DecidableEq, Repr

/-- An identification document presented to the seller. § 161.082(d)–(e). -/
structure IdShown where
  /-- (d): "apparently valid proof of identification": it appears genuine and
  in force. A convincing forgery is apparently valid and not `governmentIssued`. -/
  apparentlyValid : Bool := true
  /-- (e): "a physical description and photograph consistent with the person's appearance". -/
  consistentPhoto : Bool := true
  /-- The age in completed years that the identification "purports to
  establish" for the person (from the birth date it shows), on the day of the
  sale. (e) asks whether that is "21 years of age or older". -/
  purportedAge : Nat
  /-- (e): "issued by a governmental agency". -/
  governmentIssued : Bool := true
  deriving DecidableEq, Repr

/-- A sale or gift, as § 161.082 and § 161.0825(e) ask about it. -/
structure Transfer where
  /-- (a): "sells, gives, or causes to be sold or given" (`.none` is a gift);
  (f): the item "was sold" and the card "presented at the time of purchase". -/
  purchase : Purchase := .plain
  /-- (a): what was sold or given. -/
  product : Product := .cigarette
  /-- (a): the actor acted "with criminal negligence". -/
  negligent : Bool := true
  /-- (a)(1), (f)(1): age in completed years of the person sold or given to. -/
  recipientAge : Nat
  /-- (a)(2): the age in completed years of the someone to whom that person
  "intends to deliver it"; `none` if he means to deliver it to no one. (a)(2)
  asks whether that someone "is younger than 21 years of age". -/
  deliverToAge : Option Nat := none
  /-- (d)–(e): the identification that person presented, if any. -/
  idShown : Option IdShown := none
  /-- § 161.0825(e)(1): "a transaction scan device identified a license or
  certificate as valid". -/
  scanShowedValid : Bool := false
  /-- § 161.0825(e)(1): "the defendant accessed the information and relied on the
  results in good faith". -/
  reliedOnScan : Bool := false
  /-- § 161.0825(e)(2): "the defendant is the owner of a store in which
  cigarettes, e-cigarettes, or tobacco products are sold at retail". -/
  defendantOwnsStore : Bool := false
  /-- § 161.0825(e)(2): "the offense ... occurs in connection with a sale by an
  employee of the owner". -/
  saleByEmployee : Bool := false
  /-- § 161.0825(e)(2)(A): the owner had provided the employee with "a
  transaction scan device in working condition". -/
  providedWorkingScanDevice : Bool := false
  /-- § 161.0825(e)(2)(B): the owner had provided the employee with "adequate
  training in the use of the transaction scan device". -/
  providedScanTraining : Bool := false
  deriving DecidableEq, Repr

/-- An individual, as § 161.252 asks about them. -/
structure Holder where
  /-- (a): age in completed years. -/
  age : Nat
  /-- (a): what the individual possessed, purchased, consumed or accepted. -/
  product : Product := .cigarette
  /-- (a)(1) "possesses"; (b) "possessed ... in the presence of an employer". -/
  possessed : Bool := true
  /-- (a)(1): "consumes, or accepts" it. -/
  consumedOrAccepted : Bool := false
  /-- (a)(1) "purchases"; (c-1)(2): "presents at the time of purchase a valid
  military identification card". -/
  purchase : Purchase := .none
  /-- (a)(2): the age in completed years that a proof of age the individual
  displayed "in order to obtain possession of, purchase, or receive" the item
  represented him or her to be; `none` if none was displayed. (a)(2) asks
  whether it represented "21 years of age or older"; for an individual younger
  than 21 such a proof is necessarily "false, fraudulent, or not actually proof
  of the individual's own age", so the age it shows is all that needs recording. -/
  proofAgeShown : Option Nat := none
  /-- (b): "in the presence of an employer of the individual". -/
  inPresenceOfEmployer : Bool := false
  /-- (b): "possession or receipt ... is required in the performance of the employee's duties". -/
  requiredByDuties : Bool := false
  /-- (c): "participating in an inspection or test of compliance in accordance with Section 161.088". -/
  complianceTest : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 161.081 and § 161.0815 -/

/-- § 161.081(1-b), and § 161.251(1-b) in the same words: "'Minor' means a
person under 21 years of age." -/
def minor (age : Nat) : Bool := age < 21

/-- § 161.081(1-a)(A) and (C)(ii): a device, its consumable, or a component,
part or accessory for it. -/
def ecigA (i : Item) : Bool := i.kind.isSome

/-- § 161.081(1-a)(B), "unrelated to the cessation of smoking" read as
qualifying only the last item, "other prescribed substance". -/
def ecigB (i : Item) : Bool :=
  match i.rx with
  | .none => false
  | .medicalDevice | .medication => true
  | .otherSubstance => !i.rxForCessation

/-- § 161.081(1-a)(B), the phrase read as qualifying every item of the list. -/
def ecigBEvery (i : Item) : Bool := i.rx != .none && !i.rxForCessation

/-- § 161.081(1-a): an e-cigarette. **A choice:** (B) is read with `ecigB`, the
qualifier attaching to its nearest antecedent, so every prescription medical
device and medication is excluded. See `ecig_two_readings`. -/
def eCigarette (i : Item) : Bool := ecigA i && !ecigB i

/-- The other reading of (1-a)(B). -/
def eCigaretteEvery (i : Item) : Bool := ecigA i && !ecigBEvery i

/-- § 161.0815: the subchapter (§§ 161.081–161.0901) "does not apply" to a
product both FDA-approved for treating nicotine or smoking addiction and
labeled with a "Drug Facts" panel. -/
def outside0815 (i : Item) : Bool := i.fdaApprovedCessation && i.drugFactsPanel

/-- § 161.082(a): "a cigarette, e-cigarette, or tobacco product", within the
subchapter (§ 161.0815 takes approved cessation products out of it). -/
def Product.covered082 : Product → Bool
  | .cigarette i | .tobaccoProduct i => !outside0815 i
  | .other i => eCigarette i && !outside0815 i

/-- § 161.252(a): the same words, in subchapter N. § 161.251(1-a) gives
"e-cigarette" "the meaning assigned by Section 161.081", but § 161.0815 speaks
only of "this subchapter" (H), so it does not take anything out of § 161.252.
See `cessation_product_seller_and_buyer_differ`. -/
def Product.covered252 : Product → Bool
  | .cigarette _ | .tobaccoProduct _ => true
  | .other i => eCigarette i

/-! ### § 161.082 -/

/-- (a)(1): with criminal negligence, sells or gives a cigarette, e-cigarette
or tobacco product "to someone who is younger than 21 years of age". -/
def a1 (t : Transfer) : Bool := t.negligent && t.product.covered082 && t.recipientAge < 21

/-- (a)(2): the same "to another person who intends to deliver it to someone
who is younger than 21 years of age". -/
def a2 (t : Transfer) : Bool :=
  t.negligent && t.product.covered082 && t.deliverToAge.any (· < 21)

/-- (e): an identification "satisfies the requirements of Subsection (d)" if it
has a consistent description and photograph, purports to show 21 or older, and
was issued by a governmental agency. -/
def e (i : IdShown) : Bool := i.consistentPhoto && 21 ≤ i.purportedAge && i.governmentIssued

/-- (d): a defense to (a)(1) that the person "presented to the defendant
apparently valid proof of identification". Identification meeting (e) always
satisfies it, and (e) says "if", not "only if": (d) asks only that the proof be
"apparently valid", so a convincing forgery that no agency issued can satisfy it.
**A choice:** proof outside (e) must still have a photograph and description
consistent with the person and purport to show 21 or older; government issue is
not asked of it. See `d_two_readings`. -/
def d (t : Transfer) : Bool :=
  match t.idShown with
  | some i => e i || (i.apparentlyValid && i.consistentPhoto && 21 ≤ i.purportedAge)
  | none => false

/-- (d) read by its own words: any apparently valid identification, or one
that (e) says satisfies it. -/
def dLiteral (t : Transfer) : Bool :=
  match t.idShown with
  | some i => i.apparentlyValid || e i
  | none => false

/-- (f): an exception to (a)(1) where the person the item "was sold" to "(1)
is at least 18 years of age; and (2) presented at the time of purchase a valid
military identification card". -/
def f (t : Transfer) : Bool := 18 ≤ t.recipientAge && t.purchase == .showingMilitaryId

/-- § 161.0825(e)(1): the scan identified the license as valid and the
defendant relied on it in good faith. -/
def scanE1 (t : Transfer) : Bool := t.scanShowedValid && t.reliedOnScan

/-- § 161.0825(e)(2): a store owner whose employee made the sale, having
provided "(A) a transaction scan device in working condition; and (B) adequate
training in the use of" it. -/
def scanE2 (t : Transfer) : Bool :=
  t.defendantOwnsStore && t.saleByEmployee && t.providedWorkingScanDevice && t.providedScanTraining

/-- § 161.0825(e): affirmative defenses "to prosecution under Section 161.082",
the whole section. -/
def scanDefense (t : Transfer) : Bool := scanE1 t || scanE2 t

/-- An offense under § 161.082 with no exception or defense made out. (d) and
(f) reach (a)(1) only; § 161.0825(e) reaches both. -/
def offense082 (t : Transfer) : Bool :=
  ((a1 t && !d t && !f t) || a2 t) && !scanDefense t

/-- The same with (d) read as `dLiteral`. -/
def offense082Literal (t : Transfer) : Bool :=
  ((a1 t && !dLiteral t && !f t) || a2 t) && !scanDefense t

/-- (c): "An offense under this section is a Class C misdemeanor." -/
def grade082 : Grade := .classC

/-! ### § 161.252 and § 161.255 -/

/-- (a)(1): "An individual who is younger than 21 years of age ... possesses,
purchases, consumes, or accepts" a covered item. -/
def pa1 (h : Holder) : Bool :=
  h.age < 21 && h.product.covered252 && (h.possessed || h.consumedOrAccepted || h.purchase != .none)

/-- (a)(2): the same individual "falsely represents himself or herself to be 21
years of age or older by displaying proof of age that is false". -/
def pa2 (h : Holder) : Bool := h.age < 21 && h.product.covered252 && h.proofAgeShown.any (21 ≤ ·)

/-- (b): the individual "possessed the cigarette, e-cigarette, or tobacco
product in the presence of an employer", if possession or receipt "is required
in the performance of the employee's duties". -/
def pb (h : Holder) : Bool := h.possessed && h.inPresenceOfEmployer && h.requiredByDuties

/-- (c): "participating in an inspection or test of compliance in accordance
with Section 161.088". -/
def pc (h : Holder) : Bool := h.complianceTest

/-- (c-1): "(1) is at least 18 years of age; and (2) presents at the time of
purchase a valid military identification card". With no purchase there is no
time of purchase, so (2) cannot be met. -/
def pc1 (h : Holder) : Bool := 18 ≤ h.age && h.purchase == .showingMilitaryId

/-- An offense under § 161.252. (b), (c) and (c-1) are each "an exception to
the application of this section", so each reaches (a)(1) and (a)(2). -/
def offense252 (h : Holder) : Bool := (pa1 h || pa2 h) && !pb h && !pc h && !pc1 h

/-- § 161.252(d): "a fine not to exceed $100". -/
def maxFine252 : Cents := 100_00

/-- § 161.252(e), § 161.255(a): the individual "may apply to the court to have
the conviction expunged on or after the individual's 21st birthday". -/
def expungeEligible (age : Nat) : Bool := 21 ≤ age

/-- § 161.255(b): "a reimbursement fee in the amount of $30 for each application". -/
def expungeFee : Cents := 30_00

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.HS, "161.081"), (.HS, "161.0815"), (.HS, "161.082"), (.HS, "161.0825"),
   (.HS, "161.083"), (.HS, "161.088"), (.HS, "161.251"), (.HS, "161.252"),
   (.HS, "161.253"), (.HS, "161.255"), (.HS, "161.257"), (.PE, "12.23"), (.TX, "155.001")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A plain sale of a covered item, nothing shown. -/
def plainSale (n : Nat) : Transfer := { recipientAge := n }

/-- A buyer who purchased and possesses a covered item, nothing else. -/
def plainBuyer (n : Nat) : Holder := { age := n, purchase := .plain }

/-- **The lines at 21 agree.** For every age, the person is a "minor" under
§ 161.081(1-b) exactly when a plain sale to them is an offense under
§ 161.082(a)(1), exactly when their purchase is an offense under
§ 161.252(a)(1), exactly when they cannot yet apply for expunction. -/
theorem age_cutoffs_agree (n : Nat) :
    (minor n = true ↔ offense082 (plainSale n) = true) ∧
    (minor n = true ↔ offense252 (plainBuyer n) = true) ∧
    (minor n = true ↔ expungeEligible n = false) := by
  simp [minor, offense082, plainSale, a1, a2, d, f, scanDefense, scanE1, scanE2, offense252,
    plainBuyer, pa1, pa2, pb, pc, pc1, expungeEligible, Product.covered082, Product.covered252,
    outside0815]
  constructor <;> exact ⟨decide_eq_true, of_decide_eq_true⟩

/-- **Expunction opens exactly when the offense closes.** An individual may
apply under § 161.255(a) at an age exactly when no one of that age can commit
an offense under § 161.252. -/
theorem expunction_exactly_when_out_of_class (n : Nat) :
    expungeEligible n = true ↔ ∀ h : Holder, h.age = n → offense252 h = false := by
  constructor
  · intro hn h ha
    simp [expungeEligible] at hn
    simp [offense252, pa1, pa2, ha]
    omega
  · intro hall
    have := hall { age := n } rfl
    simp [offense252, pa1, pa2, pb, pc, pc1, Product.covered252] at this
    simp [expungeEligible]
    omega

/-- **(f) never reaches a gift.** (f) speaks of the person to whom the item
"was sold" and a card presented "at the time of purchase"; a gift has neither.
So a gift to someone under 21 is an offense unless (d) or § 161.0825(e) is made
out, whatever the recipient's age or military status. -/
theorem gift_has_no_military_exception (t : Transfer) (hk : t.purchase = .none)
    (h1 : a1 t = true) (hd : d t = false) (hs : scanDefense t = false) :
    offense082 t = true := by
  simp [offense082, h1, hd, hs, f, hk]

/-- **Nothing in § 161.082 itself reaches (a)(2).** A sale to a person meaning
to deliver to someone under 21 is an offense whatever identification was shown
and whatever the buyer's age or military status; only the scan-device defenses
of § 161.0825(e) can answer it. -/
theorem a2_only_scan_defenses (t : Transfer) (h2 : a2 t = true) :
    offense082 t = !scanDefense t := by
  simp [offense082, h2]

/-- A 19-year-old soldier buying for himself, with a military card shown at
purchase, is within (f); the same card does not help the seller when he buys
for a 17-year-old, because (f) excepts only (a)(1). -/
theorem soldier_cases :
    offense082 { recipientAge := 19, purchase := .showingMilitaryId } = false ∧
    offense082 { recipientAge := 19, purchase := .showingMilitaryId,
                 deliverToAge := some 17 } = true := by
  decide

/-- **A military card needs a purchase, on both sides.** For anyone aged 18 to
20: given an item (no purchase), the giver commits an offense under
§ 161.082(a)(1) and the recipient one under § 161.252(a)(1), since (f)(2) and
(c-1)(2) each ask for a card presented "at the time of purchase"; bought with
the card shown, neither does. -/
theorem military_card_needs_a_purchase (n : Nat) (h18 : 18 ≤ n) (h21 : n < 21) :
    (offense082 { recipientAge := n, purchase := .none } = true ∧
     offense252 { age := n, purchase := .none } = true) ∧
    (offense082 { recipientAge := n, purchase := .showingMilitaryId } = false ∧
     offense252 { age := n, purchase := .showingMilitaryId } = false) := by
  simp [offense082, a1, a2, d, f, scanDefense, scanE1, scanE2, offense252, pa1, pa2, pb, pc, pc1,
    Product.covered082, Product.covered252, outside0815]
  omega

/-- (f) changes the outcome only for buyers aged 18, 19 or 20: below 18 it
does not apply, and from 21 there is nothing under (a)(1) to except. -/
theorem military_exception_ages (t : Transfer) (h1 : a1 t = true) (hf : f t = true) :
    18 ≤ t.recipientAge ∧ t.recipientAge < 21 := by
  simp [a1, f] at h1 hf
  omega

/-- **The two military exceptions match.** § 161.082(f)(1)–(2) and
§ 161.252(c-1)(1)–(2) set the same two conditions in the same words (at least
18; a valid U.S. or state military card presented at the time of purchase), so
for every age and every way the item changed hands the seller is excepted under
(f) exactly when the buyer is under (c-1). -/
theorem military_exceptions_match (n : Nat) (p : Purchase) :
    f { recipientAge := n, purchase := p } = pc1 { age := n, purchase := p } := by
  simp [f, pc1]

/-- § 161.252(c-1) is an exception to "this section", so unlike § 161.082(f)
it reaches (a)(2) as well: a purchase by a 19-year-old who showed a false
license and also presented a military card is no offense under § 161.252. -/
theorem c1_reaches_a2 :
    pa2 { age := 19, purchase := .showingMilitaryId,
          proofAgeShown := some 21, possessed := false } = true ∧
    offense252 { age := 19, purchase := .showingMilitaryId,
                 proofAgeShown := some 21, possessed := false } = false := by
  decide

/-- **(d) admits two readings.** A 19-year-old shows a genuine, government-issued
license with her own photograph and true birth date. It is "apparently valid
proof of identification" in the words of (d), but does not meet (e), because it
does not purport to show 21 or older. Read literally, (d) is a defense; read
with (e)'s age element, it is not. (e) says when an identification "satisfies"
(d) ("if"), not that no other does, so it compels neither. Section 161.083 pairs
the same phrase (161.083(a)) with the same (e)-style sufficient condition
(161.083(c)), so it repeats the question rather than settling it. The chosen
reading `d` has the absurdity canon behind it: on the literal reading a clerk
who sees a license showing the buyer is 19 and sells anyway has a defense.
It remains a recorded choice. -/
theorem d_two_readings :
    ∃ t : Transfer, offense082 t = true ∧ offense082Literal t = false :=
  ⟨{ recipientAge := 19, idShown := some { purportedAge := 19 } }, by decide⟩

/-- Every defense under the chosen reading is one under the literal reading, so
identification that meets (e) is a defense under both. -/
theorem d_readings_agree_within_e (t : Transfer) (h : d t = true) : dLiteral t = true := by
  unfold d at h
  unfold dLiteral
  split at h
  · simp only [Bool.or_eq_true, Bool.and_eq_true] at h ⊢
    rcases h with h | h
    · exact Or.inr h
    · exact Or.inl h.1.1
  · simp at h

/-- **(1-a)(B) admits two readings.** A battery-powered device that delivers
nicotine, prescribed to help the patient stop smoking, not FDA-approved with a
"Drug Facts" panel (so § 161.0815 does not take it out of the subchapter): if
"unrelated to the cessation of smoking" qualifies only "other prescribed
substance", it is excluded from (1-a) as a "prescription medical device"; if
it qualifies the whole list, it is an e-cigarette. -/
theorem ecig_two_readings :
    ∃ i : Item, outside0815 i = false ∧ eCigarette i = false ∧ eCigaretteEvery i = true :=
  ⟨{ kind := some .device, rx := .medicalDevice, rxForCessation := true }, by decide⟩

/-- The exclusion is narrower under the reading that qualifies every item: an
item that is an e-cigarette under the chosen reading is one under the other. -/
theorem ecig_choice_is_narrower (i : Item) (h : eCigarette i = true) :
    eCigaretteEvery i = true := by
  unfold eCigarette ecigB at h
  unfold eCigaretteEvery ecigBEvery
  cases hr : i.rx <;> simp_all

/-- A refill liquid with no nicotine is an e-cigarette: (1-a)(A)(ii) says
"regardless of whether the liquid solution or material contains nicotine". -/
example : eCigarette { kind := some .consumable } = true := by decide

/-- **§ 161.0815 reaches the seller, not the buyer.** A battery-powered
nicotine device sold over the counter, FDA-approved for treating nicotine
addiction and labeled with a "Drug Facts" panel, is an e-cigarette under
§ 161.081(1-a) (it is no prescription item). § 161.0815 takes it out of subchapter H, so selling it to a
19-year-old is no offense under § 161.082; § 161.252 is in subchapter N, which
borrows § 161.081's definition (§ 161.251(1-a)) but not § 161.0815, so the
19-year-old who buys it commits one. -/
theorem cessation_product_seller_and_buyer_differ :
    let inhaler : Product :=
      .other { kind := some .device, fdaApprovedCessation := true, drugFactsPanel := true }
    offense082 { recipientAge := 19, product := inhaler } = false ∧
    offense252 { age := 19, product := inhaler, purchase := .plain } = true := by
  decide

/-- § 161.0815 is not limited to e-cigarettes: an approved lozenge with a "Drug
Facts" panel, found to be a tobacco product, is outside § 161.082 but not
§ 161.252. Approval without the panel is not enough. -/
example :
    let lozenge : Item := { fdaApprovedCessation := true, drugFactsPanel := true }
    offense082 { recipientAge := 19, product := .tobaccoProduct lozenge } = false ∧
    offense252 { age := 19, product := .tobaccoProduct lozenge, purchase := .plain } = true ∧
    offense082 { recipientAge := 19,
                 product := .tobaccoProduct { fdaApprovedCessation := true } } = true := by
  decide

/-- A product that is no e-cigarette is covered by neither section: a nicotine
patch (no device, liquid or part) sold to a 17-year-old. -/
example : offense082 { recipientAge := 17, product := .other {} } = false ∧
    offense252 { age := 17, product := .other {} } = false := by decide

/-- § 161.252(d): the possession fine tops out below the Class C maximum of
Penal Code § 12.23, the grade § 161.082(c) gives the seller. -/
theorem possession_fine_below_class_C : maxFine252 < maxFine grade082 * 100 := by
  simp [maxFine252, maxFine, grade082]

/-- The employment exception needs both of its conditions: a 17-year-old
stocking shelves in front of the employer is excepted; one merely smoking in
front of the employer is not. -/
example : offense252 { age := 17, inPresenceOfEmployer := true, requiredByDuties := true } = false ∧
    offense252 { age := 17, inPresenceOfEmployer := true } = true := by decide

/-- **(b) needs possession.** (b) excepts an individual who "possessed" the item
in front of an employer. A 17-year-old who shows a false license in front of the
employer, in a job that requires handling tobacco, but never comes to possess
anything, still commits the (a)(2) offense. -/
theorem employer_exception_needs_possession :
    offense252 { age := 17, possessed := false, proofAgeShown := some 22,
                 inPresenceOfEmployer := true, requiredByDuties := true } = true := by
  decide

/-- A decoy in a compliance test is excepted, whatever the act. -/
example : offense252 { age := 16, complianceTest := true, proofAgeShown := some 21 } = false := by
  decide

/-- (a)(2) turns on the age the proof shows: a 19-year-old who shows a license
making him 21 commits it; one who shows a license making him 20 (or his own,
showing 19) does not, though he may still commit (a)(1) by buying. -/
example :
    pa2 { age := 19, possessed := false, proofAgeShown := some 21 } = true ∧
    pa2 { age := 19, possessed := false, proofAgeShown := some 20 } = false ∧
    pa2 { age := 19, possessed := false, proofAgeShown := some 19 } = false := by decide

/-! ### Worked cases -/

-- A clerk who sells to a 20-year-old with no ID: Class C offense.
example : offense082 (plainSale 20) = true ∧ grade082 = .classC := by decide
-- The same buyer showed a state license saying 22, with her photo: (d) via (e).
example : offense082 { recipientAge := 20, idShown := some { purportedAge := 22 } } = false := by
  decide
-- (e) draws the line at 21: a license making her 21 is a defense, one making her 20 is not.
example : offense082 { recipientAge := 20, idShown := some { purportedAge := 21 } } = false ∧
    offense082 { recipientAge := 20, idShown := some { purportedAge := 20 } } = true := by decide
-- (d) asks only "apparently valid": a convincing forged license with a matching
-- photo, making a 20-year-old 25, is a defense although no agency issued it.
-- Not if the forgery is obvious, the photo is of someone else, or it shows under 21.
example :
    let forged : IdShown := { purportedAge := 25, governmentIssued := false }
    let sale (i : IdShown) : Transfer := { recipientAge := 20, idShown := some i }
    offense082 (sale forged) = false ∧
    offense082 (sale { forged with apparentlyValid := false }) = true ∧
    offense082 (sale { forged with consistentPhoto := false }) = true ∧
    offense082 (sale { forged with purportedAge := 20 }) = true := by decide
-- (a)(2) draws it at the age of the person the buyer means to supply: a 25-year-old
-- buying for a 20-year-old friend commits it; buying for a 21-year-old, not.
example : offense082 { recipientAge := 25, deliverToAge := some 20 } = true ∧
    offense082 { recipientAge := 25, deliverToAge := some 21 } = false := by decide
-- A 17-year-old with a military card: (f)(1) fails. The line there is 18, not 21.
example : offense082 { recipientAge := 17, purchase := .showingMilitaryId } = true ∧
    offense082 { recipientAge := 18, purchase := .showingMilitaryId } = false := by decide
-- The clerk relied in good faith on a scan device: § 161.0825(e)(1), even under (a)(2).
example : offense082
    { recipientAge := 25, deliverToAge := some 17, scanShowedValid := true,
      reliedOnScan := true } = false := by
  decide
-- Each element of (e)(2) is needed: an owner whose clerk sold to a 19-year-old has
-- the defense with a working device and training, not without the training.
example :
    let t : Transfer :=
      { recipientAge := 19, defendantOwnsStore := true, saleByEmployee := true,
        providedWorkingScanDevice := true, providedScanTraining := true }
    offense082 t = false ∧ offense082 { t with providedScanTraining := false } = true := by
  decide
-- A 20-year-old convicted under § 161.252 can apply a year later, for $30.
example : expungeEligible 20 = false ∧ expungeEligible 21 = true ∧ expungeFee = 30_00 := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `d`, `offense082`; witnessed by `d_two_readings`. -/
def whatSatisfiesD : OpenQuestion where
  sections := [(.HS, "161.082"), (.HS, "161.083")]
  question := "Is the defense of § 161.082(d), 'apparently valid proof of identification', \
    made out by any apparently valid identification, or only by one that, like those described \
    in (e), purports to show the person is 21 or older?"
  assumed := "By identification meeting (e), or by other apparently valid identification \
    with a consistent photograph and description that purports to show 21 or older, such as \
    a convincing forgery (`d`); not by any apparently valid identification (`dLiteral`)."

/-- `ecigB`, `eCigarette`; witnessed by `ecig_two_readings`. -/
def cessationQualifier : OpenQuestion where
  sections := [(.HS, "161.081")]
  question := "In § 161.081(1-a)(B), does 'unrelated to the cessation of smoking' qualify \
    'prescription medical device' and 'prescription medication', or only 'other prescribed \
    substance'?"
  assumed := "Only 'other prescribed substance' (`ecigB`): every prescription medical device \
    and medication is excluded from 'e-cigarette'."

theorem whatSatisfiesD_settled : Settled whatSatisfiesD := sorry
theorem cessationQualifier_settled : Settled cessationQualifier := sorry

end CaseLaw

end TxLaw.Rules.HS.TobaccoAge21
