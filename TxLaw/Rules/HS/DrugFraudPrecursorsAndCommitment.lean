import TxLaw.Rules.Core
import TxLaw.Rules.HS.InpatientAndPredatorCommitment

/-!
# Health and Safety Code §§ 481.102, 481.124, 481.129 and 574.035

Penalty Group 1, possessing chemicals with intent to manufacture, drug and
prescription fraud, and the order for extended inpatient mental health
services. Written from the official text as downloaded (§ 481.102 last amended
2023, § 481.124 in 2021, § 481.129 in 2019, § 574.035 in September 2025).

**Modelled.**
* § 481.102(1)–(16): whether a substance is in Penalty Group 1, from which
  entry it is, in what form it is, and what the entry's conditions ask. The
  names that carry no condition of their own are one fact (an opiate or
  derivative named in that subdivision), not a list. Membership by offense date for the entries added in
  2017 and the fentanyl entries struck in 2021 and 2023.
* § 481.124(a)–(f): the chemicals, both presumptions (each permits a finding and
  neither makes it), and the grades.
* § 481.129(a), (a-1), (b)–(g): every way of committing the offense and every
  grade, with the dates of the 2011, 2016 and 2019 changes to (a) and (a-1).
* § 574.035(a), (c)–(e), (h), (i): the findings, the evidence, the length and the
  bar, including S.B. 1164's text for a hearing from 1 through 16 September
  2025 (taking H.B. 16's for an application submitted in those days and heard
  later is a choice); with it the testimony rule of § 574.031(d-2) and the
  renewal findings of § 574.066(f).

**Not modelled.** Who the substances in § 481.102(1), (2) and (4) are by name;
the other Penalty Groups (which group a substance is listed in is a fact here);
the delivery and possession ladders (in `ControlledSubstanceDelivery` and
`ControlledSubstancePossession`); PG1 as it stood before 1 September 2009; the
rules the director adopts naming immediate precursors, precursors and
exemptions (findings); Penal Code § 12.42 and other enhancements, drug-free
zones (§ 481.134) and preparatory offenses (§ 481.108). Subsections (b), (f),
(g) and (j) of § 574.035 are repealed. Also not modelled: outpatient orders
(§ 574.0355), the jury waiver's form (§ 574.032(c)), the certificates
(§ 574.009), the rest of § 574.066, modification, appeal, and § 574.035 before
1 September 2019. Undefined terms ("valid medical purpose", "material",
"fraud", "overt act", "serious harm" and the like) are findings.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.DrugFraudPrecursorsAndCommitment

/-! ## § 481.102: Penalty Group 1 -/

/-- The kinds of isomer the subdivisions tell apart. (3)(D)(i) names "optical,
position, and geometric isomers"; (6) only "optical isomers". -/
inductive Isomer where
  | optical | position | geometric | other
  deriving DecidableEq, Repr

/-- What form of the named substance is in hand. A mixture containing it counts
as `itself`: a controlled substance includes "the aggregate weight of any
mixture, solution, or other substance containing a controlled substance"
(§ 481.002(5)). -/
inductive Form where
  | itself
  | isomer (kind : Isomer)
  | ester
  | ether
  | salt
  | saltOfIsomer (kind : Isomer)
  | saltOfEster
  | saltOfEther
  | compound
  | derivative
  | preparation
  deriving DecidableEq, Repr

/-- Which entry of § 481.102 the substance answers to. -/
inductive Base where
  /-- An opiate named in (1), other than difenoxin. -/
  | opiate1
  /-- (1): "Difenoxin not listed in Penalty Group 3 or 4". -/
  | difenoxin
  /-- An opium derivative named in (2), other than etorphine. -/
  | derivative2
  /-- (2): "Etorphine, except hydrochloride salt". `hydrochlorideSalt`: what is
  in hand is a hydrochloride salt. -/
  | etorphine (hydrochlorideSalt : Bool)
  /-- (3)(A): "Opium and opiate", none of the names below. -/
  | opiumOrOpiate
  | codeine
  | ethylmorphine
  | hydrocodone
  | morphine
  /-- A name (3)(A) includes with no condition of its own: dihydroetorphine,
  hydromorphone, oxycodone, raw opium, thebaine and the rest. -/
  | named3A
  | thebaineButorphanol
  | nalmefene
  | naloxone
  | naltrexone
  /-- (3)(B): a substance "chemically equivalent or identical to a substance
  described by Paragraph (A)". -/
  | equivalentOf3A (isoquinolineAlkaloidOfOpium : Bool)
  /-- (3)(C): "Opium poppy and poppy straw". -/
  | opiumPoppyOrStraw
  /-- (3)(D): "Cocaine". -/
  | cocaine
  /-- (3)(D)(ii): "coca leaves". `decocainized`: "decocainized coca leaves or
  extractions of coca leaves that do not contain cocaine or ecgonine". -/
  | cocaLeaves (decocainized : Bool)
  /-- (3)(D)(iii): chemically equivalent or identical to (i) or (ii). -/
  | equivalentOfCoca (decocainized : Bool)
  /-- (3)(E): "concentrate of poppy straw". -/
  | poppyStrawConcentrate (crudeExtract containsPhenanthreneAlkaloids : Bool)
  /-- An opiate named in (4), other than the two below. -/
  | opiate4
  | dihydrocodeine
  | diphenoxylate
  | flunitrazepam
  | methamphetamine
  | phenylacetone
  | methylamine
  | phencyclidine
  | gammaHydroxybutyricAcid
  | ketamine
  | phenazepam
  | u47700
  | ah7921
  | adbFubinaca
  | ambFubinaca
  | mdmbChmica
  /-- Until 2021, in (4): "Fentanyl or alpha-methylfentanyl, or any other
  derivative of Fentanyl". -/
  | fentanyl
  /-- Until 2023, in (1): alfentanil and sufentanil. -/
  | alfentanilOrSufentanil
  /-- Until 2023, named in (4): carfentanil, remifentanil and the other
  fentanyl analogues H.B. 6 struck. -/
  | fentanylAnalogue4
  | notListed
  deriving DecidableEq, Repr

/-- What § 481.102 asks about a substance. -/
structure Substance where
  base : Base
  form : Form := .itself
  /-- (1), (2): "unless specifically excepted". -/
  specificallyExcepted : Bool := false
  /-- (1), (2), (4): the existence of the isomer, ester, ether or salt "is
  possible within the specific chemical designation". -/
  possibleWithinDesignation : Bool := true
  /-- This product is listed in Penalty Group 3 (§ 481.104). -/
  listedInGroup3 : Bool := false
  /-- This product is listed in Penalty Group 4 (§ 481.105). -/
  listedInGroup4 : Bool := false
  /-- (3): a narcotic drug "listed in another group". -/
  listedInAnotherGroup : Bool := false
  /-- (7): phenylacetone and methylamine "possessed together". -/
  possessedTogether : Bool := false
  /-- (7): "with intent to manufacture methamphetamine". -/
  intentToManufactureMeth : Bool := false
  deriving DecidableEq, Repr

/-- The forms (1) reaches: "including their isomers, esters, ethers, salts, and
salts of isomers, esters, and ethers". -/
def forms1 : Form → Bool
  | .itself | .isomer _ | .ester | .ether | .salt | .saltOfIsomer _ | .saltOfEster | .saltOfEther => true
  | _ => false

/-- The forms (2) reaches: "their salts, isomers, and salts of isomers". No
esters or ethers. -/
def forms2 : Form → Bool
  | .itself | .salt | .isomer _ | .saltOfIsomer _ => true
  | _ => false

/-- The forms (4) reaches: "including their isomers, esters, ethers, salts, and
salts of isomers". Not salts of esters or ethers. -/
def forms4 : Form → Bool
  | .itself | .isomer _ | .ester | .ether | .salt | .saltOfIsomer _ => true
  | _ => false

/-- The existence condition of (1), (2) and (4) attaches to the isomer, salt and
so on, not to the named substance. -/
def formPossible (s : Substance) : Bool := s.form == .itself || s.possibleWithinDesignation

/-- (1): "the following opiates ... unless specifically excepted". -/
def para1 (s : Substance) : Bool :=
  forms1 s.form && !s.specificallyExcepted && formPossible s &&
  match s.base with
  | .opiate1 => true
  | .difenoxin => !s.listedInGroup3 && !s.listedInGroup4
  | _ => false

/-- (2): "the following opium derivatives", among them "Etorphine, except
hydrochloride salt". A hydrochloride salt of etorphine is out whether `form`
says `.salt` or is left at `.itself`.

