import TxLaw.Rules.AL.MinorAlcoholOffenses

/-!
# Family Code §§ 51.03, 51.095, 52.02, 54.11: juvenile proceedings

What conduct is "delinquent conduct" or "conduct indicating a need for
supervision" (§ 51.03); when a child's statement is admissible (§ 51.095);
where a person who takes a child into custody may take the child (§ 52.02);
and the hearing on the release or transfer of a child serving a determinate
sentence (§ 54.11). Written from the official text (current through the 89th
Legislature, 2nd Called Session, 2025).

**"Child".** § 51.02(2), as `TxLaw.Rules.AL.MinorAlcoholOffenses.child` reads it.
It is tested where the words of a rule here turn on it (§ 51.03(b)(2)).
§§ 51.095 and 52.02 are about "a child" throughout; their facts are taken to be
about one.

**Older text.** Only the current text is modelled. Before 1 September 2021
§ 51.03(b)(5) read "conduct described by Section 43.02(a) or (b), Penal Code"
(H.B. 1540, 87th Leg., changed it, and its § 63(d) keeps the former law for
offenses committed before that day), and (b)(7) did not exist (S.B. 1056 added
it together with Penal Code § 42.0601). S.B. 2049 (87th Leg.) amended
§ 54.11(d) from the same day. Earlier texts of §§ 51.095, 52.02 and 54.11 were
not checked.

**Repealed.** § 51.03(d), (e-1) and (g).

**Findings (not computed).** What is a traffic offense (§ 51.02(16)), which law
the conduct violates and how it is punishable, contempt, probable cause,
"unnecessary delay", "substantial length of time", "res gestae", what a
statement "stems from", custody, voluntariness, and "reasonable effort".

**Not modelled.** The elements of the Penal Code, Alcoholic Beverage Code and
Education Code provisions named; exclusion under other law (§ 51.09, Code of
Criminal Procedure art. 38.22, the constitutions), which a statement let in by
§ 51.095 may still have to pass and on which a statement it does not let in may
depend; which hearing is "the proceeding" of § 51.095(a)(5)(D), whose day is an
input (*Tigner v. State*, 928 S.W.2d 540 (Tex. Crim. App. 1996), reads the same
words of art. 38.22); the conditions of §§ 51.12(j), 52.025 (including its
six-hour limit)
and 52.03; what follows if a hearing is held after § 54.11(h)'s day; appeal
(§ 56.01(c)(2)); and continuing jurisdiction (§ 51.0411).

**Provisions named but not in the corpus.** § 54.11(o) takes the meaning of
"post-adjudication secure correctional facility" from § 54.04011, and (a),
(g)-(j) name referrals under Human Resources Code § 152.0016. Neither section
is in the current corpus. As S.B. 511 (83rd Leg.) enacted § 54.04011, "This
section expires on December 31, 2018"; whether a later act moved that day was
not checked. The words of § 54.11 are modelled as they stand.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.JuvenileProcedure

open TxLaw.Rules

/-! ## § 51.03: delinquent conduct and conduct indicating a need for supervision -/

/-- Whose law the conduct violates. -/
inductive LawSource where
  /-- "a penal law of this state". -/
  | texas
  /-- A penal law "of the United States". -/
  | unitedStates
  /-- "the penal ordinances of any political subdivision of this state". -/
  | localOrdinance
  /-- Any other law. -/
  | other
  deriving DecidableEq, Repr

/-- How the violation is punishable. -/
inductive Punishable where
  /-- "by imprisonment or by confinement in jail". -/
  | imprisonmentOrJail
  /-- "by fine only". -/
  | fineOnly
  deriving DecidableEq, Repr

structure Violation where
  source : LawSource
  punishable : Punishable
  deriving DecidableEq, Repr

/-- The Penal Code sections (a)(3) lists. §§ 49.045, 49.061 and 49.065 are not
among them. -/
inductive IntoxicationSection where
  | s49_04 | s49_05 | s49_06 | s49_07 | s49_08
  deriving DecidableEq, Repr

/-- The offenses § 51.03 names one by one. -/
inductive Named where
  | intoxication (s : IntoxicationSection)
  /-- Alcoholic Beverage Code § 106.041; `offenseNumber` counts this one, so 3
  is the third. -/
  | minorDui (offenseNumber : Nat)
  /-- Penal Code § 43.02. -/
  | prostitution
  /-- Penal Code § 43.021. -/
  | solicitationOfProstitution
  /-- Penal Code § 43.261. -/
  | electronicVisualMaterial
  /-- Penal Code § 42.0601. -/
  | falseEmergencyReport (previouslyAdjudicated : Bool)
  deriving DecidableEq, Repr

/-- Where a court order was violated, (a)(2). -/
inductive ContemptForum where
  | justiceOrMunicipal
  /-- A county court; (B) asks whether the conduct is "punishable only by a fine". -/
  | county (punishableOnlyByFine : Bool)
  | truancy
  | other
  deriving DecidableEq, Repr

structure OrderViolation where
  lawfulOrder : Bool := true
  /-- "under circumstances that would constitute contempt of that court". -/
  wouldBeContempt : Bool := true
  forum : ContemptForum
  deriving DecidableEq, Repr

inductive MaritalStatus where
  | neverMarried | married | divorced | widowed
  deriving DecidableEq, Repr

/-- The facts (b)(2) and (e) ask about an absence from home. -/
structure Absence where
  /-- Age, in completed years. -/
  age : Nat
  /-- For a person of 17: age at the acts, if conduct indicating a need for
  supervision is alleged or found for them (§ 51.02(2)(B)). -/
  ageAtActs : Option Nat := none
  marital : MaritalStatus := .neverMarried
  voluntary : Bool := true
  /-- Consent of "the child's parent or guardian". -/
  parentOrGuardianConsented : Bool := false
  substantialLengthOfTime : Bool := false
  withoutIntentToReturn : Bool := false
  deriving DecidableEq, Repr

/-- What the fumes or vapors are of, (b)(3). "the volatile chemicals itemized in
Section 485.001, Health and Safety Code": that section as now written defines an
"abusable volatile chemical" by its properties and itemizes little; whether a
chemical is one of them is a finding. -/
inductive Inhaled where
  | paintOrProtectiveCoating | glueOrAdhesive | itemizedVolatileChemical | somethingElse
  deriving DecidableEq, Repr

structure Inhalation where
  of_ : Inhaled
  /-- "conduct prohibited by city ordinance or by state law". -/
  prohibitedByCityOrdinance : Bool := false
  prohibitedByStateLaw : Bool := false
  deriving DecidableEq, Repr

structure Conduct where
  /-- A "traffic offense", § 51.02(16). -/
  trafficOffense : Bool := false
  /-- The penal law or ordinance violated, if one is. A named offense does not
  supply it: both are given. -/
  violates : Option Violation := none
  named : Option Named := none
  order : Option OrderViolation := none
  absence : Option Absence := none
  inhalation : Option Inhalation := none
  /-- (b)(4): violates "a school district's previously communicated written
  standards of student conduct". -/
  violatesWrittenSchoolStandards : Bool := false
  /-- (b)(4): expelled for the act "under Section 37.007(c), Education Code". -/
  expelledUnder37007c : Bool := false
  /-- (f): referred to the juvenile court "under Section 51.08(b)". -/
  referredUnder5108b : Bool := false
  deriving DecidableEq, Repr

/-- The conduct that (b)(5)-(7) take out of (a)(1) with "notwithstanding
Subsection (a)(1)". A false report by a child previously adjudicated for one is
not taken out: (b)(7) does not reach it. -/
def outsideA1 (c : Conduct) : Bool :=
  match c.named with
  | some .prostitution | some .solicitationOfProstitution | some .electronicVisualMaterial => true
  | some (.falseEmergencyReport previously) => !previously
  | _ => false

/-- (a)(1): "conduct, other than a traffic offense, that violates a penal law of
this state or of the United States punishable by imprisonment or by confinement
in jail", less what (b)(5)-(7) take out. -/
def a1 (c : Conduct) : Bool :=
  !c.trafficOffense && !outsideA1 c &&
    c.violates.any fun v =>
      (v.source == .texas || v.source == .unitedStates) && v.punishable == .imprisonmentOrJail

/-- (a)(2): "conduct that violates a lawful order of a court under circumstances
that would constitute contempt of that court in: (A) a justice or municipal
court; (B) a county court for conduct punishable only by a fine; or (C) a
truancy court". -/
def a2 (c : Conduct) : Bool :=
  c.order.any fun o =>
    o.lawfulOrder && o.wouldBeContempt &&
      match o.forum with
      | .justiceOrMunicipal | .truancy => true
      | .county fineOnly => fineOnly
      | .other => false

