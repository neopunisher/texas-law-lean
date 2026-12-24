import TxLaw.Rules.Core

/-!
# Agriculture Code §§ 76.1555, 76.156, 76.185, 76.202, 76.203: pesticide penalties

Chapter 76 (pesticides) has three penalty tracks:

* **administrative** (§ 76.1555): the Department of Agriculture may assess up to
  $5,000 for each violation, and may count each day as a separate violation;
* **civil** (§ 76.156): $50 to $1,000 for each day, for provisions and rules of
  another regulatory agency ((a)); $50 to $10,000 for each violation, at most
  $25,000 for all violations related to a single incident, for the department's
  ((b)); an administrative proceeding shuts out the civil penalty
  (§ 76.1555(c), § 76.156(c));
* **criminal** (§ 76.202): an offense under § 76.201 is Class C, Class B after a
  prior conviction under that section; an offense under § 76.201(e) is Class A,
  third degree felony after a prior conviction under (e).

What is modelled: who may impose which penalty for which kind of violation; the
penalty ranges in cents; the per-incident cap; the election bar; criminal
grading by subsection and prior convictions; and, from § 76.201, just enough of
(b)(3), (b)(4) and (e)(4) to show that one act can be an offense under two
subsections with different grades; the § 76.185 exemption of an owner or lessee
of land from civil and criminal penalties; and the defenses of § 76.203(a) and
(c).

Stated as theorems rather than settled quietly:
* the $50-per-violation floor of § 76.156(b) passes the $25,000 incident cap
  above 500 violations (`literal_floor_passes_cap`); `S156.bLo` lets the cap win,
  **a choice** recorded under `CaseLaw`;
* § 76.156(b) does not say whether a continuing violation is one violation or one
  a day (`b_counting_matters`); the functions here take the count as input;
* using a pesticide contrary to a department use rule, or handling it contrary
  to a department rule, is an offense under § 76.201(b)(3) or (b)(4) (Class C)
  and under (e)(4) (Class A) (`b_rule_is_also_e4`); but if the defendant was
  using, causing to be used, handling, storing or disposing of it in accordance
  with a complying label, § 76.203(c) is an affirmative defense to the (e)
  prosecution and not to the (b) one (`label_defense_only_e`). It does not list
  transporting, displaying or distributing, which (b)(4) also reaches;
* § 76.185 lifts a "criminal or civil penalty" and does not mention the
  administrative penalty; `maxRecovery` keeps the latter, **a choice** recorded
  under `CaseLaw`.

Observed in the text, not proved: the election bar runs one way. Both (c)s look
only at the administrative side; neither says anything about an administrative
penalty after a civil suit or judgment. No definition records that a civil suit
or judgment has happened; `maxRecovery` takes the larger of the two tracks and
never their sum, **a choice** recorded under `CaseLaw` (see also
`b_violations_also_admin`).

Not modelled: § 76.1555(b) (the schedule of violations); the procedure of
§ 12.020(d)–(u); § 76.156(d)–(f) (who sues, and how a recovery is divided);
whether a violation or an offense occurred, beyond the parts of § 76.201 named
above, including § 76.117 (chapter 76 "does not prohibit a property owner from
using in the property owner's house, lawn, or garden a pesticide that is labeled
for that use", certified-applicator pesticides excepted); § 76.203(b) (a defense
to § 76.201(a)(3), whose conduct is not modelled); the damages half of § 76.185;
Occupations Code ch. 1951 beyond its being covered by § 76.1555(a).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.AG.PesticidePenalties

open TxLaw.Rules

/-! ## 1. Types -/

/-- The body of law violated. § 76.1555(a) reaches both; § 76.156 only chapter 76. -/
inductive Law where
  | ch76      -- Agriculture Code ch. 76
  | occ1951   -- Occupations Code ch. 1951
  deriving DecidableEq, Repr

/-- What was violated: a statutory provision, a rule, or an order.
§ 76.1555(a) names all three; § 76.156(a)–(b) name provisions and rules only. -/
inductive Kind where
  | provision | rule | order
  deriving DecidableEq, Repr

/-- Who administers the provision, or adopted the rule or order. § 76.156(a)
("a regulatory agency other than the department") and (b) ("the department").
A "regulatory agency" certifies applicators under Subchapter E (§ 76.001(24)). -/
inductive Body where
  | department | otherAgency
  deriving DecidableEq, Repr