A choice: a hydrochloride salt of an isomer of etorphine (`.saltOfIsomer`) is
one of the "salts of isomers", which the exception does not name, and stays in
(`CaseLaw.etorphineIsomerSalt`). -/
def para2 (s : Substance) : Bool :=
  forms2 s.form && !s.specificallyExcepted && formPossible s &&
  match s.base with
  | .derivative2 => true
  | .etorphine hydrochlorideSalt =>
    !(hydrochlorideSalt && (s.form == .itself || s.form == .salt))
  | _ => false

/-- (3)(A): "a salt, compound, derivative, or preparation of opium or opiate". -/
def forms3A : Form → Bool
  | .itself | .salt | .compound | .derivative | .preparation => true
  | _ => false

/-- (3)(A): "Opium and opiate not listed in Penalty Group 3 or 4 ... other than
thebaine derived butorphanol, nalmefene and its salts, naloxone and its salts,
and naltrexone and its salts, but including:" the named substances, some "not
listed in Penalty Group 3 or 4" and some "not listed in Penalty Group 3".

A choice: the names with no condition of their own (`named3A`) are included
whether or not a product containing them is listed in Group 3 or 4; (3)'s lead
still removes a narcotic drug "listed in another group", a finding of its own
(`CaseLaw.namedWithoutCondition`).

The excluded names put nothing in (3)(A). A compound or derivative of one that
is itself a derivative of an opiate is described as `opiumOrOpiate`. -/
def para3A (s : Substance) : Bool :=
  forms3A s.form &&
  match s.base with
  | .opiumOrOpiate | .codeine | .ethylmorphine => !s.listedInGroup3 && !s.listedInGroup4
  | .hydrocodone | .morphine => !s.listedInGroup3
  | .named3A => true
  | .thebaineButorphanol | .nalmefene | .naloxone | .naltrexone => false
  | _ => false

/-- (3)(B): "a salt, compound, isomer, derivative, or preparation of a substance
that is chemically equivalent or identical to a substance described by
Paragraph (A), other than the isoquinoline alkaloids of opium". A substance
described by (A) is identical to one, so its isomers come in here. -/
def para3B (s : Substance) : Bool :=
  (match s.form with
   | .salt | .compound | .isomer _ | .derivative | .preparation => true
   | _ => false) &&
  match s.base with
  | .equivalentOf3A isoquinoline => !isoquinoline
  | .opiumOrOpiate | .codeine | .ethylmorphine => !s.listedInGroup3 && !s.listedInGroup4
  | .hydrocodone | .morphine => !s.listedInGroup3
  | .named3A => true
  | _ => false

/-- (3)(C): "Opium poppy and poppy straw". -/
def para3C (s : Substance) : Bool := s.base == .opiumPoppyOrStraw && s.form == .itself

/-- (3)(D): "Cocaine, including: (i) its salts, its optical, position, and
geometric isomers, and the salts of those isomers; (ii) coca leaves and a salt,
compound, derivative, or preparation of coca leaves; and (iii) a salt,
compound, derivative, or preparation of a salt, compound, or derivative that is
chemically equivalent or identical to a substance described by Subparagraph
(i) or (ii), other than decocainized coca leaves or extractions of coca leaves
that do not contain cocaine or ecgonine".

A compound, derivative or preparation of cocaine comes in by (iii).

A choice: the "other than decocainized coca leaves" clause, printed in (iii),
also takes such leaves out of (ii); read into (iii) alone it would leave them in
by (ii). -/
def para3D (s : Substance) : Bool :=
  match s.base with
  | .cocaine =>
    match s.form with
    | .itself | .salt | .compound | .derivative | .preparation => true
    | .isomer k | .saltOfIsomer k => k != .other
    | _ => false
  | .cocaLeaves decocainized => forms3A s.form && !decocainized
  | .equivalentOfCoca decocainized => forms3A s.form && s.form != .itself && !decocainized
  | _ => false

/-- (3)(E): "concentrate of poppy straw, meaning the crude extract of poppy straw
in liquid, solid, or powder form that contains the phenanthrine alkaloids of
the opium poppy". -/
def para3E (s : Substance) : Bool :=
  s.form == .itself &&
  match s.base with
  | .poppyStrawConcentrate crude phenanthrene => crude && phenanthrene
  | _ => false

/-- (3): "the following substances, however produced, except those narcotic
drugs listed in another group". -/
def para3 (s : Substance) : Bool :=
  !s.listedInAnotherGroup && (para3A s || para3B s || para3C s || para3D s || para3E s)

/-- (4): "the following opiates". It has no "unless specifically excepted". -/
def para4 (s : Substance) : Bool :=
  forms4 s.form && formPossible s &&
  match s.base with
  | .opiate4 => true
  | .dihydrocodeine | .diphenoxylate => !s.listedInGroup3 && !s.listedInGroup4
  | _ => false

/-- (5): "Flunitrazepam". -/
def para5 (s : Substance) : Bool := s.base == .flunitrazepam && s.form == .itself

/-- (6): "Methamphetamine, including its salts, optical isomers, and salts of
optical isomers". -/
def para6 (s : Substance) : Bool :=
  s.base == .methamphetamine &&
    (s.form == .itself || s.form == .salt || s.form == .isomer .optical
      || s.form == .saltOfIsomer .optical)

/-- (7): "Phenylacetone and methylamine, if possessed together with intent to
manufacture methamphetamine". -/
def para7 (s : Substance) : Bool :=
  (s.base == .phenylacetone || s.base == .methylamine) && s.form == .itself
    && s.possessedTogether && s.intentToManufactureMeth

/-- (8): "Phencyclidine, including its salts". -/
def para8 (s : Substance) : Bool :=
  s.base == .phencyclidine && (s.form == .itself || s.form == .salt)

/-- (9): "Gamma hydroxybutyric acid ... including its salts". -/
def para9 (s : Substance) : Bool :=
  s.base == .gammaHydroxybutyricAcid && (s.form == .itself || s.form == .salt)

/-- (10): "Ketamine". -/
def para10 (s : Substance) : Bool := s.base == .ketamine && s.form == .itself

/-- (11)–(16): "Phenazepam", "U-47700", "AH-7921", "ADB-FUBINACA",
"AMB-FUBINACA" and "MDMB-CHMICA", added by H.B. 2671 for an offense committed
on or after 1 September 2017. -/
def paras11to16 (offense : Day) (s : Substance) : Bool :=
  decide (date 2017 9 1 ≤ offense) && s.form == .itself &&
  match s.base with
  | .phenazepam | .u47700 | .ah7921 | .adbFubinaca | .ambFubinaca | .mdmbChmica => true
  | _ => false

/-- Entries since struck. S.B. 768 (2021) took "Fentanyl or alpha-methylfentanyl,
or any other derivative of Fentanyl" out; H.B. 6 (2023) took out alfentanil and
sufentanil from (1) and the fentanyl analogues from (4). Each applies "only to
an offense committed on or after the effective date", and an offense with any
element before it is governed by the former law, so `offense` is the day of the
first element. -/
def struckEntries (offense : Day) (s : Substance) : Bool :=
  formPossible s &&
  match s.base with
  | .fentanyl => decide (offense < date 2021 9 1) && forms4 s.form
  | .alfentanilOrSufentanil =>
    decide (offense < date 2023 9 1) && forms1 s.form && !s.specificallyExcepted
  | .fentanylAnalogue4 => decide (offense < date 2023 9 1) && forms4 s.form
  | _ => false

/-- § 481.102: "Penalty Group 1 consists of:" (1)–(16), for an offense committed
on `offense` (1 September 2009 or later). -/
def inGroup1 (offense : Day) (s : Substance) : Bool :=
  para1 s || para2 s || para3 s || para4 s || para5 s || para6 s || para7 s || para8 s
    || para9 s || para10 s || paras11to16 offense s || struckEntries offense s