/-- (a)(3): "conduct that violates Section 49.04, 49.05, 49.06, 49.07, or 49.08,
Penal Code". -/
def a3 (c : Conduct) : Bool :=
  match c.named with
  | some (.intoxication _) => true
  | _ => false

/-- (a)(4): "conduct that violates Section 106.041, Alcoholic Beverage Code ...
(third or subsequent offense)". -/
def a4 (c : Conduct) : Bool :=
  match c.named with
  | some (.minorDui n) => 3 ≤ n
  | _ => false

/-- (a): "Delinquent conduct is" any of (1)-(4). -/
def delinquent (c : Conduct) : Bool := a1 c || a2 c || a3 c || a4 c

/-- (b)(1)(A)-(B): "conduct, other than a traffic offense, that violates: (A) the
penal laws of this state of the grade of misdemeanor that are punishable by fine
only; or (B) the penal ordinances of any political subdivision of this state". -/
def b1Described (c : Conduct) : Bool :=
  !c.trafficOffense &&
    c.violates.any fun v =>
      (v.source == .texas && v.punishable == .fineOnly) || v.source == .localOrdinance

/-- (b)(1) with (f): "Conduct described under Subsection (b)(1) does not
constitute conduct indicating a need for supervision unless the child has been
referred to the juvenile court under Section 51.08(b)." -/
def b1 (c : Conduct) : Bool := b1Described c && c.referredUnder5108b

/-- (b)(2) with (e): "the voluntary absence of a child from the child's home
without the consent of the child's parent or guardian for a substantial length of
time or without intent to return"; "child" here "does not include a person who is
married, divorced, or widowed". -/
def b2 (c : Conduct) : Bool :=
  c.absence.any fun a =>
    AL.MinorAlcoholOffenses.child a.age a.ageAtActs && a.marital == .neverMarried &&
      a.voluntary && !a.parentOrGuardianConsented &&
      (a.substantialLengthOfTime || a.withoutIntentToReturn)

/-- (b)(3): "conduct prohibited by city ordinance or by state law involving the
inhalation of the fumes or vapors of paint and other protective coatings or glue
and other adhesives and the volatile chemicals itemized in Section 485.001". -/
def b3 (c : Conduct) : Bool :=
  c.inhalation.any fun i =>
    (i.prohibitedByCityOrdinance || i.prohibitedByStateLaw) && i.of_ != .somethingElse

/-- (b)(4): "an act that violates a school district's previously communicated
written standards of student conduct for which the child has been expelled under
Section 37.007(c), Education Code". -/
def b4 (c : Conduct) : Bool := c.violatesWrittenSchoolStandards && c.expelledUnder37007c

/-- (b)(5): "notwithstanding Subsection (a)(1), conduct described by Section
43.02 or 43.021, Penal Code". -/
def b5 (c : Conduct) : Bool :=
  c.named == some .prostitution || c.named == some .solicitationOfProstitution

/-- (b)(6): "notwithstanding Subsection (a)(1), conduct that violates Section
43.261, Penal Code". -/
def b6 (c : Conduct) : Bool := c.named == some .electronicVisualMaterial

/-- (b)(7): "notwithstanding Subsection (a)(1), conduct that violates Section
42.0601, Penal Code, if the child has not previously been adjudicated as having
engaged in conduct violating that section". -/
def b7 (c : Conduct) : Bool := c.named == some (.falseEmergencyReport false)

/-- (b): "Conduct indicating a need for supervision is" any of (1)-(7).
**A choice:** (f) holds back only the (b)(1) route. Conduct that another
subdivision also describes (an inhalant ordinance, a fine-only § 43.261
violation) counts under that subdivision without a referral
(`CaseLaw.referralBarAndOtherSubdivisions`). -/
def needsSupervision (c : Conduct) : Bool :=
  b1 c || b2 c || b3 c || b4 c || b5 c || b6 c || b7 c

/-- The other reading of (f): "Conduct described under Subsection (b)(1)" does
not count at all without a referral, whatever else describes it. -/
def needsSupervisionStrictF (c : Conduct) : Bool :=
  needsSupervision c && (!b1Described c || c.referredUnder5108b)

/-- (c): "Nothing in this title prevents criminal proceedings against a child for
perjury." Whether the title bars a criminal proceeding, given whether something
else in it would. -/
def titleBarsCriminalProceeding (forPerjury otherwiseBarred : Bool) : Bool :=
  otherwiseBarred && !forPerjury

#guard !titleBarsCriminalProceeding true true && titleBarsCriminalProceeding false true

/-! ### Examples for § 51.03 -/

/-- A Class B theft. -/
private def theft : Conduct := { violates := some ⟨.texas, .imprisonmentOrJail⟩ }

#guard a1 theft && delinquent theft && !needsSupervision theft
#guard !a1 { theft with trafficOffense := true }
#guard a1 { violates := some ⟨.unitedStates, .imprisonmentOrJail⟩ }
-- An ordinance violation is not (a)(1); a fine-only federal one is in neither list.
#guard !delinquent { violates := some ⟨.localOrdinance, .imprisonmentOrJail⟩ }
#guard !delinquent { violates := some ⟨.unitedStates, .fineOnly⟩, referredUnder5108b := true } &&
  !needsSupervision { violates := some ⟨.unitedStates, .fineOnly⟩, referredUnder5108b := true }

-- (a)(2): a county court order counts only for fine-only conduct.
#guard a2 { order := some { forum := .county true } }
#guard !a2 { order := some { forum := .county false } }
#guard a2 { order := some { forum := .truancy } } && a2 { order := some { forum := .justiceOrMunicipal } }
#guard !a2 { order := some { forum := .justiceOrMunicipal, wouldBeContempt := false } }
#guard !a2 { order := some { forum := .other } }

#guard a3 { named := some (.intoxication .s49_04) }
#guard !a4 { named := some (.minorDui 2) } && a4 { named := some (.minorDui 3) } &&
  a4 { named := some (.minorDui 4) }

/-- A fine-only state misdemeanor. -/
private def classC : Conduct := { violates := some ⟨.texas, .fineOnly⟩ }

#guard b1Described classC && !b1 classC && !needsSupervision classC && !delinquent classC
#guard needsSupervision { classC with referredUnder5108b := true }
#guard !needsSupervision { classC with referredUnder5108b := true, trafficOffense := true }

/-- (b)(2): 16, gone three weeks without consent. -/
private def gone : Absence := { age := 16, substantialLengthOfTime := true }

#guard needsSupervision { absence := some gone }
#guard needsSupervision { absence := some { age := 16, withoutIntentToReturn := true } }
#guard !needsSupervision { absence := some { age := 16 } }
#guard !needsSupervision { absence := some { gone with parentOrGuardianConsented := true } }
#guard !needsSupervision { absence := some { gone with voluntary := false } }
#guard !needsSupervision { absence := some { gone with marital := .divorced } }
#guard !needsSupervision { absence := some { gone with age := 9 } }
#guard !needsSupervision { absence := some { gone with age := 17 } }
#guard needsSupervision { absence := some { gone with age := 17, ageAtActs := some 16 } }

#guard b3 { inhalation := some { of_ := .glueOrAdhesive, prohibitedByStateLaw := true } }
#guard !b3 { inhalation := some { of_ := .glueOrAdhesive } }
#guard !b3 { inhalation := some { of_ := .somethingElse, prohibitedByCityOrdinance := true } }
#guard b4 { violatesWrittenSchoolStandards := true, expelledUnder37007c := true }
#guard !b4 { violatesWrittenSchoolStandards := true }

/-- Prostitution: jail-punishable, yet a need for supervision, not delinquency. -/
private def s4302 : Conduct := { theft with named := some .prostitution }

#guard !delinquent s4302 && b5 s4302 && needsSupervision s4302
#guard b6 { theft with named := some .electronicVisualMaterial } &&
  !delinquent { theft with named := some .electronicVisualMaterial }
-- (b)(7): the first false report is supervision conduct; a later one is delinquent.
#guard needsSupervision { theft with named := some (.falseEmergencyReport false) } &&
  !delinquent { theft with named := some (.falseEmergencyReport false) }
#guard delinquent { theft with named := some (.falseEmergencyReport true) } &&
  !needsSupervision { theft with named := some (.falseEmergencyReport true) }

/-- No prostitution, solicitation or § 43.261 conduct is delinquent under (a)(1). -/
theorem outside_a1 (c : Conduct)
    (h : c.named = some .prostitution ∨ c.named = some .solicitationOfProstitution ∨
      c.named = some .electronicVisualMaterial) : a1 c = false := by
  rcases h with h | h | h <;> simp [a1, outsideA1, h]