/-- One violation, for the administrative and civil tracks. -/
structure Violation where
  /-- § 76.1555(a): "this chapter or Chapter 1951, Occupations Code". -/
  law : Law := .ch76
  /-- § 76.1555(a), § 76.156(a)–(b): provision, rule, or order. -/
  kind : Kind := .provision
  /-- § 76.156(a)–(b): who administers the provision or adopted the rule. -/
  body : Body := .department
  deriving DecidableEq, Repr

/-- What has happened on the administrative and civil sides for one violation. -/
structure History where
  /-- § 76.1555(c): "the department elects to assess an administrative penalty". -/
  adminElected : Bool := false
  /-- § 76.156(c): the violation "constituted the basis for a department
  proceeding to assess an administrative penalty". -/
  adminProceeding : Bool := false
  /-- § 76.156(c): whether the department "was or was not successful in
  collecting the administrative penalty". No definition reads it: that is how
  "regardless of whether" is encoded. -/
  adminCollected : Bool := false
  deriving DecidableEq, Repr

/-- The subsection of § 76.201 an offense is under. § 76.202(a)–(b). -/
inductive Subsection where
  | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Prior convictions, split as § 76.202 needs them. Splitting them (rather than
counting all and then those under (e)) keeps "every (e) conviction is a
conviction under § 76.201" true by construction. -/
structure Priors where
  /-- § 76.202(b): prior convictions "of an offense under that subsection", (e). -/
  underE : Nat := 0
  /-- § 76.202(a): prior convictions under § 76.201(a)–(d). -/
  underOther : Nat := 0
  deriving DecidableEq, Repr

/-- The parts of § 76.201 used here, to show one act under two subsections. -/
structure Conduct where
  /-- § 76.201(b)(3): uses a pesticide "contrary to its labeling". -/
  usesContraryToLabeling : Bool := false
  /-- § 76.201(b)(3): uses a pesticide contrary "to a rule of the department
  limiting the use of the pesticide", where that rule was adopted under ch. 76;
  this is what makes it also an (e)(4) rule. Chapter 76 authorizes such rules in
  the general words of § 76.004(a) ("for carrying out the provisions of this
  chapter") and in, for example, §§ 76.003(e) and 76.104. (§ 76.004(a)(2) lists
  handling, storage and so on, but not use.) -/
  usesContraryToDeptUseRule : Bool := false
  /-- § 76.201(b)(4): handles, transports, stores, displays or distributes a
  pesticide in a manner that violates a provision of this chapter. -/
  handlingViolatesProvision : Bool := false
  /-- § 76.201(b)(4): ... in a manner that violates "a rule adopted by the
  department under this chapter" (such rules: § 76.004(a)(2)). -/
  handlingViolatesDeptRule : Bool := false
  /-- § 76.201(e)(4): violates some other rule adopted under this chapter. -/
  violatesOtherCh76Rule : Bool := false
  deriving DecidableEq, Repr

/-- What § 76.185 asks about the person a penalty is sought from. -/
structure Landholder where
  /-- "the owner or lessee of land on which a pesticide is applied". -/
  ownerOrLessee : Bool := false
  /-- The penalty is one "in connection with the application of the pesticide". -/
  connectedWithApplication : Bool := false
  /-- § 76.185(1): applied "under a local, state, or federal government program
  that requires the application of the pesticide to the land". -/
  programRequiresApplication : Bool := false
  /-- § 76.185(2): does "control ... the time and manner of the application". -/
  controls : Bool := false
  /-- § 76.185(2): does "have a right to control" them. -/
  rightToControl : Bool := false
  deriving DecidableEq, Repr

/-- What the defendant was doing with the pesticide. § 76.203(c) names all but
the last. -/
inductive Activity where
  | use | causingUse | handling | storing | disposal
  | other
  deriving DecidableEq, Repr