#guard inGroup1 (date 2026 1 1) { base := .cocaine }
#guard inGroup1 (date 2026 1 1) { base := .cocaine, form := .saltOfIsomer .geometric }
#guard inGroup1 (date 2026 1 1) { base := .derivative2, form := .salt }
#guard !inGroup1 (date 2026 1 1) { base := .derivative2, form := .ester }
#guard !inGroup1 (date 2026 1 1) { base := .etorphine true, form := .salt }
#guard !inGroup1 (date 2026 1 1) { base := .etorphine true }
#guard inGroup1 (date 2026 1 1) { base := .etorphine true, form := .saltOfIsomer .optical }
#guard inGroup1 (date 2026 1 1) { base := .etorphine false }
#guard inGroup1 (date 2026 1 1) { base := .etorphine false, form := .salt }
#guard inGroup1 (date 2026 1 1) { base := .codeine }
#guard !inGroup1 (date 2026 1 1) { base := .codeine, form := .compound, listedInGroup4 := true }
#guard inGroup1 (date 2026 1 1) { base := .hydrocodone, form := .salt }
#guard !inGroup1 (date 2026 1 1) { base := .naloxone, form := .salt }
#guard inGroup1 (date 2026 1 1) { base := .cocaine, form := .preparation }
#guard !inGroup1 (date 2026 1 1) { base := .cocaine, form := .isomer .other }
#guard !inGroup1 (date 2026 1 1) { base := .equivalentOf3A true, form := .compound }
#guard inGroup1 (date 2026 1 1) { base := .cocaLeaves false, form := .preparation }
#guard !inGroup1 (date 2026 1 1) { base := .cocaLeaves true }
#guard inGroup1 (date 2026 1 1) { base := .poppyStrawConcentrate true true }
#guard inGroup1 (date 2026 1 1) { base := .methamphetamine, form := .isomer .optical }
#guard !inGroup1 (date 2026 1 1) { base := .methamphetamine, form := .isomer .position }
#guard inGroup1 (date 2026 1 1) { base := .gammaHydroxybutyricAcid, form := .salt }
#guard inGroup1 (date 2017 9 1) { base := .u47700 }
#guard !inGroup1 (date 2017 8 31) { base := .u47700 }
#guard inGroup1 (date 2021 8 31) { base := .fentanyl }
#guard !inGroup1 (date 2021 9 1) { base := .fentanyl }
#guard inGroup1 (date 2023 8 31) { base := .alfentanilOrSufentanil }
#guard !inGroup1 (date 2023 9 1) { base := .fentanylAnalogue4 }

/-- **Phenylacetone or methylamine is in Group 1 only when both are possessed
together with the intent** (phenylacetone alone is in Penalty Group 2,
§ 481.103(a)(2)). -/
theorem precursor_pair_needs_both (d : Day) (s : Substance)
    (h : s.base = .phenylacetone ∨ s.base = .methylamine) :
    inGroup1 d s = (s.form == .itself && s.possessedTogether && s.intentToManufactureMeth) := by
  have beq : ∀ a b : Base, (a == b) = decide (a = b) := fun _ _ => rfl
  rcases h with h | h <;>
    simp [inGroup1, para1, para2, para3, para3A, para3B, para3C, para3D, para3E, para4, para5,
      para6, para7, para8, para9, para10, paras11to16, struckEntries, h, beq]

/-- **Codeine that is listed in Group 3 or 4 is never Group 1**, in any form. -/
theorem listed_codeine_not_group1 (d : Day) (s : Substance) (h : s.base = .codeine)
    (hl : s.listedInGroup3 = true ∨ s.listedInGroup4 = true) : inGroup1 d s = false := by
  rcases hl with hl | hl <;>
    simp [inGroup1, para1, para2, para3, para3A, para3B, para3C, para3D, para3E, para4, para5,
      para6, para7, para8, para9, para10, paras11to16, struckEntries, h, hl]

/-- **A name (3)(A) includes with no condition stays in Group 1** although a
product containing it is listed in Group 3, absent the finding that it is a
narcotic drug "listed in another group". -/
theorem named_without_condition (d : Day) :
    inGroup1 d { base := .named3A, listedInGroup3 := true } = true ∧
    inGroup1 d { base := .named3A, listedInGroup3 := true, listedInAnotherGroup := true }
      = false := by
  refine ⟨rfl, ?_⟩
  have beq : ∀ a b : Base, (a == b) = decide (a = b) := fun _ _ => rfl
  simp [inGroup1, para1, para2, para3, para4, para5, para6, para7, para8, para9, para10,
    paras11to16, struckEntries, beq]

/-- **A salt of an ester is reached by (1) and not by (4).** -/
theorem salt_of_ester_1_not_4 :
    para1 { base := .opiate1, form := .saltOfEster } = true ∧
    para4 { base := .opiate4, form := .saltOfEster } = false := by decide

/-- **No fentanyl entry is left** for an offense on or after 1 September 2023. -/
theorem no_fentanyl_after_2023 (d : Day) (h : date 2023 9 1 ≤ d) (s : Substance) :
    struckEntries d s = false := by
  have h1 : ¬ d < date 2023 9 1 := Nat.not_lt.mpr h
  have h2 : ¬ d < date 2021 9 1 :=
    Nat.not_lt.mpr (Nat.le_trans (show (date 2021 9 1).n ≤ (date 2023 9 1).n by decide) h)
  cases hs : s.base <;> simp [struckEntries, hs, h1, h2]

/-! ## § 481.124: chemicals possessed with intent to manufacture -/

/-- "Chemical precursor", § 481.002(51)(A)–(Q). -/
inductive Precursor where
  | methylamine | ethylamine | dLysergicAcid | ergotamineTartrate | diethylMalonate
  | malonicAcid | ethylMalonate | barbituricAcid | piperidine | nAcetylanthranilicAcid
  | pyrrolidine | phenylaceticAcid | anthranilicAcid | ephedrine | pseudoephedrine
  | norpseudoephedrine | phenylpropanolamine
  deriving DecidableEq, Repr

/-- What § 481.124 asks about a substance said to be anhydrous ammonia. -/
structure Ammonia where
  /-- The container or receptacle is "designed and manufactured to lawfully hold
  or transport anhydrous ammonia". (b)(1), (c). -/
  containerDesigned : Bool
  /-- (c)(2)(A): "a properly administered field test". -/
  fieldTestProperlyAdministered : Bool := false
  /-- (c)(2)(A): "using a testing device or instrument designed and manufactured
  for that purpose". -/
  fieldTestDeviceForThatPurpose : Bool := false
  fieldTestPositive : Bool := false
  /-- (c)(2)(B): "a laboratory test of a water solution of the substance
  produces a positive result for ammonia". -/
  labTestPositive : Bool := false
  /-- The factfinder's finding, with or without (c), that the substance is
  anhydrous ammonia. -/
  foundAmmonia : Bool := false
  deriving DecidableEq, Repr

/-- (c): "a substance is presumed to be anhydrous ammonia if" (1) its container
is designed for it, or (2) it is not and either test is positive. Like (b), the
presumption permits the finding and does not require it (Penal Code
§ 2.05(a)(2)(B), applied by § 1.03(b)), so it does not set `foundAmmonia`. -/
def presumedAmmonia (a : Ammonia) : Bool :=
  a.containerDesigned
    || (a.fieldTestProperlyAdministered && a.fieldTestDeviceForThatPurpose && a.fieldTestPositive)
    || a.labTestPositive

#guard presumedAmmonia { containerDesigned := true }
#guard !presumedAmmonia { containerDesigned := false, fieldTestPositive := true }
#guard presumedAmmonia { containerDesigned := false, labTestPositive := true }

/-- What a person is said to possess or transport, as (a) sorts it. -/
inductive Chemical where
  /-- (a)(1). -/
  | anhydrousAmmonia (a : Ammonia)
  /-- (a)(2): "an immediate precursor" (designated by rule, § 481.002(22)). -/
  | immediatePrecursor
  /-- (a)(3): "a chemical precursor". `exempted`: (f), "exempted by the director
  under Section 481.077(b)(2)". -/
  | chemicalPrecursor (which : Precursor) (exempted : Bool)
  /-- (a)(3): "an additional chemical substance named as a precursor by the
  director under Section 481.077(b)(1)". -/
  | namedByDirector (exempted : Bool)
  | other
  deriving DecidableEq, Repr

/-- (a)(1)–(3), less (f): "This section does not apply to a chemical precursor
exempted by the director". -/
def coveredChemical : Chemical → Bool
  | .anhydrousAmmonia a => a.foundAmmonia
  | .immediatePrecursor => true
  | .chemicalPrecursor _ exempted => !exempted
  | .namedByDirector exempted => !exempted
  | .other => false

/-- (a): "A person commits an offense if, with intent to unlawfully manufacture a
controlled substance, the person possesses or transports" a covered chemical.
`intentFound` is the factfinder's finding, with or without (b). -/
def offense124 (c : Chemical) (possessesOrTransports intentFound : Bool) : Bool :=
  intentFound && possessesOrTransports && coveredChemical c

#guard offense124 (.chemicalPrecursor .ephedrine false) true true
#guard offense124 (.anhydrousAmmonia { containerDesigned := true, foundAmmonia := true }) true true
#guard !offense124 (.anhydrousAmmonia { containerDesigned := true }) true true
#guard !offense124 (.chemicalPrecursor .ephedrine true) true true
#guard !offense124 .immediatePrecursor true false

/-! ### § 481.124(b): the presumption of intent to make methamphetamine -/