/-- **The text gives two answers.** A child's third § 106.041 offense is a
fine-only state misdemeanor. (a)(4) makes it delinquent conduct; once referred,
(b)(1), which excepts nothing in (a), also makes it a need for supervision. -/
theorem third_minor_dui_is_both :
    let c := { classC with named := some (.minorDui 3), referredUnder5108b := true }
    delinquent c = true ∧ needsSupervision c = true := by decide

/-- Once the child is referred the two readings of (f) agree. -/
theorem referral_settles_f (c : Conduct) (h : c.referredUnder5108b = true) :
    needsSupervisionStrictF c = needsSupervision c := by
  simp [needsSupervisionStrictF, h]

/-- Without a referral they can differ: glue sniffing that a city ordinance
forbids is both (b)(1)(B) and (b)(3). -/
theorem f_readings_differ :
    let c : Conduct := { violates := some ⟨.localOrdinance, .fineOnly⟩
                         inhalation := some { of_ := .glueOrAdhesive, prohibitedByCityOrdinance := true } }
    needsSupervision c = true ∧ needsSupervisionStrictF c = false := by decide

/-! ## § 51.095: admissibility of a child's statement -/

/-- The rights stated in the warning of (a)(1)(A). -/
inductive WarnedRight where
  /-- (i): "may remain silent and not make any statement at all and that any
  statement that the child makes may be used in evidence against the child". -/
  | silence
  /-- (ii): "to have an attorney present to advise the child either prior to any
  questioning or during the questioning". -/
  | attorneyPresent
  /-- (iii): "if the child is unable to employ an attorney, ... to have an
  attorney appointed to counsel with the child before or during any interviews
  with peace officers or attorneys representing the state". -/
  | appointedAttorney
  /-- (iv): "to terminate the interview at any time". -/
  | terminate
  deriving DecidableEq, Repr

def allRights : List WarnedRight := [.silence, .attorneyPresent, .appointedAttorney, .terminate]

/-- Every right of (i)-(iv) is in the list. -/
def coversAll (l : List WarnedRight) : Bool := allRights.all l.contains

#guard coversAll allRights && !coversAll [.silence, .attorneyPresent, .appointedAttorney]

/-- Who acts as magistrate. -/
inductive Official where
  | magistrate
  /-- A juvenile law referee or master. `boardAuthorized`: the juvenile board of
  the county where the statement is made authorized one to perform these duties.
  `courtApproved`: the juvenile court approved. -/
  | refereeOrMaster (boardAuthorized courtApproved : Bool)
  | otherPerson
  deriving DecidableEq, Repr

/-- (e): a referee or master "may perform the duties imposed on a magistrate
under this section without the approval of the juvenile court if the juvenile
board ... has authorized" it. **A choice:** the words "without the approval" are
read to suppose that with the court's approval the referee or master may also
perform them (`CaseLaw.refereeWithCourtApproval`). -/
def e_performsMagistrateDuties : Official → Bool
  | .magistrate => true
  | .refereeOrMaster board court => board || court
  | .otherPerson => false

#guard e_performsMagistrateDuties (.refereeOrMaster true false)
#guard !e_performsMagistrateDuties (.refereeOrMaster false false)
#guard e_performsMagistrateDuties (.refereeOrMaster false true)

/-- Where the child was, for (d). -/
structure Circumstance where
  /-- (1): "in a detention facility or other place of confinement". -/
  inConfinement : Bool := false
  /-- (2): "in the custody of an officer". -/
  inOfficerCustody : Bool := false
  /-- (3): "during or after the interrogation of the child by an officer". -/
  duringOrAfterInterrogation : Bool := false
  /-- (3): "in the possession of the Department of Family and Protective Services". -/
  inDfpsPossession : Bool := false
  /-- (3): "suspected to have engaged in conduct that violates a penal law of this state". -/
  suspectedPenalViolation : Bool := false
  deriving DecidableEq, Repr

/-- (d): (a)(1) and (a)(5) apply to a statement made under (1), (2) or (3). -/
def d_applies (x : Circumstance) : Bool :=
  x.inConfinement || x.inOfficerCustody ||
    (x.duringOrAfterInterrogation && x.inDfpsPossession && x.suspectedPenalViolation)

#guard d_applies { inOfficerCustody := true } && d_applies { inConfinement := true }
#guard d_applies { duringOrAfterInterrogation := true, inDfpsPossession := true
                   suspectedPenalViolation := true }
#guard !d_applies { duringOrAfterInterrogation := true, suspectedPenalViolation := true }
#guard !d_applies {}

inductive EscortKind where
  | bailiff | lawEnforcementOfficer
  deriving DecidableEq, Repr

/-- A bailiff or officer present when the written statement is signed. -/
structure Escort where
  kind : EscortKind
  bailiffAvailable : Bool := true
  /-- The magistrate determined the presence "necessary for the personal safety
  of the magistrate or other court personnel". -/
  magistrateFoundNecessary : Bool := false
  carriesWeapon : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1)(B)(i): "a magistrate may require a bailiff or a law enforcement
officer if a bailiff is not available to be present if the magistrate determines
that the presence ... is necessary for the personal safety ..., provided that the
bailiff or law enforcement officer may not carry a weapon in the presence of the
child". -/
def escortPermitted (e : Escort) : Bool :=
  (e.kind == .bailiff || !e.bailiffAvailable) && e.magistrateFoundNecessary && !e.carriesWeapon

#guard escortPermitted { kind := .bailiff, magistrateFoundNecessary := true }
#guard !escortPermitted { kind := .bailiff }
#guard !escortPermitted { kind := .bailiff, magistrateFoundNecessary := true, carriesWeapon := true }
#guard !escortPermitted { kind := .lawEnforcementOfficer, magistrateFoundNecessary := true }
#guard escortPermitted { kind := .lawEnforcementOfficer, bailiffAvailable := false
                         magistrateFoundNecessary := true }

/-- The facts (a)(1) asks about a written statement. -/
structure Written where
  /-- (A): who gave the warning. -/
  warnedBy : Official
  /-- (A): "at some time before the making of the statement". -/
  warnedBeforeStatement : Bool := true
  /-- (A): "the statement shows" that the child received the warning. -/
  statementShowsWarning : Bool := true
  /-- The rights the warning stated. -/
  warned : List WarnedRight := allRights
  /-- (B)(i), (C): signed by the child in the presence of a magistrate. -/
  signedBeforeMagistrate : Bool := true
  /-- (B)(i): a prosecuting attorney was present at the signing. -/
  prosecutorPresent : Bool := false
  /-- (B)(i): every bailiff or officer present at the signing. -/
  escorts : List Escort := []
  /-- (B)(ii): the magistrate was "fully convinced that the child understands the
  nature and contents of the statement and that the child is signing the same
  voluntarily". -/
  magistrateFullyConvinced : Bool := true
  /-- (B)(ii): "the magistrate must sign a written statement verifying the
  foregoing requisites have been met". -/
  magistrateSignedVerification : Bool := true
  /-- (C): the child waived "knowingly, intelligently, and voluntarily" before
  the statement. -/
  waivedBefore : Bool := true
  /-- (C): and "during the making of the statement". -/
  waivedDuring : Bool := true
  /-- (D): certified that the magistrate examined the child "independent of any
  law enforcement officer or prosecuting attorney, except as required" for
  safety. -/
  certifiedIndependentExamination : Bool := true
  /-- (D): certified the determination that the child understands and knowingly,
  intelligently, and voluntarily waived. -/
  certifiedDetermination : Bool := true
  deriving DecidableEq, Repr

/-- (a)(1)(A). -/
def a1A (w : Written) : Bool :=
  w.statementShowsWarning && w.warnedBeforeStatement && e_performsMagistrateDuties w.warnedBy &&
    coversAll w.warned

/-- (a)(1)(B)(i). -/
def a1Bi (w : Written) : Bool :=
  w.signedBeforeMagistrate && !w.prosecutorPresent && w.escorts.all escortPermitted

/-- (a)(1)(B)(ii). -/
def a1Bii (w : Written) : Bool := w.magistrateFullyConvinced && w.magistrateSignedVerification

/-- (a)(1)(C). -/
def a1C (w : Written) : Bool := w.waivedBefore && w.waivedDuring && w.signedBeforeMagistrate

/-- (a)(1)(D). -/
def a1D (w : Written) : Bool := w.certifiedIndependentExamination && w.certifiedDetermination