/-- The facts § 76.203(a) and (c) ask about a defendant. -/
structure Defendant where
  /-- (a)(1): "a carrier who was lawfully engaged in transporting a pesticide or
  device within this state". -/
  carrierLawfullyTransporting : Bool := false
  /-- (a)(1): "on request, permitted the department to copy all records". -/
  permittedRecordCopies : Bool := false
  /-- (a)(2): "a public official of this state or the federal government". -/
  publicOfficial : Bool := false
  /-- (a)(2): performing "an official duty in administering state or federal
  pesticide law". -/
  administeringPesticideLaw : Bool := false
  /-- (a)(2): "engaged in pesticide research". -/
  pesticideResearch : Bool := false
  /-- (a)(3): "the manufacturer or shipper of a pesticide that was for
  experimental use only by or under the supervision of" an authorized agency. -/
  experimentalMakerOrShipper : Bool := false
  /-- (a)(3): "held a valid experimental use permit". -/
  heldExperimentalPermit : Bool := false
  /-- (a)(4): made or formulated the pesticide or device "solely for export". -/
  solelyForExport : Bool := false
  /-- (a)(4): prepared or packed it "according to the specifications or
  directions of the purchaser". -/
  preparedToPurchaserSpec : Bool := false
  /-- (c): what the defendant was doing. -/
  activity : Activity := .other
  /-- (c): did it "in accordance with a label". -/
  inAccordanceWithLabel : Bool := false
  /-- (c): the label "complied with this chapter and rules adopted under this
  chapter". -/
  labelComplied : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S1555

/-- § 76.1555(a): the department may assess a penalty if a person violates "a
provision of this chapter or Chapter 1951, Occupations Code, or a rule or order
adopted by the department under this chapter or Chapter 1951". -/
def a (v : Violation) : Bool :=
  match v.kind with
  | .provision => true
  | .rule | .order => v.body == .department

/-- § 76.1555(a): "the penalty for each violation may not exceed $5,000". -/
def aCap : Nat := 5_000_00

/-- § 76.1555(a): "Each day a violation continues or occurs may be considered a
separate violation". The department's option, not a rule of counting. -/
def aCount (days : Nat) (eachDaySeparate : Bool) : Nat :=
  if eachDaySeparate then days else 1

/-- § 76.1555(a): the most for `n` violations. There is no minimum. -/
def aMax (n : Nat) : Nat := aCap * n

/-- § 76.1555(c): once the department elects, "no action for a civil penalty may
be based on the same violation or violations". True when the action is barred. -/
def c (h : History) : Bool := h.adminElected

end S1555

namespace S156

/-- § 76.156(a): a provision of this chapter administered by, or a rule adopted
by, "a regulatory agency other than the department". -/
def a (v : Violation) : Bool :=
  v.law == .ch76 && v.kind != .order && v.body == .otherAgency

/-- § 76.156(a): "not less than $50 ... for each day on which the violation occurs". -/
def aLo (days : Nat) : Nat := 50_00 * days

/-- § 76.156(a): "nor more than $1,000 for each day". No per-incident cap. -/
def aHi (days : Nat) : Nat := 1_000_00 * days

/-- § 76.156(b): a provision of this chapter administered by, or a rule adopted
by, the department. -/
def b (v : Violation) : Bool :=
  v.law == .ch76 && v.kind != .order && v.body == .department

/-- § 76.156(b): "shall not exceed $25,000 for all violations related to a single incident". -/
def bCap : Nat := 25_000_00

/-- § 76.156(b): "nor more than $10,000 for each violation", capped per incident.
`n` is the number of violations related to the incident. -/
def bHi (n : Nat) : Nat := min (10_000_00 * n) bCap

/-- § 76.156(b), read alone: "not less than $50 ... for each violation". -/
def bLoLiteral (n : Nat) : Nat := 50_00 * n

/-- § 76.156(b): the floor for `n` violations in one incident. **A choice:** the
proviso ("provided that the penalty shall not exceed $25,000") limits the floor
too, so above 500 violations the floor is the cap. Read alone, the floor would
pass the cap (`literal_floor_passes_cap`). -/
def bLo (n : Nat) : Nat := min (bLoLiteral n) bCap

/-- § 76.156(b) over several incidents: each incident has its own cap. -/
def bTotalHi (incidents : List Nat) : Nat := (incidents.map bHi).sum

/-- § 76.156(c): "No civil penalty may be collected for any violation that
constituted the basis for a department proceeding to assess an administrative
penalty, regardless of whether the department was or was not successful".
True when collection is barred. -/
def c (h : History) : Bool := h.adminProceeding