/-- (b)(3)(B)(i)–(v): "categories of substances commonly used in the
manufacture of methamphetamine". -/
inductive Category where
  /-- (i) "lithium or sodium metal or red phosphorus, iodine, or iodine crystals". -/
  | metalsPhosphorusIodine
  /-- (ii) "lye, sulfuric acid, hydrochloric acid, or muriatic acid". -/
  | lyeOrAcid
  /-- (iii) "an organic solvent, including ethyl ether, alcohol, or acetone". -/
  | organicSolvent
  /-- (iv) "a petroleum distillate, including naphtha, paint thinner, or
  charcoal lighter fluid". -/
  | petroleumDistillate
  /-- (v) "aquarium, rock, or table salt". -/
  | salt
  deriving DecidableEq, Repr

def Category.all : List Category :=
  [.metalsPhosphorusIodine, .lyeOrAcid, .organicSolvent, .petroleumDistillate, .salt]

/-- (b)(3)(C): "(i) an item of equipment subject to regulation under Section
481.080, if the person is not a registrant; or (ii) glassware, a plastic or
metal container, tubing, a hose, or other item specially designed, assembled,
or adapted for use in the manufacture, processing, analyzing, storing, or
concealing of methamphetamine". -/
inductive Item where
  | regulatedEquipment
  /-- Glassware, a container, tubing, a hose or another item. -/
  | other (speciallyAdaptedForMeth : Bool)
  deriving DecidableEq, Repr

/-- What is found "in one container, vehicle, or building". (b)(1) and (2) do
not ask for one place, but what they name is found somewhere too. -/
structure Place where
  ammonia : List Ammonia := []
  /-- (b)(2): "lithium metal removed from a battery". -/
  lithiumFromBattery : Bool := false
  /-- (b)(2): "immersed in kerosene, mineral spirits, or similar liquid that
  prevents or retards hydration". -/
  lithiumImmersed : Bool := false
  phenylaceticAcid : Bool := false
  /-- Of a product containing ephedrine or pseudoephedrine: its weight in
  milligrams, -/
  productMg : Nat := 0
  /-- the containers packaged for retail sale, -/
  retailContainers : Nat := 0
  /-- and the tablets or capsules. -/
  tabletsOrCapsules : Nat := 0
  categories : List Category := []
  items : List Item := []
  deriving Repr

/-- (b)(1): "anhydrous ammonia in a container or receptacle that is not designed
and manufactured to lawfully hold or transport anhydrous ammonia". -/
def b1 (p : Place) : Bool := p.ammonia.any fun a => a.foundAmmonia && !a.containerDesigned

/-- (b)(2). -/
def b2 (p : Place) : Bool := p.lithiumFromBattery && p.lithiumImmersed

/-- (b)(3): "phenylacetic acid, or more than nine grams, three containers
packaged for retail sale, or 300 tablets or capsules of a product containing
ephedrine or pseudoephedrine".

A choice: "more than" governs all three amounts, so exactly nine grams, three
containers or 300 tablets do not suffice. -/
def b3Lead (p : Place) : Bool :=
  p.phenylaceticAcid || 9000 < p.productMg || 3 < p.retailContainers || 300 < p.tabletsOrCapsules

/-- (b)(3)(B): "at least three of the following categories". -/
def b3B (p : Place) : Bool := 3 ≤ (Category.all.filter fun c => p.categories.contains c).length

/-- Whether an item is one of (C)(i) or (ii).

A choice: "specially designed, assembled, or adapted for use in ...
methamphetamine" reaches glassware, containers, tubing and hoses, not only
"other item". -/
def qualifies (registrant : Bool) : Item → Bool
  | .regulatedEquipment => !registrant
  | .other adapted => adapted

/-- (b)(3)(C): "at least three of the following items".

A choice: three objects are counted. There are only two romanettes, so three
kinds of item could never be found. -/
def b3C (registrant : Bool) (p : Place) : Bool := 3 ≤ (p.items.filter (qualifies registrant)).length

/-- (b)(3): the lead, "and: (A) anhydrous ammonia; (B) ...; or (C) ...", all in
one place. -/
def b3 (registrant : Bool) (p : Place) : Bool :=
  b3Lead p && (p.ammonia.any (·.foundAmmonia) || b3B p || b3C registrant p)

/-- (b): "an intent to unlawfully manufacture the controlled substance
methamphetamine is presumed if the actor possesses or transports" (1), (2) or
(3). The presumption is only of intent to make methamphetamine. It permits and
does not require the finding (Penal Code § 2.05(a)(2)(B), applied by
§ 1.03(b)), so it does not set `offense124`'s `intentFound`. -/
def presumptionArises (methamphetamine registrant : Bool) (places : List Place) : Bool :=
  methamphetamine && places.any fun p => b1 p || b2 p || b3 registrant p

def leakyTank : Ammonia :=
  { containerDesigned := false, labTestPositive := true, foundAmmonia := true }

def fullTank : Ammonia := { containerDesigned := true, foundAmmonia := true }

#guard presumptionArises true false [{ ammonia := [leakyTank] }]
#guard !presumptionArises false false [{ ammonia := [leakyTank] }]
#guard presumptionArises true false [{ lithiumFromBattery := true, lithiumImmersed := true }]
#guard !presumptionArises true false
  [{ productMg := 9000, retailContainers := 3, tabletsOrCapsules := 300,
     categories := [.lyeOrAcid, .salt, .organicSolvent] }]
#guard presumptionArises true false
  [{ productMg := 9001, categories := [.lyeOrAcid, .salt, .organicSolvent] }]
-- two of one category count once
#guard !presumptionArises true false
  [{ phenylaceticAcid := true, categories := [.salt, .salt, .lyeOrAcid] }]
#guard presumptionArises true false
  [{ phenylaceticAcid := true, items := [.regulatedEquipment, .other true, .other true] }]
#guard !presumptionArises true true
  [{ phenylaceticAcid := true, items := [.regulatedEquipment, .other true, .other true] }]

/-- **A designed tank never raises (b)(1)**, though (c)(1) presumes that what is
in it is anhydrous ammonia. -/
theorem designed_container (a : Ammonia) (h : a.containerDesigned = true) :
    presumedAmmonia a = true ∧ b1 { ammonia := [a] } = false := by
  simp [presumedAmmonia, b1, h]

/-- **(b) never presumes intent to make anything but methamphetamine.** -/
theorem presumption_only_meth (r : Bool) (ps : List Place) : presumptionArises false r ps = false := by
  simp [presumptionArises]

/-- **"In one container, vehicle, or building"**: the ephedrine in one place and
the ammonia, in its proper tank, in another raise nothing. -/
theorem split_places :
    presumptionArises true false
      [{ productMg := 10_000 }, { ammonia := [fullTank] }] = false ∧
    presumptionArises true false [{ productMg := 10_000, ammonia := [fullTank] }] = true := by
  decide

/-- **(c) permits and does not decide**: a designed tank raises the presumption,
but with no finding that it holds ammonia there is no offense under (a)(1) and
nothing for (b)(3)(A). -/
theorem ammonia_presumption_not_conclusive :
    presumedAmmonia { containerDesigned := true } = true ∧
    offense124 (.anhydrousAmmonia { containerDesigned := true }) true true = false ∧
    presumptionArises true false
      [{ productMg := 10_000, ammonia := [{ containerDesigned := true }] }] = false := by decide

/-! ### § 481.124(d)–(e): grade and charge -/

/-- The penalty groups. -/
inductive PenaltyGroup where
  | pg1 | pg1A | pg1B | pg2 | pg2A | pg3 | pg4
  deriving DecidableEq, Repr

/-- Where the substance to be manufactured is listed. -/
inductive Listing where
  | group (g : PenaltyGroup)
  /-- (d)(4): "listed in a schedule by an action of the commissioner under this
  chapter but not listed in a penalty group". -/
  | commissionerScheduleOnly
  | unlisted
  deriving DecidableEq, Repr

/-- (d)(1)–(4). Group 1-B was added to (d)(1) by S.B. 768 for an offense on or
after 1 September 2021. No subdivision names Penalty Group 2-A. -/
def grade124 (offense : Day) : Listing → Option Grade
  | .group .pg1 | .group .pg1A => some .second
  | .group .pg1B => if date 2021 9 1 ≤ offense then some .second else none
  | .group .pg2 => some .third
  | .group .pg3 | .group .pg4 => some .stateJail
  | .commissionerScheduleOnly => some .classA
  | .group .pg2A | .unlisted => none

#guard grade124 (date 2026 1 1) (.group .pg1) == some .second
#guard grade124 (date 2026 1 1) (.group .pg4) == some .stateJail
#guard grade124 (date 2026 1 1) .commissionerScheduleOnly == some .classA

/-- **Making a Penalty Group 2-A substance has no grade under (d)**: it is in a
penalty group, so (d)(4) does not reach it, and (d)(1)–(3) do not name it. -/
theorem pg2A_has_no_grade (d : Day) : grade124 d (.group .pg2A) = none := rfl