/-- The facts (a)(5) and (f) ask about a recorded oral statement. -/
structure Recording where
  warnedBy : Official
  /-- (A): warned "before making the statement". -/
  warnedBeforeStatement : Bool := true
  /-- (A): "the warning is a part of the recording". -/
  warningOnRecording : Bool := true
  warned : List WarnedRight := allRights
  /-- (A): the rights the child "knowingly, intelligently, and voluntarily" waived. -/
  waived : List WarnedRight := allRights
  /-- (B): "capable of making an accurate recording". -/
  deviceCapable : Bool := true
  /-- (B): "the operator of the device is competent to use the device". -/
  operatorCompetent : Bool := true
  accurate : Bool := true
  unaltered : Bool := true
  /-- (C): "each voice on the recording is identified". -/
  allVoicesIdentified : Bool := true
  /-- (D): for each recording of the child made under (a)(5), the day the child's
  attorney was given a complete and accurate copy; `none` if never. -/
  copies : List (Option Day)
  /-- (f): the warning magistrate asked, on the recording, for the child and the
  recording to be returned. -/
  returnRequested : Bool := false
  /-- (f): the magistrate's determination: `some true` voluntary, `some false`
  not, `none` not made. -/
  determinedVoluntary : Option Bool := none
  deriving DecidableEq, Repr

/-- (a)(5)(A). -/
def a5A (r : Recording) : Bool :=
  r.warnedBeforeStatement && r.warningOnRecording && e_performsMagistrateDuties r.warnedBy &&
    coversAll r.warned && coversAll r.waived

/-- (a)(5)(B). -/
def a5B (r : Recording) : Bool :=
  r.deviceCapable && r.operatorCompetent && r.accurate && r.unaltered

/-- (a)(5)(D): "not later than the 20th day before the date of the proceeding,
the attorney representing the child is given a complete and accurate copy of each
recording". **A choice:** when the 20th day before is a Saturday, Sunday or
holiday the day is not moved (`CaseLaw.countingBackOverWeekend`). -/
def a5D (r : Recording) (proceeding : Day) : Bool :=
  !r.copies.isEmpty && r.copies.all fun c => c.any fun copied => copied.plus 20 ≤ proceeding

/-- (f): "If a magistrate uses the procedure described by this subsection, a
child's statement is not admissible unless the magistrate determines that the
statement was given voluntarily." **A choice:** the magistrate uses the procedure
by asking for the return, whether or not the recording is then viewed
(`CaseLaw.magistrateReturnProcedure`). -/
def f_satisfied (r : Recording) : Bool :=
  !r.returnRequested || r.determinedVoluntary == some true

/-- (f): "The magistrate's determination of voluntariness shall be reduced to
writing and signed and dated by the magistrate." A duty of the magistrate; the
bar on admission turns on the determination (`f_satisfied`). -/
def f_determinationProper (inWriting signed dated : Bool) : Bool := inWriting && signed && dated

/-- Where an (a)(4) statement was made. -/
inductive Setting where
  /-- (A): "in open court at the child's adjudication hearing". -/
  | adjudicationHearing
  /-- (B): "before a grand jury considering a petition, under Section 53.045". -/
  | grandJuryOnPetition
  /-- (C): "at a preliminary hearing concerning the child". -/
  | preliminaryHearing (heldInComplianceWithCode isDetentionHearing : Bool)
  | elsewhere
  deriving DecidableEq, Repr

inductive Form where
  | written | oral
  deriving DecidableEq, Repr

/-- Where a recorded statement was obtained, for (b)(2)(B). -/
inductive Place where
  | thisState | anotherState | outsideTheStates
  deriving DecidableEq, Repr

structure Obtained where
  place : Place
  byFederalOfficer : Bool := false
  compliesWithLawOfThatState : Bool := false
  compliesWithTexasLaw : Bool := false
  compliesWithUnitedStatesLaw : Bool := false
  deriving DecidableEq, Repr

structure Statement where
  form : Form
  circumstance : Circumstance := {}
  /-- (a): the proceeding is "concerning the matter about which the statement was given". -/
  concernsSameMatter : Bool := true
  /-- (a)(1), present for a written statement with its formalities. -/
  writtenFacts : Option Written := none
  /-- (a)(2): it states facts or circumstances "that are found to be true". -/
  factsFoundTrue : Bool := false
  /-- (a)(2): and that "tend to establish the child's guilt". -/
  factsTendToShowGuilt : Bool := false
  /-- (a)(3): res gestae "of the delinquent conduct or the conduct indicating a
  need for supervision". -/
  resGestaeOfConduct : Bool := false
  /-- (a)(3): "or of the arrest". -/
  resGestaeOfArrest : Bool := false
  setting : Setting := .elsewhere
  /-- (a)(5), present if "recorded by an electronic recording device". -/
  recording : Option Recording := none
  /-- (b)(1): it does or does not "stem from interrogation of the child under a
  circumstance described by Subsection (d)". This is the circumstance of the
  interrogation the statement stems from, wherever the statement itself was made
  (`circumstance`); `none` if it stems from no interrogation. For (d)(3), set
  `duringOrAfterInterrogation` if an officer did the interrogating. -/
  interrogation : Option Circumstance := none
  voluntary : Bool := false
  /-- (b)(2)(A): "has a bearing on the credibility of the child as a witness". -/
  bearsOnCredibility : Bool := false
  /-- (b)(2)(B): where and by whom an electronic recording was obtained. -/
  obtained : Option Obtained := none
  deriving DecidableEq, Repr

/-- (a)(1): a written statement under a circumstance of (d), meeting (A)-(D). -/
def a51095_1 (s : Statement) : Bool :=
  s.form == .written && d_applies s.circumstance &&
    s.writtenFacts.any fun w => a1A w && a1Bi w && a1Bii w && a1C w && a1D w

/-- (a)(2): an oral statement of facts "found to be true and tend to establish
the child's guilt". No circumstance of (d) and no warning is asked for. -/
def a51095_2 (s : Statement) : Bool :=
  s.form == .oral && s.factsFoundTrue && s.factsTendToShowGuilt

/-- (a)(3): res gestae. -/
def a51095_3 (s : Statement) : Bool := s.resGestaeOfConduct || s.resGestaeOfArrest

/-- (a)(4): (A)-(C); a detention hearing under § 54.01 is not a (C) hearing. -/
def a51095_4 (s : Statement) : Bool :=
  match s.setting with
  | .adjudicationHearing | .grandJuryOnPetition => true
  | .preliminaryHearing complies detention => complies && !detention
  | .elsewhere => false

/-- (a)(5): "subject to Subsection (f)", a recorded oral statement under a
circumstance of (d), meeting (A)-(D). `proceeding` is the day of "the
proceeding" of (D). The words do not say it is the day the statement is offered;
which day it is, is left to the case. -/
def a51095_5 (s : Statement) (proceeding : Day) : Bool :=
  s.form == .oral && d_applies s.circumstance &&
    s.recording.any fun r =>
      a5A r && a5B r && r.allVoicesIdentified && a5D r proceeding && f_satisfied r

/-- (a): "the statement of a child is admissible in evidence in any future
proceeding concerning the matter about which the statement was given if" one of
(1)-(5) holds. **A choice:** (f)'s bar is applied to (a)(5) alone, the only
subdivision made "subject to Subsection (f)"; the last sentence of (f) says "a
child's statement is not admissible" without naming (a)(5)
(`CaseLaw.returnProcedureBarReach`). -/
def a_admissible (s : Statement) (proceeding : Day) : Bool :=
  s.concernsSameMatter &&
    (a51095_1 s || a51095_2 s || a51095_3 s || a51095_4 s || a51095_5 s proceeding)

/-- The other reading of (f): once the magistrate uses the procedure, no route of
(a) lets the recorded statement in without the determination. -/
def a_admissibleBroadF (s : Statement) (proceeding : Day) : Bool :=
  a_admissible s proceeding && s.recording.all f_satisfied

/-- (b)(1): "the statement does not stem from interrogation of the child under a
circumstance described by Subsection (d)". The circumstance is that of the
interrogation, not of the statement. -/
def b51095_1 (s : Statement) : Bool := !s.interrogation.any d_applies

/-- (b)(2)(A): "voluntary and has a bearing on the credibility of the child as a
witness". -/
def b51095_2A (s : Statement) : Bool := s.voluntary && s.bearsOnCredibility

/-- (b)(2)(B)(i)-(ii): an electronic recording obtained "in another state in
compliance with the laws of that state or this state", or "by a federal law
enforcement officer in this state or another state in compliance with the laws of
the United States". -/
def b51095_2B (s : Statement) : Bool :=
  s.obtained.any fun o =>
    (o.place == .anotherState && (o.compliesWithLawOfThatState || o.compliesWithTexasLaw)) ||
    (o.byFederalOfficer && (o.place == .thisState || o.place == .anotherState) &&
      o.compliesWithUnitedStatesLaw)