end S156

namespace S185

/-- § 76.185: an owner or lessee is not "subject to a criminal or civil penalty
in connection with the application of the pesticide if" a government program
requires the application ((1)) "and" the owner or lessee "does not control or
have a right to control the time and manner" of it ((2)). -/
def exempts (l : Landholder) : Bool :=
  l.ownerOrLessee && l.connectedWithApplication && l.programRequiresApplication
    && !l.controls && !l.rightToControl

end S185

/-- Neither § 76.1555(c) nor § 76.156(c) bars a civil penalty. Both bars speak
of "a civil penalty" without limit, so they reach § 76.156(a) and (b) alike. -/
def notBarred (h : History) : Bool := !S1555.c h && !S156.c h

/-- A civil penalty exists for the violation under § 76.156(a) or (b), can
still be sued for and collected, and § 76.185 does not exempt the person. -/
def civilCollectible (v : Violation) (h : History) (l : Landholder := {}) : Bool :=
  (S156.a v || S156.b v) && notBarred h && !S185.exempts l

/-- The most the state can recover for `n` violations of a department provision
in one incident, given the history: the larger of the administrative maximum,
which the department may still elect if it has not already (§ 76.1555(a)), and
the civil maximum, if that is still collectible. Not the sum: electing bars the
civil action (§ 76.1555(c)). **A choice:** nor do they add up in the other
order, a civil penalty first and an administrative penalty after. Until the
civil penalty is collected, a department proceeding bars collecting it
(§ 76.156(c)); on one already collected the text is silent. **A choice:** § 76.185's "civil penalty" does not take in the
administrative penalty, which chapter 76 names separately (§§ 76.1555(c),
76.156(c)), so an exempt owner or lessee is still counted as open to it. -/
def maxRecovery (n : Nat) (h : History) (l : Landholder := {}) : Nat :=
  max (S1555.aMax n) (if notBarred h && !S185.exempts l then S156.bHi n else 0)

namespace S201

/-- § 76.201(b)(3): "uses or causes to be used a pesticide contrary to its
labeling or to a rule of the department limiting the use of the pesticide". -/
def b3 (c : Conduct) : Bool := c.usesContraryToLabeling || c.usesContraryToDeptUseRule

/-- § 76.201(b)(4): handling "in a manner that violates a provision of this
chapter or a rule adopted by the department under this chapter". -/
def b4 (c : Conduct) : Bool := c.handlingViolatesProvision || c.handlingViolatesDeptRule

/-- § 76.201(e)(4): "violates a rule adopted under this chapter". A department
rule adopted under this chapter is such a rule, whether it limits use ((b)(3))
or handling ((b)(4)); labeling is not a rule. An (e) prosecution has an
affirmative defense that a (b) one does not (`S203.c`). -/
def e4 (c : Conduct) : Bool :=
  c.usesContraryToDeptUseRule || c.handlingViolatesDeptRule || c.violatesOtherCh76Rule

end S201

namespace S202

/-- § 76.202(a): "a Class C misdemeanor, unless the person has been previously
convicted of an offense under that section, in which event ... a Class B
misdemeanor". "That section" is § 76.201, so a prior (e) conviction counts. -/
def a (p : Priors) : Grade :=
  if 1 ≤ p.underE + p.underOther then .classB else .classC

/-- § 76.202(b): an offense under § 76.201(e) "is a Class A misdemeanor, unless
the person has been previously convicted of an offense under that subsection,
in which event ... a felony of the third degree". Only (e) priors count. -/
def b (p : Priors) : Grade :=
  if 1 ≤ p.underE then .third else .classA

end S202

/-- § 76.202: (b) for offenses under § 76.201(e); (a) "except as provided by
Subsection (b)", that is, for the rest. -/
def grade : Subsection → Priors → Grade
  | .e, p => S202.b p
  | _, p => S202.a p

namespace S203

/-- § 76.203(a): "a defense to prosecution under this subchapter" for (1) the
carrier, (2) the public official, (3) the experimental-use manufacturer or
shipper and (4) the manufacturer for export. The "and" after (3) lists kinds of
defendant; no one has to be all four. -/
def a (d : Defendant) : Bool :=
  (d.carrierLawfullyTransporting && d.permittedRecordCopies)
    || (d.publicOfficial && (d.administeringPesticideLaw || d.pesticideResearch))
    || (d.experimentalMakerOrShipper && d.heldExperimentalPermit)
    || (d.solelyForExport && d.preparedToPurchaserSpec)