/-- Which sections the actor is prosecuted under. -/
inductive Charge where
  | thisSection | otherSection | both
  deriving DecidableEq, Repr

/-- (e): "If conduct constituting an offense under this section also constitutes
an offense under another section of this code, the actor may be prosecuted
under either section or under both sections." -/
def mayCharge (alsoOtherOffense : Bool) : Charge → Bool
  | .thisSection => true
  | .otherSection | .both => alsoOtherOffense

#guard mayCharge true .both && !mayCharge false .otherSection

/-! ## § 481.129: fraud -/

/-- The schedules of controlled substances. -/
inductive Schedule where
  | I | II | III | IV | V
  deriving DecidableEq, Repr

def Schedule.isIorII : Schedule → Bool
  | .I | .II => true
  | _ => false

/-- (a)(2): the registration number "is fictitious, revoked, suspended, or issued
to another person". -/
inductive NumberDefect where
  | fictitious | revoked | suspended | issuedToAnother
  deriving DecidableEq, Repr

/-- (a)(3): "a forged or fictitious signature". -/
inductive Signature where
  | genuine | forged | fictitious
  deriving DecidableEq, Repr

/-- (a)(5): "possesses, obtains, or attempts to possess or obtain". -/
inductive Getting where
  | possesses | obtains | attemptsToPossess | attemptsToObtain
  deriving DecidableEq, Repr

/-- (a)(5)(A)–(D). -/
inductive Means where
  /-- (A) "by misrepresentation, fraud, forgery, deception, or subterfuge". -/
  | misrepresentation | fraud | forgery | deception | subterfuge
  /-- (B) "through use of a fraudulent prescription form". -/
  | fraudulentForm
  /-- (C) "a fraudulent oral or telephonically communicated prescription". -/
  | fraudulentOral
  /-- (D) "through the use of a fraudulent electronic prescription". -/
  | fraudulentElectronic
  /-- None of these. -/
  | lawful
  deriving DecidableEq, Repr

/-- The six kinds of conduct in (a). The substance's schedule is separate. -/
inductive FraudAct where
  /-- (a)(1). `authorizedFederally`: "as authorized under the federal Controlled
  Substances Act". `underOrderForm`: the exception before 1 September 2016,
  "under an order form as required by Section 481.069". -/
  | distributes (asRegistrantOrDispenser authorizedFederally underOrderForm : Bool)
  /-- (a)(2). `inPractice`: "in the course of manufacturing, prescribing, or
  distributing a controlled substance". -/
  | usesRegistrationNumber (inPractice : Bool) (defect : Option NumberDefect)
  /-- (a)(3): "issues a prescription bearing" the signature. -/
  | issuesPrescription (signature : Signature)
  /-- (a)(4): "uses a prescription issued to another person to prescribe" a
  substance. -/
  | usesAnothersPrescription (toPrescribe : Bool)
  /-- (a)(5). -/
  | gets (how : Getting) (means : Means)
  /-- (a)(6): "furnishes false or fraudulent material information in or omits
  material information from" a document "required to be kept or filed under this
  chapter". -/
  | information (furnishesFalseMaterial omitsMaterial requiredDocument : Bool)
  deriving DecidableEq, Repr

/-- (a)(1): "distributes as a registrant or dispenser a controlled substance
listed in Schedule I or II, unless ...". The federal-authority exception is
S.B. 195's, in force from 1 September 2016. (The same act changed (a)(2)'s
"registration number" to name the Federal Drug Enforcement Administration's;
that difference is not dated here.) -/
def a1 (offense : Day) (s : Schedule) (registrant federal orderForm : Bool) : Bool :=
  registrant && s.isIorII &&
    !(if date 2016 9 1 ≤ offense then federal else orderForm)

/-- (a)(5): "(A) by ...; (B) ...; (C) ...; or (D) through the use of a
fraudulent electronic prescription". (D) dates from 1 September 2019. -/
def a5Means (offense : Day) : Means → Bool
  | .misrepresentation | .fraud | .forgery | .deception | .subterfuge
  | .fraudulentForm | .fraudulentOral => true
  | .fraudulentElectronic => decide (date 2019 9 1 ≤ offense)
  | .lawful => false

/-- (a): "A person commits an offense if the person knowingly" does one of
(1)–(6). -/
def fraudA (offense : Day) (mental : Culpability) (s : Schedule) (act : FraudAct) : Bool :=
  mental.proves .knowing &&
  match act with
  | .distributes registrant federal orderForm => a1 offense s registrant federal orderForm
  | .usesRegistrationNumber inPractice defect => inPractice && defect.isSome
  | .issuesPrescription signature => signature != .genuine
  | .usesAnothersPrescription toPrescribe => toPrescribe && s == .II
  | .gets _ means => a5Means offense means
  | .information falseInfo omits required => (falseInfo || omits) && required

#guard fraudA (date 2026 1 1) .knowing .II (.distributes true false false)
#guard !fraudA (date 2026 1 1) .knowing .II (.distributes true true false)
#guard !fraudA (date 2026 1 1) .knowing .III (.distributes true false false)
#guard !fraudA (date 2016 8 31) .knowing .II (.distributes true false true)
#guard fraudA (date 2026 1 1) .intentional .III (.usesRegistrationNumber true (some .revoked))
#guard !fraudA (date 2026 1 1) .reckless .III (.issuesPrescription .forged)
#guard !fraudA (date 2026 1 1) .knowing .III (.usesAnothersPrescription true)
#guard fraudA (date 2026 1 1) .knowing .IV (.gets .attemptsToObtain .deception)
#guard !fraudA (date 2019 8 31) .knowing .IV (.gets .obtains .fraudulentElectronic)
#guard fraudA (date 2026 1 1) .knowing .V (.information false true true)
#guard !fraudA (date 2026 1 1) .knowing .V (.information true true false)

/-- (a-1): "by misrepresentation, fraud, forgery, deception, subterfuge, or
concealment of a material fact". -/
inductive DoctorMeans where
  | misrepresentation | fraud | forgery | deception | subterfuge
  /-- `existingPrescription`: "whether the person has an existing prescription
  for a controlled substance issued for the same period of time by another
  practitioner". `otherwiseMaterial`: material for another reason. -/
  | concealment (existingPrescription otherwiseMaterial : Bool)
  | lawful
  deriving DecidableEq, Repr

/-- What (a-1) asks about one visit. -/
structure Visit where
  /-- Intent to obtain a substance "or combination of controlled substances that
  is not medically necessary for the person". -/
  intendsUnnecessarySubstance : Bool := false
  /-- Intent to obtain "an amount ... that is not medically necessary for the
  person". -/
  intendsUnnecessaryAmount : Bool := false
  /-- "from a practitioner". -/
  fromPractitioner : Bool := true
  /-- "obtains or attempts to obtain ... a controlled substance or a
  prescription for a controlled substance". -/
  obtainsOrAttempts : Bool := true
  means : DoctorMeans := .lawful
  deriving DecidableEq, Repr

/-- (a-1). The subsection was added for an offense committed on or after
1 September 2011 (S.B. 158). It asks for intent, not "knowingly". -/
def fraudA1 (offense : Day) (v : Visit) : Bool :=
  decide (date 2011 9 1 ≤ offense) &&
  (v.intendsUnnecessarySubstance || v.intendsUnnecessaryAmount) &&
  v.fromPractitioner && v.obtainsOrAttempts &&
  match v.means with
  | .misrepresentation | .fraud | .forgery | .deception | .subterfuge => true
  | .concealment existing material => existing || material
  | .lawful => false

def doctorShopper : Visit :=
  { intendsUnnecessaryAmount := true, means := .concealment true false }

#guard fraudA1 (date 2026 1 1) doctorShopper
#guard !fraudA1 (date 2011 8 31) doctorShopper
#guard !fraudA1 (date 2026 1 1) { doctorShopper with intendsUnnecessaryAmount := false }
#guard !fraudA1 (date 2026 1 1) { doctorShopper with fromPractitioner := false }

/-- **Concealment is in (a-1) and not in (a)(5).** A concealed prescription that
is none of (a)(5)(A)–(D) is an offense under (a-1) only. -/
theorem concealment_only_a1 :
    fraudA1 (date 2026 1 1) doctorShopper = true ∧
    fraudA (date 2026 1 1) .knowing .II (.gets .obtains .lawful) = false := by decide

/-! ### § 481.129(b): counterfeit substances -/

inductive CounterfeitAct where
  /-- (b)(1): "makes, distributes, or possesses" a die or other thing "designed
  to print, imprint, or reproduce" another's mark "so as to make the controlled
  substance a counterfeit substance". -/
  | device (makesDistributesOrPossesses designedForAnothersMark toMakeCounterfeit : Bool)
  /-- (b)(2): "manufactures, delivers, or possesses with intent to deliver a
  counterfeit substance". -/
  | substance (manufactures delivers possessesWithIntent : Bool)
  deriving DecidableEq, Repr