/-- (b): "This section and Section 51.09 do not preclude the admission of a
statement" meeting (1) or (2). -/
def b_notPrecluded (s : Statement) : Bool := b51095_1 s || b51095_2A s || b51095_2B s

/-- The section lets the statement in: (a) makes it admissible, or (b) says this
section and § 51.09 do not preclude it. `false` is not itself a holding that it
is excluded; other law is not modelled. -/
def sectionLetsIn (s : Statement) (proceeding : Day) : Bool :=
  a_admissible s proceeding || b_notPrecluded s

/-- A matter "relating to any conduct referred to in the statement". -/
structure Matter where
  /-- Final, "including the exhaustion of all appeals". -/
  finalWithAppeals : Bool := false
  barredFromProsecution : Bool := false
  deriving DecidableEq, Repr

/-- (c): a recording made under (a)(5) or (b)(2)(B) "shall be preserved until all
juvenile or criminal matters relating to any conduct referred to in the statement
are final ... or barred from prosecution". -/
def c_mustPreserve (matters : List Matter) : Bool :=
  matters.any fun m => !(m.finalWithAppeals || m.barredFromProsecution)

#guard c_mustPreserve [{ finalWithAppeals := true }, {}]
#guard !c_mustPreserve [{ finalWithAppeals := true }, { barredFromProsecution := true }]

/-! ### Examples for § 51.095 -/

/-- The hearing day of the examples: Friday 25 June 2027. -/
private def hearingDay : Day := date 2027 6 25

private def custody : Circumstance := { inOfficerCustody := true }

/-- A written statement with every formality. -/
private def signed : Statement :=
  { form := .written, circumstance := custody, interrogation := some custody
    writtenFacts := some { warnedBy := .magistrate } }

#guard a51095_1 signed && sectionLetsIn signed hearingDay
#guard !a51095_1 { signed with circumstance := {} }
#guard a1A { warnedBy := .magistrate } && !a1A { warnedBy := .otherPerson }
#guard !a1A { warnedBy := .magistrate, warned := [.silence, .attorneyPresent, .appointedAttorney] }
#guard !a1Bi { warnedBy := .magistrate, prosecutorPresent := true }
#guard !a1Bi { warnedBy := .magistrate, escorts := [{ kind := .lawEnforcementOfficer }] }
#guard !a1Bii { warnedBy := .magistrate, magistrateSignedVerification := false }
#guard !a1C { warnedBy := .magistrate, waivedDuring := false }
#guard !a1D { warnedBy := .magistrate, certifiedDetermination := false }
#guard !a_admissible { signed with concernsSameMatter := false } hearingDay

-- (a)(2): the weapon is found where the child said.
#guard a51095_2 { form := .oral, factsFoundTrue := true, factsTendToShowGuilt := true }
#guard !a51095_2 { form := .oral, factsTendToShowGuilt := true }
#guard a51095_3 { form := .oral, resGestaeOfArrest := true }
#guard a51095_4 { form := .oral, setting := .adjudicationHearing }
#guard a51095_4 { form := .oral, setting := .preliminaryHearing true false }
#guard !a51095_4 { form := .oral, setting := .preliminaryHearing true true }

/-- A recording with one copy given on `copied`. -/
private def taped (copied : Day) : Statement :=
  { form := .oral, circumstance := custody, interrogation := some custody
    recording := some { warnedBy := .magistrate, copies := [some copied] } }

/-- **The 20th day before.** For a hearing on 25 June, a copy given on 5 June is
in time and one given on 6 June is not. -/
example : a51095_5 (taped (date 2027 6 5)) hearingDay = true ∧
    a51095_5 (taped (date 2027 6 6)) hearingDay = false := by decide

#guard !a5D { warnedBy := .magistrate, copies := [some (date 2027 5 1), none] } hearingDay
#guard !a5D { warnedBy := .magistrate, copies := [] } hearingDay
#guard !a5A { warnedBy := .magistrate, copies := [], waived := [.silence] }
#guard !a5B { warnedBy := .magistrate, copies := [], unaltered := false }
#guard f_satisfied { warnedBy := .magistrate, copies := [] }
#guard !f_satisfied { warnedBy := .magistrate, copies := [], returnRequested := true }
#guard f_satisfied { warnedBy := .magistrate, copies := [], returnRequested := true
                     determinedVoluntary := some true }
#guard f_determinationProper true true true && !f_determinationProper true true false

-- (b)(2)(A)-(B).
#guard b51095_2A { form := .oral, voluntary := true, bearsOnCredibility := true }
#guard !b51095_2A { form := .oral, bearsOnCredibility := true }
#guard b51095_2B { form := .oral, obtained := some { place := .anotherState, compliesWithTexasLaw := true } }
#guard !b51095_2B { form := .oral, obtained := some { place := .thisState, compliesWithTexasLaw := true } }
#guard b51095_2B { form := .oral, obtained := some { place := .thisState, byFederalOfficer := true
                                                     compliesWithUnitedStatesLaw := true } }

-- (b)(1): said at home, but stemming from an interrogation in custody, it is not
-- saved; said in custody, but stemming from no interrogation, it is.
#guard !b_notPrecluded { form := .oral, interrogation := some custody }
#guard b_notPrecluded { form := .oral, circumstance := custody }

/-- A statement that does not stem from interrogation under a circumstance of (d)
is not precluded by this section or § 51.09, wherever it was made. -/
theorem no_custodial_interrogation_not_precluded (s : Statement)
    (h : s.interrogation.any d_applies = false) : b_notPrecluded s = true := by
  simp [b_notPrecluded, b51095_1, h]

/-- A prosecutor in the room at the signing defeats (a)(1): the safety exception
reaches only a bailiff or officer. -/
theorem prosecutor_defeats_a1 (s : Statement) (w : Written) (h : s.writtenFacts = some w)
    (hp : w.prosecutorPresent = true) : a51095_1 s = false := by
  simp [a51095_1, h, a1Bi, hp]

/-- A statement that stems from custodial interrogation and fails every
formality can still come in: as res gestae, or as bearing on credibility. -/
theorem other_doors_need_no_warning :
    sectionLetsIn { form := .oral, circumstance := custody, interrogation := some custody
                    resGestaeOfConduct := true } hearingDay = true ∧
    sectionLetsIn { form := .oral, circumstance := custody, interrogation := some custody
                    voluntary := true, bearsOnCredibility := true } hearingDay = true ∧
    sectionLetsIn { form := .oral, circumstance := custody, interrogation := some custody }
      hearingDay = false := by decide

/-- **The reach of (f) decides the case.** A recorded statement the magistrate
did not find voluntary, whose facts prove true, fails (a)(5). On the reading
`a_admissible` computes it still comes in under (a)(2); on the reading that (f)
bars it from every route of (a), it does not. -/
theorem f_bar_readings_differ :
    let s := { taped (date 2027 1 4) with
      recording := some { warnedBy := .magistrate, copies := [some (date 2027 1 4)]
                          returnRequested := true, determinedVoluntary := some false }
      factsFoundTrue := true, factsTendToShowGuilt := true }
    a51095_5 s hearingDay = false ∧ a_admissible s hearingDay = true ∧
      a_admissibleBroadF s hearingDay = false := by decide

/-! ## § 52.02: release or delivery to court -/

/-- Where a child is taken before the person does one of (a)(1)-(7). -/
inductive Stop where
  /-- A juvenile processing office; `designated` under § 52.025. -/
  | processingOffice (designated : Bool)
  /-- (c)(1): a place to obtain a breath or blood specimen. -/
  | specimenSite
  /-- (c)(2): an adult processing office of a law enforcement agency. -/
  | adultProcessingOffice
  | otherPlace
  deriving DecidableEq, Repr

/-- To whom the child is released, (a)(1). -/
inductive ReleasedTo where
  | parent | guardian | custodian | otherResponsibleAdult | someoneElse
  deriving DecidableEq, Repr

/-- The school official who agrees to take responsibility, (a)(7). -/
inductive SchoolTaker where
  | principal | principalsDesignee | campusPeaceOfficer | otherStaff
  deriving DecidableEq, Repr

/-- The things (a)(1)-(7) name. -/
inductive Action where
  | release (to_ : ReleasedTo) (promisesToBring : Bool)
  | bringToDesignatedOfficial
  | bringToDetentionFacility
  | bringToSecureDetention
  | bringToMedicalFacility
  | disposeUnder5203
  /-- (7). `assignedCampus`: the campus is "the school campus to which the child
  is assigned". `agreedBy`: who agreed "to assume responsibility for the child
  for the remainder of the school day". -/
  | bringToSchool (assignedCampus : Bool) (agreedBy : Option SchoolTaker)
  deriving DecidableEq, Repr