/-- § 76.203(c): "an affirmative defense to prosecution under Section 76.201(e)"
that the defendant "was using, causing to be used, handling, storing, or
disposing of the pesticide in accordance with a label that complied with this
chapter and rules adopted under this chapter". No other subsection has it. -/
def c (s : Subsection) (d : Defendant) : Bool :=
  s == .e && d.activity != .other && d.inAccordanceWithLabel && d.labelComplied

end S203

/-- Neither § 76.185 nor § 76.203(a) or (c) defeats a prosecution under
subsection `s`. It does not say the offense is proved. -/
def notDefeated (s : Subsection) (d : Defendant) (l : Landholder := {}) : Bool :=
  !S185.exempts l && !S203.a d && !S203.c s d

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AG, "76.1555"), (.AG, "76.156"), (.AG, "76.202"), (.AG, "76.201"),
   (.AG, "12.020"), (.AG, "76.001"), (.AG, "76.003"), (.AG, "76.004"), (.AG, "76.104"),
   (.AG, "76.117"), (.AG, "76.185"), (.AG, "76.203"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Who may impose what -/

/-- § 76.156(a) and (b) split chapter 76 provisions and rules between them: for
each, exactly one civil subsection applies. This follows from the encoding,
which gives every provision or rule exactly one `Body`. § 76.156 does not say
what happens to a provision administered jointly by the department and another
agency, or by neither; the encoding assumes neither case arises. -/
theorem civil_subsections_partition (v : Violation) (hl : v.law = .ch76) (hk : v.kind ≠ .order) :
    (S156.a v = true ∧ S156.b v = false) ∨ (S156.a v = false ∧ S156.b v = true) := by
  cases v with
  | mk law kind body =>
    simp only at hl hk
    subst hl
    cases kind <;> cases body <;> simp_all [S156.a, S156.b]

/-- A violation of a department order, or of Occupations Code ch. 1951, can be
punished administratively but carries no civil penalty under § 76.156. -/
theorem orders_and_ch1951_admin_only (v : Violation)
    (h : v.kind = .order ∨ v.law = .occ1951) (hb : v.body = .department) :
    S1555.a v = true ∧ S156.a v = false ∧ S156.b v = false := by
  cases v with
  | mk law kind body =>
    simp only at h hb
    subst hb
    cases law <;> cases kind <;> simp_all [S1555.a, S156.a, S156.b]

/-- **Overlap.** § 76.1555(a) reaches "a provision of this chapter" whoever
administers it, so a provision administered by another regulatory agency carries
both that agency's civil penalty under § 76.156(a) and the department's
administrative penalty; and if the department elects the latter, § 76.1555(c)
("no action for a civil penalty") bars the other agency's civil penalty too. -/
theorem other_agency_provision_has_both :
    ∃ v : Violation, v.body = .otherAgency ∧ S1555.a v = true ∧ S156.a v = true ∧
      civilCollectible v {} = true ∧ civilCollectible v { adminElected := true } = false :=
  ⟨{ body := .otherAgency }, by decide⟩

/-! ### Amounts -/

/-- The per-incident cap of § 76.156(b) binds from the third violation:
up to two violations the maximum is $10,000 each, from three it is $25,000. -/
theorem cap_binds_from_three (n : Nat) :
    (n ≤ 2 → S156.bHi n = 10_000_00 * n) ∧ (3 ≤ n → S156.bHi n = 25_000_00) := by
  simp only [S156.bHi, S156.bCap, Nat.min_def]
  constructor <;> intro h <;> split <;> omega

/-- **The floor passes the cap.** "Not less than $50 ... for each violation"
and "shall not exceed $25,000 for all violations related to a single incident"
meet at 500 violations; above that, read literally, no amount satisfies both. -/
theorem literal_floor_passes_cap (n : Nat) : S156.bLoLiteral n ≤ S156.bHi n ↔ n ≤ 500 := by
  simp only [S156.bLoLiteral, S156.bHi, S156.bCap, Nat.min_def]
  split <;> omega

/-- With the proviso limiting the floor too (`S156.bLo`), the range is never empty. -/
theorem bLo_le_bHi (n : Nat) : S156.bLo n ≤ S156.bHi n := by
  simp only [S156.bLo, S156.bLoLiteral, S156.bHi, S156.bCap, Nat.min_def]
  repeat' split
  all_goals omega

/-- § 76.156(a)'s range is never empty and grows with the days. -/
theorem a_range (d e : Nat) (h : d ≤ e) :
    S156.aLo d ≤ S156.aHi d ∧ S156.aHi d ≤ S156.aHi e := by
  simp only [S156.aLo, S156.aHi]
  omega

/-- § 76.156(a) has no incident cap: 26 days of an other-agency violation can
draw more than any single incident under (b). -/
theorem a_outruns_b_cap : S156.bCap < S156.aHi 26 := by
  simp [S156.bCap, S156.aHi]

/-- How violations are grouped into incidents matters, and the text does not
define "a single incident". Splitting violations among incidents never lowers
the maximum, and can double it: six violations as one incident, $25,000; as two
incidents of three, $50,000. -/
theorem incidents_split (m n : Nat) : S156.bHi (m + n) ≤ S156.bHi m + S156.bHi n := by
  simp only [S156.bHi, S156.bCap, Nat.min_def]
  repeat' split
  all_goals omega

example : S156.bTotalHi [6] = 25_000_00 ∧ S156.bTotalHi [3, 3] = 50_000_00 := by
  simp [S156.bTotalHi, S156.bHi, S156.bCap]

/-- **§ 76.156(b) does not say how a continuing violation is counted.** (a)
counts "each day on which the violation occurs", and § 76.1555(a) says each day
"may be considered a separate violation" for administrative penalties; (b) says
only "each violation". That difference in wording is a construction argument
(expressio unius) for reading a continuing violation under (b) as one
violation, but it does not settle the point, so the functions take the count as
input. A violation that runs ten days is worth at most $10,000 if it is one
violation and $25,000 if it is ten. -/
theorem b_counting_matters :
    S156.bHi 1 = 10_000_00 ∧ S156.bHi 10 = 25_000_00 := by
  simp [S156.bHi, S156.bCap]

/-- Administrative against civil for `n` violations in one incident: civil goes
higher up to four violations, they meet at five, administrative goes higher from
six, because only the civil track has an incident cap. -/
theorem admin_vs_civil (n : Nat) :
    (1 ≤ n → n ≤ 4 → S1555.aMax n < S156.bHi n) ∧
    S1555.aMax 5 = S156.bHi 5 ∧
    (6 ≤ n → S156.bHi n < S1555.aMax n) := by
  simp only [S1555.aMax, S1555.aCap, S156.bHi, S156.bCap, Nat.min_def]
  refine ⟨?_, ?_, ?_⟩
  · intro h1 h2; split <;> omega
  · decide
  · intro h; split <;> omega

/-! ### The election bar -/

/-- The tracks never add up: whatever has happened, the most recoverable for
`n` violations in one incident is at most the larger of the two maxima, never
their sum. This follows from `maxRecovery` taking the larger (see its choice on
a civil judgment that comes first). It can be less than the larger: see
`maxRecovery_barred`. -/
theorem never_both (n : Nat) (h : History) (l : Landholder) :
    maxRecovery n h l ≤ max (S1555.aMax n) (S156.bHi n) := by
  unfold maxRecovery
  split <;> omega

/-- While no bar or exemption applies, the most recoverable is the larger of the
two maxima. -/
theorem maxRecovery_open (n : Nat) (h : History) (l : Landholder)
    (hb : notBarred h = true) (hl : S185.exempts l = false) :
    maxRecovery n h l = max (S1555.aMax n) (S156.bHi n) := by
  simp [maxRecovery, hb, hl]

/-- After an election or a proceeding only the administrative maximum is left,
even where the civil one was larger. -/
theorem maxRecovery_barred (n : Nat) (h : History) (l : Landholder)
    (hb : notBarred h = false) : maxRecovery n h l = S1555.aMax n := by
  simp [maxRecovery, hb]

-- Nothing elected yet: six violations can still go the administrative way.
#guard maxRecovery 6 {} = 30_000_00
#guard maxRecovery 1 {} = 10_000_00
#guard maxRecovery 1 { adminElected := true } = 5_000_00

-- A lessee whose land must be sprayed under a government program, with no say in
-- how: no civil penalty; the administrative one is left (a choice).
private def sprayedLessee : Landholder :=
  { ownerOrLessee := true, connectedWithApplication := true, programRequiresApplication := true }

#guard civilCollectible { kind := .rule } {} sprayedLessee = false
#guard civilCollectible { kind := .rule } {} = true
#guard maxRecovery 1 {} sprayedLessee = 5_000_00
#guard notDefeated .b {} sprayedLessee = false
#guard notDefeated .b {} { sprayedLessee with rightToControl := true } = true

/-- § 76.156(c) bars collection even when the administrative penalty was never
collected; § 76.1555(c) bars the suit itself once the department elects. Shown
for a violation of a department provision (the default `Violation`). -/
theorem unsuccessful_proceeding_still_bars :
    civilCollectible {} { adminProceeding := true, adminCollected := false } = false ∧
    civilCollectible {} { adminElected := true } = false ∧
    civilCollectible {} {} = true := by decide

/-- Every violation that carries a civil penalty under § 76.156(b) can also be
punished administratively under § 76.1555(a), so the department always has the
choice the two (c)s regulate. (Those bars run one way: they look only at the
administrative side, and neither section says anything about an administrative
penalty after a civil suit or judgment. That silence is noted here, not proved;
no definition models it.) -/
theorem b_violations_also_admin (v : Violation) (hv : S156.b v = true) :
    S1555.a v = true := by
  cases v with
  | mk law kind body =>
    cases law <;> cases kind <;> cases body <;> simp_all [S156.b, S1555.a]

/-! ### Criminal grading -/

/-- More prior convictions never lower the grade. -/
theorem grade_monotone (s : Subsection) (p q : Priors)
    (he : p.underE ≤ q.underE) (ho : p.underOther ≤ q.underOther) :
    grade s p ≤ grade s q := by
  show (grade s p).rank ≤ (grade s q).rank
  cases s <;> simp only [grade, S202.a, S202.b] <;> repeat' split
  all_goals (simp only [Grade.rank]; omega)

/-- An offense under § 76.201(e) is always graded above any other § 76.201
offense with the same priors: Class A at least, against Class B at most. -/
theorem e_above_rest (s : Subsection) (hs : s ≠ .e) (p : Priors) :
    (grade s p).rank < (grade .e p).rank := by
  cases s <;> simp only [grade, S202.a, S202.b] at * <;> repeat' split
  all_goals simp_all [Grade.rank]

/-- The only felony in § 76.202 is an (e) offense after a prior (e) conviction. -/
theorem felony_iff (s : Subsection) (p : Priors) :
    (grade s p).isFelony = true ↔ s = .e ∧ 1 ≤ p.underE := by
  cases s <;> simp only [grade, S202.a, S202.b] <;> repeat' split
  all_goals simp_all [Grade.isFelony, Grade.rank]

/-- "That section" against "that subsection": a prior (e) conviction raises a
later (b) offense, but five prior (a)–(d) convictions do not raise an (e) offense. -/
theorem priors_reach_differently :
    grade .b { underE := 1 } = .classB ∧ grade .e { underOther := 5 } = .classA := by decide

/-- **One act, two grades.** Using a pesticide contrary to a department use rule
adopted under chapter 76 is an offense under § 76.201(b)(3); handling it
contrary to a department rule is one under (b)(4); either is also an offense
under (e)(4), and the two are graded differently whatever the priors. § 76.202
grades offenses by subsection and does not say which to charge; Gov't Code
§ 311.026 (special prevails over general if irreconcilable) may settle it, but
whether it applies to overlapping offenses is not in this text. -/
theorem b_rule_is_also_e4 (c : Conduct) (p : Priors)
    (h : c.usesContraryToDeptUseRule = true ∨ c.handlingViolatesDeptRule = true) :
    (S201.b3 c || S201.b4 c) = true ∧ S201.e4 c = true ∧
      (grade .b p).rank < (grade .e p).rank := by
  refine ⟨?_, ?_, e_above_rest .b (by decide) p⟩ <;>
    rcases h with h | h <;> simp [S201.b3, S201.b4, S201.e4, h]

/-- The overlap is specific to rules: use contrary to labeling alone is a (b)(3)
offense and not an (e)(4) one. -/
example : S201.b3 { usesContraryToLabeling := true } = true ∧
    S201.e4 { usesContraryToLabeling := true } = false := by decide

/-! ### Defenses -/

/-- **§ 76.203(c) reaches only one of the two grades.** For a defendant who was
doing one of the things (c) lists (`d.activity ≠ .other`) in accordance with a
complying label, it defends an (e) prosecution and no other, so it leaves the
(b) charge of `b_rule_is_also_e4` standing. -/
theorem label_defense_only_e (s : Subsection) (d : Defendant) (ha : d.activity ≠ .other)
    (hl : d.inAccordanceWithLabel = true) (hc : d.labelComplied = true) :
    S203.c s d = true ↔ s = .e := by
  cases s <;> simp [S203.c, ha, hl, hc]

-- Applied as a complying label directs, but against a department use rule.
example :
    let c : Conduct := { usesContraryToDeptUseRule := true }
    let d : Defendant := { activity := .use, inAccordanceWithLabel := true, labelComplied := true }
    S201.b3 c = true ∧ S201.e4 c = true ∧
      notDefeated .e d = false ∧ notDefeated .b d = true := by decide

-- § 76.203(a) reaches every subsection; a carrier who refused the records has no defense.
#guard notDefeated .b { carrierLawfullyTransporting := true, permittedRecordCopies := true } = false
#guard notDefeated .b { carrierLawfullyTransporting := true } = true

/-! ### Worked cases -/

-- A first offense under (a): Class C, fine up to $500, no jail.
example : grade .a {} = .classC ∧ maxFine (grade .a {}) = 500 := by decide
-- A second (e) offense: third degree felony, up to 10 years and $10,000.
example : grade .e { underE := 1 } = .third ∧
    maxConfinement (grade .e { underE := 1 }) = .years 10 ∧
    maxFine (grade .e { underE := 1 }) = 10_000 := by decide
-- A rule violation that runs 7 days, each day counted: administrative maximum $35,000.
example : S1555.aMax (S1555.aCount 7 true) = 35_000_00 := by
  simp [S1555.aMax, S1555.aCap, S1555.aCount]
-- Two department violations in one incident: $100 to $20,000.
example : S156.bLo 2 = 100_00 ∧ S156.bHi 2 = 20_000_00 := by
  simp [S156.bLo, S156.bLoLiteral, S156.bHi, S156.bCap]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `S156.bLo` and `bLo_le_bHi` depend on this; see `literal_floor_passes_cap`. -/
def floorAgainstCap : OpenQuestion where
  sections := [(.AG, "76.156")]
  question := "Under § 76.156(b), when more than 500 violations relate to a single incident, \
    does the $25,000 per-incident cap also lower the $50-per-violation minimum, or does the \
    minimum (which would then exceed the cap) govern?"
  assumed := "The cap governs: the minimum is the lesser of $50 per violation and $25,000 (`S156.bLo`)."

theorem floorAgainstCap_settled : Settled floorAgainstCap := sorry

/-- `maxRecovery` depends on this for an exempt owner or lessee. -/
def exemptionAndAdminPenalty : OpenQuestion where
  sections := [(.AG, "76.185"), (.AG, "76.1555")]
  question := "Does the § 76.185 exemption from a \"criminal or civil penalty\" also exempt the \
    owner or lessee from an administrative penalty under § 76.1555?"
  assumed := "No. Chapter 76 names the administrative penalty separately from the civil penalty, \
    so only the § 76.156 civil penalty and the criminal penalty are lifted."

theorem exemptionAndAdminPenalty_settled : Settled exemptionAndAdminPenalty := sorry

/-- `maxRecovery` and `never_both` depend on this. -/
def adminAfterCivil : OpenQuestion where
  sections := [(.AG, "76.1555"), (.AG, "76.156")]
  question := "After a civil penalty has been recovered under § 76.156, may the department still \
    assess an administrative penalty under § 76.1555 for the same violation, so that the two add up?"
  assumed := "No. The most recoverable is the larger of the two maxima, not their sum."

theorem adminAfterCivil_settled : Settled adminAfterCivil := sorry

end CaseLaw

end TxLaw.Rules.AG.PesticidePenalties