/-- (b): "knowingly or intentionally". -/
def counterfeitB (mental : Culpability) : CounterfeitAct → Bool
  | .device acts designed toMake => mental.proves .knowing && acts && designed && toMake
  | .substance m d p => mental.proves .knowing && (m || d || p)

#guard counterfeitB .knowing (.device true true true)
#guard !counterfeitB .knowing (.device true true false)
#guard counterfeitB .intentional (.substance false true false)
#guard !counterfeitB .reckless (.substance false true false)

/-! ### § 481.129(c): prescriptions and prescription forms -/

/-- "a prescription form" or "a prescription for a controlled substance" in a
schedule. -/
inductive Paper where
  | form
  | prescription (schedule : Schedule)
  deriving DecidableEq, Repr

/-- (c)(1): "delivers a prescription or a prescription form for other than a
valid medical purpose in the course of professional practice". -/
def deliversC1 (mental : Culpability) (validMedicalPurpose professionalPractice : Bool) : Bool :=
  mental.proves .knowing && !(validMedicalPurpose && professionalPractice)

/-- (c)(2)(A)–(E): how the paper is possessed. -/
inductive Possessed where
  /-- (A) "during the manufacturing or distribution process". -/
  | inManufactureOrDistribution
  /-- (B) "by a practitioner, practitioner's agent, or an institutional
  practitioner for a valid medical purpose during the course of professional
  practice". -/
  | byPractitioner (validMedicalPurpose professionalPractice : Bool)
  /-- (C) "by a pharmacist or agent of a pharmacy during the professional
  practice of pharmacy". -/
  | byPharmacy (professionalPracticeOfPharmacy : Bool)
  /-- (D) "under a practitioner's order made by the practitioner for a valid
  medical purpose in the course of professional practice". -/
  | underOrder (validMedicalPurpose professionalPractice : Bool)
  /-- (E) "by an officer or investigator authorized to enforce this chapter
  within the scope of the officer's or investigator's official duties". -/
  | byOfficer (withinScope : Bool)
  | otherwise
  deriving DecidableEq, Repr

/-- (c)(2)(A)–(E) as exceptions. -/
def excepted : Possessed → Bool
  | .inManufactureOrDistribution => true
  | .byPractitioner v p => v && p
  | .byPharmacy p => p
  | .underOrder v p => v && p
  | .byOfficer s => s
  | .otherwise => false

/-- (c)(2): "possesses a prescription for a controlled substance or a
prescription form unless" it is possessed as (A)–(E) describe. -/
def possessesC2 (mental : Culpability) (how : Possessed) : Bool :=
  mental.proves .knowing && !excepted how

#guard deliversC1 .knowing false true && deliversC1 .knowing true false
#guard !deliversC1 .knowing true true
#guard possessesC2 .knowing .otherwise && !possessesC2 .knowing (.underOrder true true)
#guard possessesC2 .knowing (.byPractitioner false true) && !possessesC2 .knowing (.byOfficer true)

/-! ### § 481.129(d)–(g): grades -/

/-- (d): the grade of an offense under (a), by the schedule of "the controlled
substance that is the subject of the offense". -/
def gradeD : Schedule → Grade
  | .I | .II => .second
  | .III | .IV => .third
  | .V => .classA

/-- (d-1)(1)–(3): every grade whose "if any controlled substance" condition is
met by the substances that are the subject of the offense. -/
def gradesD1 (ss : List Schedule) : List Grade :=
  (if ss.any Schedule.isIorII then [Grade.second] else []) ++
  (if ss.any (fun s => s == .III || s == .IV) then [Grade.third] else []) ++
  (if ss.any (· == .V) then [Grade.classA] else [])

/-- (d-1), taking one grade.

A choice: with substances in more than one band, the highest. -/
def gradeD1 (ss : List Schedule) : Option Grade := (gradesD1 ss).head?

/-- (e): "An offense under Subsection (b) is a Class A misdemeanor." -/
def gradeE : Grade := .classA

/-- (f): an offense under (c)(1). No subdivision names a Schedule I
prescription. -/
def gradeF : Paper → Option Grade
  | .form | .prescription .II => some .second
  | .prescription .III | .prescription .IV | .prescription .V => some .third
  | .prescription .I => none

/-- (g): an offense under (c)(2). -/
def gradeG : Paper → Option Grade
  | .form | .prescription .II | .prescription .III => some .stateJail
  | .prescription .IV | .prescription .V => some .classB
  | .prescription .I => none

#guard gradeD .II == .second && gradeD .IV == .third && gradeD .V == .classA
#guard gradeD1 [.V, .III] == some .third
#guard gradeF (.prescription .III) == some .third && gradeG (.prescription .III) == some .stateJail
#guard gradeF .form == some .second && gradeG .form == some .stateJail
#guard gradeG (.prescription .IV) == some .classB

/-- **(d-1) names two grades** when the substances fall in two bands. -/
theorem d1_two_grades : gradesD1 [.II, .V] = [.second, .classA] := by decide

/-- (d-1) on one substance agrees with (d). -/
theorem d1_single (s : Schedule) : gradeD1 [s] = some (gradeD s) := by cases s <;> decide

/-- **Delivering a paper is always graded above merely possessing it.** -/
theorem delivery_above_possession (p : Paper) (f g : Grade) (hf : gradeF p = some f)
    (hg : gradeG p = some g) : g.rank < f.rank := by
  rcases p with _ | (_ | _ | _ | _ | _) <;> simp [gradeF, gradeG] at hf hg <;>
    subst hf <;> subst hg <;> decide

/-- **(f) and (g) grade every paper but a Schedule I prescription.** -/
theorem only_schedule_I_ungraded (p : Paper) :
    (gradeF p = none ↔ p = .prescription .I) ∧ (gradeG p = none ↔ p = .prescription .I) := by
  rcases p with _ | (_ | _ | _ | _ | _) <;> simp [gradeF, gradeG]

/-! ## § 574.035: extended inpatient mental health services -/

/-- The criteria of (a)(2)(A), (B) and (C), the same three as § 574.034's. -/
abbrev Criterion := Commitment.Criterion

/-- One unbroken period of inpatient mental health services. -/
structure Spell where
  first : Day
  last : Day
  /-- "court-ordered". -/
  courtOrdered : Bool := true
  /-- "under this subtitle or under Chapter 46B, Code of Criminal Procedure". -/
  underSubtitleOr46B : Bool := true

/-- Who made the findings. -/
inductive Finder where
  | jury | judge
  deriving DecidableEq, Repr

/-- What § 574.035 asks. The criteria are as found "from clear and convincing
evidence". -/
structure Proof where
  finder : Finder := .jury
  /-- "if the right to a jury is waived". -/
  juryWaived : Bool := false
  clearAndConvincing : Bool := true
  /-- The day of the hearing. -/
  hearing : Day
  /-- (a)(1). -/
  mentalIllness : Bool := true
  /-- (a)(2)(A). -/
  harmToSelf : Bool := false
  /-- (a)(2)(B). -/
  harmToOthers : Bool := false
  /-- (a)(2)(C)(i): "suffering severe and abnormal mental, emotional, or
  physical distress". -/
  severeDistress : Bool := false
  /-- (C)(ii): "experiencing substantial mental or physical deterioration of the
  proposed patient's ability to function independently". -/
  deteriorating : Bool := false
  /-- (C)(ii): "inability ... to provide for the proposed patient's basic
  needs". -/
  cannotProvideBasicNeeds : Bool := false
  /-- (C)(ii): that inability is "for reasons of indigence". -/
  becauseOfIndigence : Bool := false
  /-- (C)(iii): "unable to make a rational and informed decision as to whether
  or not to submit to treatment". -/
  cannotDecide : Bool := false
  /-- Text of 1–16 September 2025 only, (C)(iv): "evidencing an inability to
  recognize symptoms or appreciate the risks and benefits of treatment". -/
  cannotRecognize : Bool := false
  /-- Text of 1–16 September 2025 only, (D): without the order "is likely to
  suffer serious risk of harm or to inflict serious harm on another person". -/
  seriousRiskWithoutOrder : Bool := false
  /-- (a)(3): how many days the condition "is expected to continue". -/
  expectedDays : Nat := 0
  /-- (a)(4). -/
  spells : List Spell := []
  /-- (d): "already been subject to an order for extended mental health
  services". -/
  priorExtendedOrder : Bool := false
  /-- (e): "expert testimony". -/
  expertTestimony : Bool := false
  /-- § 574.031(d-2): the testimony heard "must include competent medical or
  psychiatric testimony". -/
  medicalTestimony : Bool := false
  /-- (e): "a recent overt act or a continuing pattern of behavior that tends to
  confirm" the likelihood of serious harm, -/
  conductConfirmsHarm : Bool := false
  /-- the distress and deterioration, -/
  conductConfirmsDeterioration : Bool := false
  /-- or (1–16 September 2025) the inability to recognize symptoms. -/
  conductConfirmsInability : Bool := false
  /-- (i): charged "with a criminal offense that involves an act, attempt, or
  threat of serious bodily injury to another person". -/
  chargedWithViolentOffense : Bool := false