/-- The facts § 52.02(a) and (c) turn on. -/
structure Custody where
  pcDelinquentConduct : Bool := false
  pcNeedForSupervision : Bool := false
  pcProbationViolation : Bool := false
  /-- (4): "as provided by Section 51.12(j)" (finding). -/
  secureDetentionAllowed5112j : Bool := false
  /-- (5): believed "to suffer from a serious physical condition or illness that
  requires prompt treatment". -/
  believedNeedsPromptTreatment : Bool := false
  /-- (6): § 52.03 allows disposing of the case without referral (finding). -/
  disposalAllowed5203 : Bool := false
  schoolInSession : Bool := false
  isStudent : Bool := false
  /-- (c): reasonable grounds to believe the child "has been operating a motor
  vehicle in a public place while having any detectable amount of alcohol in the
  child's system". -/
  groundsAlcoholDriving : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1)-(7): is this one of the things the person may do? -/
def a_permits (x : Custody) : Action → Bool
  | .release to_ promise => to_ != .someoneElse && promise
  | .bringToDesignatedOfficial =>
    x.pcDelinquentConduct || x.pcNeedForSupervision || x.pcProbationViolation
  | .bringToDetentionFacility => true
  | .bringToSecureDetention => x.secureDetentionAllowed5112j
  | .bringToMedicalFacility => x.believedNeedsPromptTreatment
  | .disposeUnder5203 => x.disposalAllowed5203
  | .bringToSchool assigned agreed =>
    x.schoolInSession && x.isStudent && assigned && agreed.any (· != .otherStaff)

/-- (c): "may, before complying with Subsection (a)", take the child for a
specimen under Chapter 724, Transportation Code, and perform "intoxilyzer
processing and videotaping of the child in an adult processing office". -/
def c_mayStopAt (x : Custody) : Stop → Bool
  | .specimenSite | .adultProcessingOffice => x.groundsAlcoholDriving
  | _ => false

/-- (a) "without first taking the child to any place other than a juvenile
processing office designated under Section 52.025", "[e]xcept as provided by
Subsection (c)". -/
def stopPermitted (x : Custody) (s : Stop) : Bool :=
  s == .processingOffice true || c_mayStopAt x s

/-- (a): "without unnecessary delay and without first taking the child to any
place other than" a permitted one, the person did one of (1)-(7). -/
def a_complies (x : Custody) (stops : List Stop) (unnecessaryDelay : Bool) (did : Action) : Bool :=
  !unnecessaryDelay && stops.all (stopPermitted x) && a_permits x did

/-- (b): "shall promptly give notice of the person's action and a statement of
the reason for taking the child into custody, to: (1) the child's parent,
guardian, or custodian; and (2) the office or official designated by the juvenile
board". The two arguments are whether each got both the notice and the reason,
promptly. -/
def b_complies (parentGuardianOrCustodianNotified officialNotified : Bool) : Bool :=
  parentGuardianOrCustodianNotified && officialNotified

inductive Specimen where
  | breath | blood
  deriving DecidableEq, Repr

/-- (d): "Notwithstanding Section 51.09(a), a child taken into custody as
provided by Subsection (c) may submit to the taking of a breath specimen or
refuse ... without the concurrence of an attorney, but only if the request ...
and the child's response to that request is videotaped." (§ 51.09 no longer has
a subsection (a).) -/
def d_mayDecideWithoutAttorney (x : Custody) (s : Specimen) (requestAndResponseTaped : Bool) :
    Bool :=
  x.groundsAlcoholDriving && s == .breath && requestAndResponseTaped

/-- (d): the videotape "must be maintained until the disposition of any
proceeding against the child relating to the arrest is final and be made
available to an attorney representing the child during that period". For one such
proceeding, `finalOn` being the day its disposition became final. -/
def d_mustMaintain (finalOn : Option Day) (today : Day) : Bool := !finalOn.any (· ≤ today)

#guard a_permits {} (.release .otherResponsibleAdult true)
#guard !a_permits {} (.release .parent false) && !a_permits {} (.release .someoneElse true)
#guard a_permits { pcNeedForSupervision := true } .bringToDesignatedOfficial &&
  !a_permits {} .bringToDesignatedOfficial
#guard a_permits {} .bringToDetentionFacility
#guard !a_permits {} .bringToSecureDetention && !a_permits {} .bringToMedicalFacility &&
  !a_permits {} .disposeUnder5203
#guard a_permits { schoolInSession := true, isStudent := true }
  (.bringToSchool true (some .campusPeaceOfficer))
#guard !a_permits { schoolInSession := true, isStudent := true }
  (.bringToSchool false (some .principal))
#guard !a_permits { schoolInSession := true, isStudent := true } (.bringToSchool true none)
#guard !a_permits { isStudent := true } (.bringToSchool true (some .principal))

-- A stop at the police station's own office is a breach; a designated
-- processing office is not.
#guard a_complies {} [.processingOffice true] false .bringToDetentionFacility
#guard !a_complies {} [.otherPlace] false .bringToDetentionFacility
#guard !a_complies {} [.processingOffice false] false .bringToDetentionFacility
#guard !a_complies {} [] true .bringToDetentionFacility
#guard a_complies { groundsAlcoholDriving := true } [.specimenSite, .adultProcessingOffice] false
  .bringToDetentionFacility
#guard !a_complies {} [.adultProcessingOffice] false .bringToDetentionFacility

#guard b_complies true true && !b_complies true false
#guard d_mayDecideWithoutAttorney { groundsAlcoholDriving := true } .breath true
#guard !d_mayDecideWithoutAttorney { groundsAlcoholDriving := true } .blood true
#guard !d_mayDecideWithoutAttorney { groundsAlcoholDriving := true } .breath false
#guard d_mustMaintain none (date 2027 1 1) && !d_mustMaintain (some (date 2027 1 1)) (date 2027 1 1)

/-- Without the (c) grounds, the only stop allowed on the way is a designated
juvenile processing office. -/
theorem only_processing_office (x : Custody) (s : Stop) (h : x.groundsAlcoholDriving = false)
    (hs : stopPermitted x s = true) : s = .processingOffice true := by
  cases s <;> simp_all [stopPermitted, c_mayStopAt]

/-! ## § 54.11: release or transfer hearing -/

/-- What brings the person back to court. -/
inductive Referral where
  /-- Transfer to TDCJ, Human Resources Code § 244.014(a). -/
  | transfer244a
  /-- Transfer to TDCJ, Human Resources Code § 244.014(a-1), which the
  department "shall" make and § 54.11 does not name. -/
  | transfer244a1
  /-- The department's request for approval of release under supervision. (a)
  calls it a request "under Section 245.051(d)" and (j) a referral "under
  Section ... 245.051(c)". -/
  | release245
  /-- Release under supervision, Human Resources Code § 152.0016(g). -/
  | release152g
  /-- Transfer to TDCJ, Human Resources Code § 152.0016(j). -/
  | transfer152j
  deriving DecidableEq, Repr

/-- Referred for transfer, as against release. **A choice:** a referral under
§ 244.014(a-1) is heard under § 54.11 as one under § 244.014(a) is, although the
section names only (a) (`CaseLaw.mandatoryTransferReferral`). -/
def isTransfer : Referral → Bool
  | .transfer244a | .transfer244a1 | .transfer152j => true
  | .release245 | .release152g => false

/-- The disposition under which the person was committed. -/
inductive Commitment where
  /-- § 54.04(d)(3). -/
  | s5404d3
  /-- § 54.04(m). -/
  | s5404m
  /-- § 54.05(f). -/
  | s5405f
  | otherDisposition
  deriving DecidableEq, Repr

def determinate (c : Commitment) : Bool := c != .otherDisposition

/-- (a): "the court shall set a time and place for a hearing". For the § 244.014
referral and the § 245.051 request, (a) speaks of a person committed under
§ 54.04(d)(3), 54.04(m) or 54.05(f); for the § 152.0016 referrals it adds no such
condition. -/
def a_mustSetHearing (r : Referral) (c : Commitment) : Bool :=
  match r with
  | .transfer244a | .transfer244a1 | .release245 => determinate c
  | .release152g | .transfer152j => true

#guard a_mustSetHearing .release245 .s5404m && !a_mustSetHearing .transfer244a .otherDisposition

/-- Those (b) lists. -/
inductive Notified where
  /-- (1). -/
  | personConcerned
  /-- (2): "the parents of the person". -/
  | parent
  /-- (3): "any legal custodian of the person", the department or a juvenile
  board or probation department included. -/
  | legalCustodian
  /-- (4). -/
  | prosecutorOffice
  /-- (5): "the victim ..., or a member of the victim's family". -/
  | victimOrFamilyMember
  /-- (6): one who "has filed a written request with the court to be notified of
  a release hearing with respect to the person to be transferred or released
  under supervision". -/
  | writtenRequester
  deriving DecidableEq, Repr

/-- (b): "The court shall notify the following of the time and place of the
hearing". **A choice:** (6), whose request is to be notified "of a release
hearing", is read not to reach a hearing on a transfer referral, and its words
"the person to be transferred or released under supervision" as only the
section's way of naming the person. Those words can also be read to make
"release hearing" mean any hearing under the section
(`CaseLaw.writtenRequesterAtTransfer`). -/
def b_mustNotify (r : Referral) : Notified → Bool
  | .writtenRequester => !isTransfer r
  | _ => true

#guard b_mustNotify .transfer244a .victimOrFamilyMember
-- The second half is the choice made on (6).
#guard b_mustNotify .release245 .writtenRequester && !b_mustNotify .transfer244a .writtenRequester

/-- Someone (b) lists who was not notified. -/
structure Missed where
  who : Notified
  /-- The record reflects that the whereabouts were unknown to the court. -/
  recordShowsWhereaboutsUnknown : Bool := false
  /-- The record reflects "a reasonable effort ... to locate". -/
  recordShowsReasonableEffort : Bool := false
  deriving DecidableEq, Repr

/-- (c): "Except for the person to be transferred or released under supervision
and the prosecuting attorney, the failure to notify ... does not affect the
validity of a hearing" if the record reflects both. -/
def c_excused (m : Missed) : Bool :=
  m.who != .personConcerned && m.who != .prosecutorOffice &&
    m.recordShowsWhereaboutsUnknown && m.recordShowsReasonableEffort

/-- Every failure of notice is one (c) says does not affect validity. `false`
leaves the effect to other law: (c) does not say the hearing is then invalid. -/
def c_validityUnaffected (missed : List Missed) : Bool := missed.all c_excused

#guard c_validityUnaffected [{ who := .parent, recordShowsWhereaboutsUnknown := true
                               recordShowsReasonableEffort := true }]
#guard !c_validityUnaffected [{ who := .parent, recordShowsWhereaboutsUnknown := true }]

/-- Authors of the written matter (d) names. -/
inductive Author where
  | probationOfficer | professionalCourtEmployee
  /-- A guardian ad litem appointed under § 51.11(d). -/
  | guardianAdLitem5111d
  | professionalConsultant | tjjdEmployee | facilityEmployee
  | anotherPerson
  deriving DecidableEq, Repr

/-- (d): "the court may consider written reports and supporting documents from"
these, "in addition to the testimony of witnesses". `some true` for an author
named. `none` for anyone else: the sentence grants and forbids nothing, (d) goes
on to say that "All written matter is admissible in evidence", and (k) lets the
court consider the recommendations of the county juvenile board and the prosecuting
attorney, who are not among these authors. -/
def d_mayConsiderReport (a : Author) : Option Bool :=
  if a == .anotherPerson then none else some true

/-- (d): "On or before the fifth day before the date of the hearing, the court
shall provide the attorney ... with access to all written matter to be
considered". **A choice:** not moved off a weekend or holiday
(`CaseLaw.countingBackOverWeekend`). -/
def d_accessTimely (access hearing : Day) : Bool := access.plus 5 ≤ hearing

/-- (d): "All written matter is admissible in evidence at the hearing." **A
choice:** read with the sentence before it as the written matter "to be
considered by the court" (`CaseLaw.whichWrittenMatter`). `some true` for such
matter; `none` for other writings, of which the sentence so read says nothing. -/
def d_admissibleInEvidence (writtenMatterToBeConsidered : Bool) : Option Bool :=
  if writtenMatterToBeConsidered then some true else none

#guard d_mayConsiderReport .guardianAdLitem5111d == some true
#guard d_mayConsiderReport .anotherPerson == none
#guard d_admissibleInEvidence true == some true && d_admissibleInEvidence false == none
#guard d_accessTimely (date 2027 6 20) (date 2027 6 25) && !d_accessTimely (date 2027 6 21) (date 2027 6 25)

/-- The rights (e) names, and one it does not. -/
inductive HearingRight where
  | attorney | examineWitnesses | presentEvidence | oralArgument
  /-- "previous examination of all reports on and evaluations and examinations
  of or relating to him that may be used in the hearing". -/
  | previousExaminationOfReports
  /-- A jury, which (e) does not list. -/
  | jury
  deriving DecidableEq, Repr

/-- (e): the rights the person "is entitled to" under this subsection. -/
def e_entitled (r : HearingRight) : Bool := r != .jury

#guard e_entitled .oralArgument && !e_entitled .jury

/-- (f): "open to the public unless the person ... waives a public hearing with
the consent of his attorney and the court". -/
def f_openToPublic (waives attorneyConsents courtConsents : Bool) : Bool :=
  !(waives && attorneyConsents && courtConsents)

#guard f_openToPublic true true false && f_openToPublic false true true &&
  !f_openToPublic true true true

inductive RecordedBy where
  | courtReporter | audioTape | videoTape | notRecorded
  deriving DecidableEq, Repr

/-- (g): "must be recorded by a court reporter or by audio or video tape
recording". -/
def g_recordedProperly (m : RecordedBy) : Bool := m != .notRecorded

/-- (g): retained "for at least two years after the date of the final
determination": through the second anniversary. -/
def g_mustRetain (finalDetermination today : Day) : Bool :=
  today ≤ plusYears finalDetermination 2

#guard g_recordedProperly .videoTape && !g_recordedProperly .notRecorded
#guard g_mustRetain (date 2027 3 1) (date 2029 3 1) && !g_mustRetain (date 2027 3 1) (date 2029 3 2)

/-- (h): "shall be held not later than the 60th day after the date the court
receives the referral", for a referral under § 152.0016(j) or 244.014(a) (and,
by the choice of `isTransfer`, (a-1)): the last day, moved off a Saturday, Sunday
or legal holiday by Gov't Code § 311.014(b). `none` for a release hearing, for
which (h) sets no day. -/
def h_lastDay (r : Referral) (received : Day) (holiday : Holidays := noHolidays) : Option Day :=
  if isTransfer r then some ((received.plus 60).rollPast fun d => isWeekend d || holiday d)
  else none

/-- (h): the hearing is not late. -/
def h_timely (r : Referral) (received held : Day) (holiday : Holidays := noHolidays) : Bool :=
  (h_lastDay r received holiday).all (held ≤ ·)

-- Received Monday 1 March 2027: day 60 is Friday 30 April.
#guard h_lastDay .transfer244a (date 2027 3 1) == some (date 2027 4 30)
#guard h_timely .transfer244a (date 2027 3 1) (date 2027 4 30) &&
  !h_timely .transfer244a (date 2027 3 1) (date 2027 5 1)
-- Received Tuesday 2 March: day 60 is Saturday 1 May, so Monday the 3rd.
#guard h_lastDay .transfer152j (date 2027 3 2) == some (date 2027 5 3)
#guard h_lastDay .release245 (date 2027 3 1) == none

/-- The orders (i) and (j) name. -/
inductive Order where
  /-- (i)(1): return to the department or facility. -/
  | returnToCommitment
  /-- (i)(2): transfer to TDCJ "for the completion of the person's sentence". -/
  | transferToTdcj
  /-- (j)(1): return "with approval for the release of the person under supervision". -/
  | returnApprovingRelease
  /-- (j)(2): return without that approval. -/
  | returnRefusingRelease
  deriving DecidableEq, Repr

/-- (i) and (j): "the court may, as applicable, order" these. -/
def mayOrder (r : Referral) : Order → Bool
  | .returnToCommitment | .transferToTdcj => isTransfer r
  | .returnApprovingRelease | .returnRefusingRelease => !isTransfer r

#guard mayOrder .transfer244a .transferToTdcj && !mayOrder .release245 .transferToTdcj
#guard mayOrder .release152g .returnApprovingRelease && !mayOrder .transfer152j .returnApprovingRelease

/-- The matters (k) names. -/
inductive Factor where
  | experiencesAndCharacterBeforeAndAfterCommitment
  | natureOfOffenseAndManner
  | abilityToContributeToSociety
  | protectionOfVictimOrFamily
  | recommendations
  | bestInterestsOfPerson
  | anyOther (relevant : Bool)
  deriving DecidableEq, Repr

/-- (k): "the court may consider" each of these "and any other factor relevant to
the issue to be decided". -/
def k_mayConsider : Factor → Bool
  | .anyOther relevant => relevant
  | _ => true

#guard k_mayConsider .natureOfOffenseAndManner && !k_mayConsider (.anyOther false)