/-- S.B. 1164 § 14 and H.B. 16 § 11B.04, in the same words: Chapter 574 as
amended "applies only to an application or proceeding for court-ordered mental
health services submitted or that occurs on or after the effective date of this
Act". `application` is the day it was submitted. -/
def actReaches (effective application hearing : Day) : Bool :=
  decide (effective ≤ application) || decide (effective ≤ hearing)

/-- The days of hearing, 1 through 16 September 2025, for which S.B. 1164's text
of § 574.035(a) and (e) is taken: it took effect 1 September 2025, and H.B. 16
restored the earlier words from 17 September 2025.

A choice: the version goes by the day of the hearing. An application submitted
from 1 through 16 September and heard on or after the 17th is reached by S.B.
1164 as an application "submitted" and by H.B. 16 as a proceeding that "occurs"
(`both_acts_reach`); the later act's text is applied
(`CaseLaw.septemberApplications`). -/
def sb1164Window (hearing : Day) : Bool :=
  decide (date 2025 9 1 ≤ hearing) && decide (hearing < date 2025 9 17)

#guard !sb1164Window (date 2025 8 31) && sb1164Window (date 2025 9 1)
#guard sb1164Window (date 2025 9 16) && !sb1164Window (date 2025 9 17)

/-- **Both acts reach an application submitted in the window and heard after
it**: S.B. 1164 the application itself as "submitted" (and the later hearing
too), H.B. 16 only the hearing, as a proceeding that "occurs". -/
theorem both_acts_reach :
    actReaches (date 2025 9 1) (date 2025 9 10) (date 2025 9 20) = true ∧
    actReaches (date 2025 9 17) (date 2025 9 10) (date 2025 9 20) = true := by decide

/-- **An application submitted by the day of its hearing** is reached by an act
exactly when the hearing is: the "submitted" limb brings in no act that the
"occurs" limb leaves out. It matters only to which of two acts governs
(`CaseLaw.septemberApplications`). -/
theorem reach_goes_by_hearing (effective application hearing : Day)
    (h : application ≤ hearing) :
    actReaches effective application hearing = decide (effective ≤ hearing) := by
  unfold actReaches
  by_cases ha : effective ≤ application
  · have hh : effective ≤ hearing := Nat.le_trans ha h
    simp [ha, hh]
  · simp [ha]

/-- "The judge ... only if the jury, or the judge if the right to a jury is
waived, finds". -/
def properFinder (p : Proof) : Bool := p.finder == .jury || p.juryWaived

/-- (a)(2)(C)(ii). -/
def functionalDeterioration (p : Proof) : Bool :=
  p.deteriorating && p.cannotProvideBasicNeeds && !p.becauseOfIndigence

/-- (a)(2): "as a result of that mental illness". In the text of 1–16 September
2025, (C)(iii) has the alternative (iv), and (D) is also required.

A choice, for that window: "(A) ...; (B) ...; (C) ...; and (D)" is read as one
of (A), (B) or (C), and also (D); and in (C), as (i), (ii), and either (iii) or
(iv). -/
def a2 (p : Proof) (c : Criterion) : Bool :=
  (match c with
   | .harmToSelf => p.harmToSelf
   | .harmToOthers => p.harmToOthers
   | .deterioration =>
     p.severeDistress && functionalDeterioration p &&
       (p.cannotDecide || (sb1164Window p.hearing && p.cannotRecognize))) &&
  (!sb1164Window p.hearing || p.seriousRiskWithoutOrder)

/-- (a)(3): "expected to continue for more than 90 days". -/
def a3 (p : Proof) : Bool := 90 < p.expectedDays

/-- The days of a spell within the 12 months before the hearing: from the same
date a year earlier through the day before the hearing. -/
def daysInLookback (hearing : Day) (s : Spell) : Nat :=
  min (s.last.n + 1) hearing.n - max s.first.n (minusYears hearing 1).n

/-- (a)(4): "received court-ordered inpatient mental health services ... for at
least 60 consecutive days during the preceding 12 months".

A choice: the 12 months end at the hearing, and the 60 consecutive days must
all fall within them; both ends of a spell count. -/
def a4 (p : Proof) : Bool :=
  p.spells.any fun s =>
    s.courtOrdered && s.underSubtitleOr46B && 60 ≤ daysInLookback p.hearing s

/-- (d): "not required to make the finding under Subsection (a)(4) if the
proposed patient has already been subject to an order for extended mental
health services". -/
def a4OrD (p : Proof) : Bool := p.priorExtendedOrder || a4 p

/-- (e), with § 574.031(d-2). The conduct may confirm (1) "the likelihood of
serious harm" or (2) the "distress and the deterioration", whichever criterion
is found. In the text of 1–16 September 2025 it must confirm both of those, or
"the proposed patient's inability to recognize symptoms". -/
def evidenceSuffices (p : Proof) : Bool :=
  p.expertTestimony && p.medicalTestimony &&
  if sb1164Window p.hearing then
    (p.conductConfirmsHarm && p.conductConfirmsDeterioration) || p.conductConfirmsInability
  else p.conductConfirmsHarm || p.conductConfirmsDeterioration

/-- (a), (d), (e) and (i): may the judge order extended inpatient services on
criterion `c`? -/
def mayOrder (p : Proof) (c : Criterion) : Bool :=
  properFinder p && p.clearAndConvincing && p.mentalIllness && a2 p c && a3 p && a4OrD p
    && evidenceSuffices p && !p.chargedWithViolentOffense

/-- (c): the finding "must specify which criterion listed in Subsection (a)(2)
forms the basis for the decision". -/
def validFinding (p : Proof) (specified : List Criterion) : Bool :=
  !specified.isEmpty && specified.all (mayOrder p)

/-- (h): "a period of treatment not to exceed 12 months". -/
def lawfulPeriod (start ending : Day) : Bool := ending ≤ plusMonths start 12

/-- § 574.066(f): a court may renew only on the findings of § 574.035(a)(1),
(2) and (3); (a)(4) is not asked. The renewed order, too, runs "not more than
12 months". -/
def renewalFindings (p : Proof) (c : Criterion) : Bool := p.mentalIllness && a2 p c && a3 p

def standing : Proof :=
  { hearing := date 2026 6 1, harmToOthers := true, expectedDays := 91,
    spells := [{ first := date 2026 3 1, last := date 2026 4 29 }],
    expertTestimony := true, medicalTestimony := true, conductConfirmsHarm := true }

#guard mayOrder standing .harmToOthers
#guard !mayOrder standing .harmToSelf
#guard !mayOrder { standing with expectedDays := 90 } .harmToOthers
#guard !mayOrder { standing with spells := [⟨date 2026 3 1, date 2026 4 28, true, true⟩] } .harmToOthers
#guard !mayOrder { standing with finder := .judge } .harmToOthers
#guard mayOrder { standing with finder := .judge, juryWaived := true } .harmToOthers
#guard !mayOrder { standing with expertTestimony := false } .harmToOthers
#guard !mayOrder { standing with chargedWithViolentOffense := true } .harmToOthers
#guard validFinding standing [.harmToOthers] && !validFinding standing []
#guard mayOrder { standing with
  harmToOthers := false, severeDistress := true, deteriorating := true,
  cannotProvideBasicNeeds := true, cannotDecide := true } .deterioration
#guard !mayOrder { standing with
  severeDistress := true, deteriorating := true, cannotProvideBasicNeeds := true,
  becauseOfIndigence := true, cannotDecide := true } .deterioration
#guard lawfulPeriod (date 2026 1 15) (date 2027 1 15) && !lawfulPeriod (date 2026 1 15) (date 2027 1 16)
#guard renewalFindings { standing with spells := [] } .harmToOthers

/-- **Two stays of 40 days are not 60 consecutive days.** -/
theorem broken_stays :
    a4 { standing with spells :=
      [⟨date 2025 8 1, date 2025 9 9, true, true⟩, ⟨date 2026 1 1, date 2026 2 9, true, true⟩] }
      = false := by decide

/-- **An earlier extended order removes (a)(4)**, whatever the stays. -/
theorem prior_order_waives_a4 (p : Proof) (h : p.priorExtendedOrder = true) : a4OrD p = true := by
  simp [a4OrD, h]