inductive DetentionPlace where
  /-- "a certified juvenile detention facility". -/
  | certifiedJuvenileFacility
  /-- "an appropriate county facility for the detention of adults accused of
  criminal offenses", without bond. -/
  | countyAdultFacility
  | otherPlace
  deriving DecidableEq, Repr

/-- (l): "Pending the conclusion of a transfer hearing, the juvenile court shall
order that the person who is referred for transfer be detained in a certified
juvenile detention facility"; "[i]f the person is at least 17 years of age", it
"may order" the county adult facility. Whether the court may order this place;
`none` for a release referral, of which (l) says nothing. -/
def l_mayDetainAt (r : Referral) (age : Nat) (place : DetentionPlace) : Option Bool :=
  if isTransfer r then
    some (match place with
      | .certifiedJuvenileFacility => true
      | .countyAdultFacility => 17 ≤ age
      | .otherPlace => false)
  else none

#guard l_mayDetainAt .transfer244a 16 .countyAdultFacility == some false
#guard l_mayDetainAt .transfer244a 17 .countyAdultFacility == some true
#guard l_mayDetainAt .transfer152j 19 .certifiedJuvenileFacility == some true
#guard l_mayDetainAt .transfer152j 19 .otherPlace == some false
#guard l_mayDetainAt .release245 19 .countyAdultFacility == none

/-- (m): juvenile-facility detention must meet the title's requirements, "except
that, to the extent practicable, the person must be kept separate from children". -/
def m_complies (meetsTitleRequirements separationPracticable keptSeparate : Bool) : Bool :=
  meetsTitleRequirements && (!separationPracticable || keptSeparate)

#guard m_complies true false false && !m_complies true true false && !m_complies false false true

/-- (n): the county sheriff "shall take custody" of a person ordered into a
county facility. -/
def n_sheriffTakesCustody (ordered : DetentionPlace) : Bool := ordered == .countyAdultFacility

#guard n_sheriffTakesCustody .countyAdultFacility && !n_sheriffTakesCustody .certifiedJuvenileFacility

/-- (c) never excuses a failure to notify the person concerned or the prosecutor,
whatever the record shows. -/
theorem person_and_prosecutor_not_excused (m : Missed)
    (h : m.who = .personConcerned ∨ m.who = .prosecutorOffice) : c_excused m = false := by
  rcases h with h | h <;> simp [c_excused, h]

/-- Every referral has an order that grants what was asked and one that refuses
it, and no order serves both kinds of referral. -/
theorem orders_match_referral (r r' : Referral) (o : Order) (h : mayOrder r o = true)
    (h' : mayOrder r' o = true) : isTransfer r = isTransfer r' := by
  cases o <;> simp_all [mayOrder]

/-- No one under 17 is ordered into the county adult facility. -/
theorem no_adult_facility_under_17 (r : Referral) (age : Nat) (h : age < 17) :
    l_mayDetainAt r age .countyAdultFacility ≠ some true := by
  unfold l_mayDetainAt
  split <;> simp <;> omega

/-- A transfer hearing held by the 60th day is timely whatever holidays fall. -/
theorem sixtieth_day_timely (r : Referral) (received : Day) (holiday : Holidays) :
    h_timely r received (received.plus 60) holiday = true := by
  unfold h_timely h_lastDay
  split
  · exact decide_eq_true (Day.le_rollPast _ _ _)
  · rfl

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.FA, "51.03"), (.FA, "51.095"), (.FA, "52.02"), (.FA, "54.11"), (.FA, "51.02"),
   (.FA, "51.08"), (.FA, "51.09"), (.FA, "51.11"), (.FA, "51.12"), (.FA, "52.025"),
   (.FA, "52.03"), (.FA, "53.045"), (.FA, "54.04"), (.FA, "54.05"), (.HR, "244.014"),
   (.HR, "245.051"), (.PE, "42.0601"), (.PE, "43.02"), (.PE, "43.021"), (.PE, "43.261"),
   (.AL, "106.041"), (.HS, "485.001"), (.ED, "37.007"), (.GV, "311.014")]

#guard citesExist cites

/-! ## Questions the text leaves open -/

namespace CaseLaw

def referralBarAndOtherSubdivisions : OpenQuestion where
  sections := [(.FA, "51.03")]
  question := "§ 51.03(f) says conduct described under (b)(1) is not conduct indicating a need \
    for supervision without a referral under § 51.08(b). Does that reach conduct that (b)(3) or \
    (b)(6) also describes, such as an inhalant ordinance violation or a fine-only § 43.261 offense?"
  assumed := "No (`needsSupervision`): (f) holds back only the (b)(1) route; each other \
    subdivision stands on its own."

theorem referralBarAndOtherSubdivisions_settled : Settled referralBarAndOtherSubdivisions := sorry

def refereeWithCourtApproval : OpenQuestion where
  sections := [(.FA, "51.095")]
  question := "§ 51.095(e) lets a referee or master perform a magistrate's duties without the \
    juvenile court's approval if the juvenile board authorized it. May one without that \
    authorization perform them with the court's approval?"
  assumed := "Yes (`e_performsMagistrateDuties`)."

theorem refereeWithCourtApproval_settled : Settled refereeWithCourtApproval := sorry

def magistrateReturnProcedure : OpenQuestion where
  sections := [(.FA, "51.095")]
  question := "Under § 51.095(f), has a magistrate 'use[d] the procedure', so that the statement \
    needs a voluntariness determination, once he asks on the recording for the child's return, \
    even if the child is not returned or the recording is not viewed?"
  assumed := "Yes (`f_satisfied`): the request starts the procedure, and without a determination \
    of voluntariness the statement is not admissible under (a)(5)."

theorem magistrateReturnProcedure_settled : Settled magistrateReturnProcedure := sorry

def returnProcedureBarReach : OpenQuestion where
  sections := [(.FA, "51.095")]
  question := "§ 51.095(f) says that if a magistrate uses its procedure, 'a child's statement is \
    not admissible' unless the magistrate determines that it was voluntary. Does that bar the \
    statement only under (a)(5), which is 'subject to Subsection (f)', or also where (a)(2), (3) \
    or (4) would admit it?"
  assumed := "Only under (a)(5) (`a_admissible`); the other reading is `a_admissibleBroadF`."

theorem returnProcedureBarReach_settled : Settled returnProcedureBarReach := sorry

def writtenRequesterAtTransfer : OpenQuestion where
  sections := [(.FA, "54.11")]
  question := "§ 54.11(b)(6) lists a person who filed a written request 'to be notified of a \
    release hearing with respect to the person to be transferred or released under supervision'. \
    Must that person also be notified of a hearing on a transfer referral?"
  assumed := "No (`b_mustNotify`): 'release hearing' does not take in a transfer hearing."

theorem writtenRequesterAtTransfer_settled : Settled writtenRequesterAtTransfer := sorry

def whichWrittenMatter : OpenQuestion where
  sections := [(.FA, "54.11")]
  question := "§ 54.11(d) says 'All written matter is admissible in evidence at the hearing'. Is \
    that only the written matter to be considered by the court, named in the sentence before, or \
    any writing a party offers?"
  assumed := "The sentence is read to speak of the matter to be considered, and to say nothing of \
    other writings (`d_admissibleInEvidence`)."

theorem whichWrittenMatter_settled : Settled whichWrittenMatter := sorry

def countingBackOverWeekend : OpenQuestion where
  sections := [(.FA, "51.095"), (.FA, "54.11"), (.GV, "311.014")]
  question := "When the 20th day before a proceeding (§ 51.095(a)(5)(D)) or the fifth day before \
    a release or transfer hearing (§ 54.11(d)) is a Saturday, Sunday or legal holiday, does Gov't \
    Code § 311.014(b) move the last day, and which way?"
  assumed := "It is not moved (`a5D`, `d_accessTimely`): the copy or access is due on or before \
    that calendar day."

theorem countingBackOverWeekend_settled : Settled countingBackOverWeekend := sorry

def mandatoryTransferReferral : OpenQuestion where
  sections := [(.FA, "54.11"), (.HR, "244.014")]
  question := "Human Resources Code § 244.014(a-1) requires some transfer referrals; § 54.11(a), \
    (h) and (i) name only referrals under § 244.014(a). Is an (a-1) referral heard under § 54.11, \
    with its notice, 60-day limit and orders?"
  assumed := "Yes (`isTransfer`, `h_lastDay`, `mayOrder`): it is a referral for transfer and is \
    treated as one under (a)."

theorem mandatoryTransferReferral_settled : Settled mandatoryTransferReferral := sorry

end CaseLaw

end TxLaw.Rules.FA.JuvenileProcedure