/-- **No order for a person charged with an offense of serious bodily injury**,
whatever else is proved. -/
theorem charged_bars (p : Proof) (c : Criterion) (h : p.chargedWithViolentOffense = true) :
    mayOrder p c = false := by
  simp [mayOrder, h]

/-- **No order without expert testimony.** -/
theorem expert_required (p : Proof) (c : Criterion) (h : p.expertTestimony = false) :
    mayOrder p c = false := by
  simp [mayOrder, evidenceSuffices, h]

/-- **The confirming conduct need not match the criterion**, as (e) is now
written: harm to others is found, and the conduct shows only deterioration. -/
theorem conduct_need_not_match :
    mayOrder { standing with conductConfirmsHarm := false, conductConfirmsDeterioration := true }
      .harmToOthers = true := by decide

/-- A case heard on a given day, on inability to recognize symptoms alone. -/
def unrecognizing (d : Day) : Proof :=
  { hearing := d, severeDistress := true, deteriorating := true, cannotProvideBasicNeeds := true,
    cannotRecognize := true, seriousRiskWithoutOrder := true, expectedDays := 120,
    priorExtendedOrder := true, expertTestimony := true, medicalTestimony := true,
    conductConfirmsInability := true }

/-- **The September 2025 window differs in both directions.** Inability to
recognize symptoms sufficed inside it and not the day after; harm to others
without (D) suffices the day after and did not inside it. -/
theorem window_differs_both_ways :
    mayOrder (unrecognizing (date 2025 9 16)) .deterioration = true ∧
    mayOrder (unrecognizing (date 2025 9 17)) .deterioration = false ∧
    mayOrder { standing with hearing := date 2025 9 16, priorExtendedOrder := true }
      .harmToOthers = false ∧
    mayOrder { standing with hearing := date 2025 9 17, priorExtendedOrder := true }
      .harmToOthers = true := by decide

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.HS, "481.002"), (.HS, "481.077"), (.HS, "481.080"), (.HS, "481.102"), (.HS, "481.103"),
   (.HS, "481.104"), (.HS, "481.105"), (.HS, "481.1022"), (.HS, "481.124"), (.HS, "481.129"),
   (.HS, "574.031"), (.HS, "574.032"), (.HS, "574.034"), (.HS, "574.035"), (.HS, "574.066"),
   (.PE, "1.03"), (.PE, "2.05")]

#guard citesExist cites

/-! ## Questions the text leaves open -/

namespace CaseLaw

/-- `para3A`, `listed_codeine_not_group1`. -/
def codeineExclusion : OpenQuestion where
  sections := [(.HS, "481.102")]
  question := "Is 'not listed in Penalty Group 3 or 4' part of what makes codeine a Penalty \
    Group 1 substance, which the State must prove?"
  assumed := "Yes: codeine is in Group 1 only when it is not listed in Group 3 or 4."

def codeineExclusion_ruling : Ruling codeineExclusion where
  citation := "Miles v. State, 357 S.W.3d 629, 637 (Tex. Crim. App. 2011)"
  opinion := 9812030
  court := .highest
  words := "The hypothetically correct jury charge in this case required the State to prove the \
    essential element of Penalty Group 1 that the codeine was \"not listed in Penalty Group 3 or \
    4.\""
  holding := "Yes. It is an essential element of Penalty Group 1 codeine; evidence only that \
    promethazine was present did not prove it."
  changed := false
  currency := "The entry 'Codeine not listed in Penalty Group 3 or 4' is the same in the current \
    text. S.B. 449 (2009) and later amendments to § 481.102 did not change it."

/-- `para2`. -/
def etorphineIsomerSalt : OpenQuestion where
  sections := [(.HS, "481.102")]
  question := "Does 'Etorphine, except hydrochloride salt' also take out a hydrochloride salt of \
    an isomer of etorphine, one of the 'salts of isomers' of § 481.102(2)?"
  assumed := "No: only the hydrochloride salt of etorphine itself is out."

theorem etorphineIsomerSalt_settled : Settled etorphineIsomerSalt := sorry

/-- `para3A`, `named_without_condition`. -/
def namedWithoutCondition : OpenQuestion where
  sections := [(.HS, "481.102")]
  question := "Is a substance that § 481.102(3)(A) includes with no condition of its own, such \
    as hydromorphone or oxycodone, in Penalty Group 1 when a product containing it is listed in \
    Penalty Group 3 or 4, or does the lead's 'not listed in Penalty Group 3 or 4' reach it?"
  assumed := "It is in Group 1: the lead's words do not reach the named substance, and only a \
    finding that it is a narcotic drug 'listed in another group' takes it out."

theorem namedWithoutCondition_settled : Settled namedWithoutCondition := sorry

/-- `para3D`. -/
def cocaLeafExclusion : OpenQuestion where
  sections := [(.HS, "481.102")]
  question := "Does 'other than decocainized coca leaves or extractions of coca leaves that do \
    not contain cocaine or ecgonine', printed in § 481.102(3)(D)(iii), also remove them from \
    the 'coca leaves' of (ii)?"
  assumed := "Yes: they are in neither."

theorem cocaLeafExclusion_settled : Settled cocaLeafExclusion := sorry

/-- `b3Lead`. -/
def moreThanSeries : OpenQuestion where
  sections := [(.HS, "481.124")]
  question := "In 'more than nine grams, three containers packaged for retail sale, or 300 \
    tablets or capsules', does 'more than' govern the containers and the tablets too?"
  assumed := "Yes: more than 9 grams, more than 3 containers or more than 300 tablets."

theorem moreThanSeries_settled : Settled moreThanSeries := sorry

/-- `qualifies`. -/
def adaptedQualifier : OpenQuestion where
  sections := [(.HS, "481.124")]
  question := "Does 'specially designed, assembled, or adapted' in § 481.124(b)(3)(C)(ii) \
    reach glassware, containers, tubing and hoses, or only 'other item'?"
  assumed := "It reaches all of them."

theorem adaptedQualifier_settled : Settled adaptedQualifier := sorry

/-- `b3C`. -/
def threeItems : OpenQuestion where
  sections := [(.HS, "481.124")]
  question := "Does 'at least three of the following items' count three objects, when only two \
    kinds of item are listed?"
  assumed := "Yes: any three objects that fit (i) or (ii)."

theorem threeItems_settled : Settled threeItems := sorry

/-- `d1_two_grades`. -/
def mixedSchedules : OpenQuestion where
  sections := [(.HS, "481.129")]
  question := "Under § 481.129(d-1), which grade applies when the substances that are the \
    subject of one offense are in different schedules?"
  assumed := "The highest."

theorem mixedSchedules_settled : Settled mixedSchedules := sorry

/-- `a4`, `daysInLookback`. -/
def sixtyDays : OpenQuestion where
  sections := [(.HS, "574.035")]
  question := "From what day are 'the preceding 12 months' of § 574.035(a)(4) counted, and \
    must all 60 consecutive days fall within them?"
  assumed := "From the hearing, and all 60 must fall within them."

theorem sixtyDays_settled : Settled sixtyDays := sorry

/-- `conduct_need_not_match`. The same words are in § 574.034(d)
(`TxLaw.Rules.HS.Commitment.CaseLaw.confirmingConductMatches`). -/
def extendedConductMatches : OpenQuestion where
  sections := [(.HS, "574.035")]
  question := "§ 574.035(e) asks for conduct confirming the likelihood of serious harm or the \
    distress and deterioration. Must it confirm the criterion on which the order rests?"
  assumed := "No: either will do, as (e) is written."

theorem extendedConductMatches_settled : Settled extendedConductMatches := sorry

/-- `sb1164Window`, `both_acts_reach`. -/
def septemberApplications : OpenQuestion where
  sections := [(.HS, "574.035")]
  question := "An application submitted from 1 through 16 September 2025 and heard on or after \
    17 September is reached by S.B. 1164 § 14 as an application submitted, and by H.B. 16 \
    § 11B.04 as a proceeding that occurs, after the act took effect. Which text of \
    § 574.035(a) and (e) governs?"
  assumed := "H.B. 16's, the later act's: the day of the hearing decides."

theorem septemberApplications_settled : Settled septemberApplications := sorry

/-- `a2`, for hearings from 1 through 16 September 2025. -/
def windowConnectives : OpenQuestion where
  sections := [(.HS, "574.035")]
  question := "In the text of § 574.035(a)(2) in force from 1 through 16 September 2025, is (D) \
    required beside whichever of (A), (B) or (C) is found, and is (C)(iv) an alternative to \
    (C)(iii) only?"
  assumed := "Yes to both."

theorem windowConnectives_settled : Settled windowConnectives := sorry

end CaseLaw

end TxLaw.Rules.HS.DrugFraudPrecursorsAndCommitment
