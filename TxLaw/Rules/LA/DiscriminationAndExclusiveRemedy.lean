import TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-!
# Labor Code §§ 21.001, 21.051, 408.001, 410.252: purposes of chapter 21,
# discrimination by an employer, the exclusive remedy of workers' compensation,
# and time and venue for judicial review

Written from the official text as downloaded (current through 2025), with the
sections these turn on: §§ 21.002(2), (8), (12), 21.101, 21.103–.106,
21.108–.111, 21.116–.119, 21.125(a) (who is an employer, what "because of" a
trait reaches, and the exceptions); §§ 401.011, 406.032–.034, 406.097,
409.002, 409.004, 501.002–505.002 and Civil Practice and Remedies Code
§ 41.001(11) (coverage, who may sue, public employers, gross negligence); and
Government Code § 311.014 (computing time). Deadlines and damage caps under
chapter 21 are in `LA.EmploymentDiscriminationRemedies`, whose weekly headcounts
(`Workforce`) are used here.

Modelled: the eight purposes; § 21.051(1)–(2) with the definition of
"employer", the limits on each protected trait, the motivating-factor standard
and the exceptions that take a practice outside the ban, with § 21.116's defence
to liability kept apart (`liable`); § 408.001(a)–(d) with
the employee's election under § 406.034(b) and the public employers to which
(b) and (c) do not apply; § 410.252(a)–(d), with the text of (a) before 1
September 2009 (H.B. 4545, 81st Leg.) and of (d) before 1 September 2011
(S.B. 809, 82nd Leg.), each chosen by the date suit was filed.

Courts have answered three of the questions the text leaves open (`CaseLaw`):
§ 408.001(a) does not reach a worker's claim for the employer's own
intentional tort, or a co-worker's own intentional assault (*Medina v.
Herrera*, Tex. 1996), and "a motivating factor" governs every § 21.051 claim
(*Quantum Chemical v. Toennies*, Tex. 2001).

Not modelled: whether a trait was in fact a motive, a disability exists
(§§ 21.002(6), 21.0021) or an injury is work-related (findings); disparate
impact (§§ 21.115, 21.122–.123); § 21.106(b) (a woman affected by pregnancy,
childbirth or a related condition is to be treated like others similar in ability
or inability to work, fringe benefits included: that comparison is not an input,
so only § 21.106(a) is modelled); § 21.102 (seniority, merit, benefit-plan and
production systems, with (b)'s limits on a plan excusing a failure to hire, or
requiring involuntary retirement, because of age) and § 21.112 (standards for
different locations that are not discriminatory on a listed basis); §§ 21.113–.114,
21.120–.121, 21.129; the other unlawful practices (§§ 21.052–.061, 21.1095(c),
21.124, 21.126–.127, 21.141–.142); complaints, suits and remedies. For
§ 408.001: the election-of-remedies doctrine, which *Medina* held may still bar
a worker who took benefits from suing the employer; the waiver of claims by
§ 406.034(a) and the derivative nature of death actions; arbitration, releases
and third-party suits; proof of exemplary damages (CP §§ 41.003–.004); the
Tort Claims Act, which §§ 501.002(d)–505.002(c) leave as the limit on suits
against public employers. For § 410.252: exhaustion, service and intervention
(§§ 410.251, 410.253–.254), and issues reviewed under the Administrative
Procedure Act instead (§ 410.255). The 2003 amendment of § 410.252 (ch. 663)
is not on disk; (b) and (c) are applied as they read now.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.DiscriminationAndExclusiveRemedy

open TxLaw.Rules
open TxLaw.Rules.LA.EmploymentDiscriminationRemedies (Workforce s2585e)

/-! ## 1. § 21.001: purposes

"The general purposes of this chapter are to:" — no rule of conduct, but courts
read the chapter by them. -/

inductive Purpose where
  /-- (1): "provide for the execution of the policies of Title VII of the Civil
  Rights Act of 1964 and its subsequent amendments". -/
  | titleVII
  /-- (2): "identify and create an authority that meets the criteria under 42
  U.S.C. Section 2000e-5(c) and 29 U.S.C. Section 633". -/
  | federalAuthorityCriteria
  /-- (3): "provide for the execution of the policies embodied in Title I of the
  Americans with Disabilities Act of 1990 and its subsequent amendments". -/
  | adaTitleI
  /-- (4): "secure for persons in this state, including persons with
  disabilities, freedom from discrimination in certain employment transactions,
  in order to protect their personal dignity". -/
  | freedomFromDiscrimination
  /-- (5): "make available to the state the full productive capacities of
  persons in this state". -/
  | productiveCapacities
  /-- (6): "avoid domestic strife and unrest in this state". -/
  | avoidStrife
  /-- (7): "preserve the public safety, health, and general welfare". -/
  | publicWelfare
  /-- (8): "promote the interests, rights, and privileges of persons in this
  state". -/
  | personalInterests
  deriving DecidableEq, Repr

/-- § 21.001(1)–(8), in order. -/
def s001 : List Purpose :=
  [.titleVII, .federalAuthorityCriteria, .adaTitleI, .freedomFromDiscrimination,
   .productiveCapacities, .avoidStrife, .publicWelfare, .personalInterests]

/-- The federal laws a purpose names: only (1)–(3) name any. -/
def federalLaws : Purpose → List String
  | .titleVII => ["42 U.S.C. § 2000e et seq."]
  | .federalAuthorityCriteria => ["42 U.S.C. § 2000e-5(c)", "29 U.S.C. § 633"]
  | .adaTitleI => ["42 U.S.C. § 12101 et seq."]
  | _ => []

#guard s001.length = 8
#guard (s001.filter fun p => !(federalLaws p).isEmpty) =
  [.titleVII, .federalAuthorityCriteria, .adaTitleI]

/-- Every purpose is listed. -/
theorem s001_complete (p : Purpose) : p ∈ s001 := by cases p <;> simp [s001]

/-! ## 2. § 21.051: discrimination by an employer -/

/-- The seven bases § 21.051 lists. -/
inductive Trait where
  | race | color | disability | religion | sex | nationalOrigin | age
  deriving DecidableEq, Repr

/-- What moved the employer, as the facts show it, before the definitions of
Subchapter C say which listed basis it is. -/
inductive Motive where
  /-- One of the listed bases itself. -/
  | listed (t : Trait)
  /-- § 21.106(a): "pregnancy, childbirth, or a related medical condition". -/
  | pregnancy
  /-- § 21.1095(b): "an employee's hair texture or protective hairstyle commonly
  or historically associated with race". -/
  | hairTextureOrStyle
  /-- § 21.110: "the national origin of an ancestor". -/
  | ancestorNationalOrigin
  /-- § 21.108: "any aspect of religious observance, practice," as opposed to
  belief or affiliation, which an employer is asked to accommodate. -/
  | religiousObservance
  /-- Anything the chapter does not list. -/
  | other
  deriving DecidableEq, Repr

/-- The listed basis a motive is, on the day of the practice. H.B. 567, 88th
Leg., § 5: § 21.1095 "applies only to an unlawful employment practice that
occurs on or after" 1 September 2023. Before then this section supplies
nothing; whether a hair rule was race discrimination is then a finding
(`.listed .race`). **A choice:** (b) says "an employee's hair texture", and
§ 21.002(7) defines "employee" as one employed by an employer, but it is applied
whatever the individual's `Standing`, so a refusal to hire an applicant is reached
(`CaseLaw.hairTextureBeyondEmployees`). -/
def basisOf (occurred : Day) : Motive → Option Trait
  | .listed t => some t
  | .pregnancy => some .sex
  | .hairTextureOrStyle => if date 2023 9 1 ≤ occurred then some .race else none
  | .ancestorNationalOrigin => some .nationalOrigin
  | .religiousObservance => some .religion
  | .other => none

/-- § 21.002(8): who may be an "employer". -/
inductive EmployerKind where
  /-- (A): "a person who is engaged in an industry affecting commerce and who has
  15 or more employees for each working day in each of 20 or more calendar weeks
  in the current or preceding calendar year". Each weekly figure is the fewest
  employed on any working day of that week. -/
  | person (affectsCommerce : Bool) (weeks : Workforce)
  /-- (B): "an agent of a person described by Paragraph (A)"; the facts are the
  principal's. -/
  | agentOfPerson (affectsCommerce : Bool) (weeks : Workforce)
  /-- (C): "an individual elected to public office in this state or a political
  subdivision of this state". -/
  | electedOfficial
  /-- (D): "a county, municipality, state agency, or state instrumentality,
  regardless of the number of individuals employed". -/
  | county | municipality | stateAgency | stateInstrumentality
  deriving DecidableEq, Repr

/-- (8)(A). -/
def s002_8A (affectsCommerce : Bool) (w : Workforce) : Bool :=
  affectsCommerce && s2585e w fun n => 15 ≤ n

/-- § 21.002(8). -/
def isEmployer : EmployerKind → Bool
  | .person c w | .agentOfPerson c w => s002_8A c w
  | .electedOfficial | .county | .municipality | .stateAgency | .stateInstrumentality => true

/-- The individual the practice concerns. -/
inductive Standing where
  | applicant | employee | otherIndividual
  deriving DecidableEq, Repr

/-- What the employer did. -/
inductive Action where
  /-- (1): "fails or refuses to hire an individual". -/
  | refusesToHire
  /-- (1): "discharges an individual". -/
  | discharges
  /-- (1): "discriminates in any other manner against an individual in
  connection with compensation or the terms, conditions, or privileges of
  employment"; the field is that connection. -/
  | otherDiscrimination (inCompensationTermsOrPrivileges : Bool)
  /-- (2): "limits, segregates, or classifies ... in a manner that would deprive
  or tend to deprive an individual of any employment opportunity or adversely
  affect in any other manner the status of an employee".
  The last field records that the same classification also discriminates against
  the individual in connection with compensation, terms, conditions or
  privileges, so that (1) reaches it too. -/
  | classifies (wouldDepriveOpportunity adverselyAffectsEmployeeStatus : Bool)
      (alsoDiscriminatesInTerms : Bool := false)
  deriving DecidableEq, Repr

/-- § 21.051(1). -/
def s051_1 : Action → Bool
  | .refusesToHire | .discharges => true
  | .otherDiscrimination connected => connected
  | .classifies _ _ connected => connected

/-- § 21.051(2): the one limited, segregated or classified is "an employee or
applicant for employment"; either effect is enough. -/
def s051_2 (who : Standing) : Action → Bool
  | .classifies deprives affects _ =>
    (who == .employee || who == .applicant) && (deprives || affects)
  | _ => false

/-- § 21.109(a) names "a religious corporation, association, society, or
educational institution or an educational organization operated, supervised, or
controlled" by one; (b) names only the first three. -/
inductive ReligiousOrg where
  | corporationAssociationOrSociety
  | educationalInstitutionOrOrganization
  deriving DecidableEq, Repr

/-- § 21.002(2) and § 21.119. -/
structure Bfoq where
  /-- § 21.119: which of "disability, religion, sex, national origin, or age" is
  the qualification. -/
  qualification : Trait
  /-- § 21.002(2)(A): "reasonably related to the satisfactory performance of the
  duties of a job". -/
  relatedToPerformance : Bool
  /-- § 21.002(2)(B): "a factual basis exists for the belief that no person of an
  excluded group would be able to satisfactorily perform the duties of the job
  with safety or efficiency". -/
  factualBasis : Bool
  /-- § 21.119: "reasonably necessary to the normal operation of the particular
  business or enterprise". -/
  necessaryToOperation : Bool
  deriving DecidableEq, Repr

/-- § 21.103: a compulsory retirement. -/
structure Retirement where
  /-- (2): completed years, just before retirement, "in a bona fide executive or
  high policy-making position". -/
  yearsInExecutivePosition : Nat
  /-- (3): the benefit is "immediate, nonforfeitable". -/
  immediateNonforfeitable : Bool
  /-- (3): the aggregate "annual retirement benefit" from the employer's plans. -/
  annualBenefit : Cents
  deriving DecidableEq, Repr

/-- The facts the exceptions in Subchapter C ask about. -/
structure Exceptions where
  /-- § 21.111: "the employment of a person outside this state". -/
  employedOutsideState : Bool := false
  /-- § 21.116(a): "performed in good faith and in conformity with and in
  reliance on a written interpretation or opinion of the commission". The
  respondent pleads and proves it, (b). -/
  goodFaithReliance : Bool := false
  inConformity : Bool := false
  writtenCommissionOpinion : Bool := false
  /-- § 21.117: "employment of an individual by the individual's parent, spouse,
  or child". -/
  employerIsParentSpouseOrChild : Bool := false
  /-- § 21.118: "participating on September 23, 1983, in a statewide hometown
  plan approved by the United States Department of Labor". -/
  hometownPlanParticipant : Bool := false
  /-- § 21.109: the employer, if religious. -/
  religiousOrg : Option ReligiousOrg := none
  /-- § 21.109(a): "limiting employment or giving a preference to members of the
  same religion". -/
  prefersOwnReligion : Bool := false
  /-- § 21.109(b): "employment of an individual of a particular religion ... to
  perform work connected with the performance of religious activities". -/
  religiousActivitiesWork : Bool := false
  /-- § 21.119. -/
  bfoq : Option Bfoq := none
  /-- § 21.103: set when the discharge is a compulsory retirement. -/
  compulsoryRetirement : Option Retirement := none
  /-- § 21.104: "imposing a minimum or maximum age requirement for peace
  officers or fire fighters". -/
  peaceOfficerOrFireFighterAgeRequirement : Bool := false
  deriving DecidableEq, Repr

/-- One practice toward one individual, for one motive. -/
structure Practice where
  employer : EmployerKind
  who : Standing := .employee
  action : Action
  motive : Motive
  /-- The day of the practice. -/
  occurred : Day
  /-- § 21.125(a): "the complainant demonstrates that" the basis "was a
  motivating factor for an employment practice, even if other factors also
  motivated the practice". -/
  motivatingFactor : Bool
  /-- § 21.125(a): "unless" the basis "is combined with objective job-related
  factors to attain diversity in the employer's work force". -/
  combinedForDiversity : Bool := false
  /-- The individual's age in completed years. § 21.101. -/
  age : Nat := 0
  /-- § 21.105: the condition impairs "an individual's ability to reasonably
  perform a job". -/
  impairsAbility : Bool := false
  /-- § 21.108: the "employer demonstrates that the employer is unable
  reasonably to accommodate the religious observance or practice ... without
  undue hardship". -/
  cannotAccommodate : Bool := false
  ex : Exceptions := {}
  deriving DecidableEq, Repr

/-- § 21.101: age counts "only" for "an individual 40 years of age or older". -/
def s101 (age : Nat) : Bool := 40 ≤ age

/-- Do Subchapter C's limits let this basis count here? § 21.101 (age),
§ 21.105 (disability), § 21.108 (observance an employer cannot accommodate). -/
def counts (p : Practice) : Trait → Bool
  | .age => s101 p.age
  | .disability => !p.impairsAbility
  | .religion => !(p.motive == .religiousObservance && p.cannotAccommodate)
  | _ => true

/-- "Because of": the listed basis § 21.125(a) establishes, if any. -/
def becauseOf (p : Practice) : Option Trait :=
  if p.motivatingFactor && !p.combinedForDiversity then
    (basisOf p.occurred p.motive).filter (counts p)
  else none

/-- § 21.109(a). -/
def s109a (p : Practice) (t : Trait) : Bool :=
  p.ex.religiousOrg.isSome && p.ex.prefersOwnReligion && t == .religion

/-- § 21.109(b): "Subchapter B does not apply". **A choice:** the words are not
limited to discrimination by religion, so no basis is left. -/
def s109b (p : Practice) : Bool :=
  p.ex.religiousOrg == some .corporationAssociationOrSociety && p.ex.religiousActivitiesWork

/-- § 21.119: "disability, religion, sex, national origin, or age" (not race or
color) as a bona fide occupational qualification, for "(1) an employer hiring and
employing an employee". The basis excused is the one that is the qualification: a
qualification of sex does not excuse discrimination because of age. **A choice:**
that reaches who is hired and who stays (refusal to hire, discharge), not pay,
terms or classification. -/
def s119 (p : Practice) (t : Trait) : Bool :=
  (match p.ex.bfoq with
    | some b => b.qualification == t && b.relatedToPerformance && b.factualBasis &&
        b.necessaryToOperation
    | none => false) &&
  (match t with
    | .disability | .religion | .sex | .nationalOrigin | .age => true
    | .race | .color => false) &&
  (p.action == .refusesToHire || p.action == .discharges)

/-- § 21.103(1)–(3): "at least 65", two years in the position, and a benefit of
"at least $27,000". **A choice:** it excuses retirement on the basis of age only
(the section's heading and § 21.102(b)), though its words, "This chapter does
not prohibit the compulsory retirement of", name no basis. -/
def s103 (p : Practice) (t : Trait) : Bool :=
  t == .age && p.action == .discharges &&
  match p.ex.compulsoryRetirement with
  | some r => 65 ≤ p.age && 2 ≤ r.yearsInExecutivePosition && r.immediateNonforfeitable &&
      27_000_00 ≤ r.annualBenefit
  | none => false

/-- § 21.104. -/
def s104 (p : Practice) (t : Trait) : Bool :=
  t == .age && p.ex.peaceOfficerOrFireFighterAgeRequirement

/-- § 21.116(a): "A person is not liable for an unlawful employment practice
performed in good faith" and so on. A defence to liability, not an exception to
the practice being unlawful: see `liable`. -/
def s116 (e : Exceptions) : Bool :=
  e.goodFaithReliance && e.inConformity && e.writtenCommissionOpinion

/-- Is the practice, on basis `t`, taken out of the ban? §§ 21.103, 21.104,
21.109, 21.111, 21.117–.119. -/
def excepted (p : Practice) (t : Trait) : Bool :=
  p.ex.employedOutsideState || p.ex.employerIsParentSpouseOrChild ||
  p.ex.hometownPlanParticipant || s109a p t || s109b p || s119 p t || s103 p t || s104 p t

/-- **§ 21.051**: "An employer commits an unlawful employment practice if because
of race, color, disability, religion, sex, national origin, or age the employer"
does what (1) or (2) describes. -/
def s051 (p : Practice) : Bool :=
  isEmployer p.employer && (s051_1 p.action || s051_2 p.who p.action) &&
  match becauseOf p with
  | some t => !excepted p t
  | none => false

/-- Is the employer liable for the practice: it is unlawful under § 21.051 and
the § 21.116 defence, which the respondent pleads and proves, is not made out. -/
def liable (p : Practice) : Bool := s051 p && !s116 p.ex

/-- 15 on each working day for 20 weeks of this year. -/
def twentyWeeks : Workforce := { current := List.replicate 20 15 }

/-- A discharge in 2025 by a private employer of that size, sex a motivating factor. -/
def discharge : Practice :=
  { employer := .person true twentyWeeks, action := .discharges, motive := .listed .sex,
    occurred := date 2025 6 2, motivatingFactor := true }

#guard s051 discharge
-- 19 weeks, or 14 employees, is not enough; a county needs neither.
#guard !isEmployer (.person true { current := List.replicate 19 15 })
#guard !isEmployer (.person true { current := List.replicate 52 14 })
#guard !isEmployer (.person true { current := List.replicate 10 15, preceding := List.replicate 10 15 })
#guard isEmployer .county && isEmployer (.agentOfPerson true twentyWeeks)
#guard !s051 { discharge with motivatingFactor := false }
#guard !s051 { discharge with combinedForDiversity := true }
#guard s051 { discharge with motive := .pregnancy }
#guard !s051 { discharge with motive := .other }
#guard !s051 { discharge with motive := .listed .age, age := 39 }
#guard s051 { discharge with motive := .listed .age, age := 40 }
#guard !s051 { discharge with motive := .listed .disability, impairsAbility := true }
#guard s051 { discharge with motive := .religiousObservance }
#guard !s051 { discharge with motive := .religiousObservance, cannotAccommodate := true }
#guard s051 { discharge with motive := .listed .religion, cannotAccommodate := true }
#guard s051 { discharge with motive := .hairTextureOrStyle, occurred := date 2023 9 1 }
#guard !s051 { discharge with motive := .hairTextureOrStyle, occurred := date 2023 8 31 }
#guard s051 { discharge with
  who := .applicant, action := .refusesToHire, motive := .hairTextureOrStyle }
#guard s051 { discharge with action := .otherDiscrimination true }
#guard !s051 { discharge with action := .otherDiscrimination false }
#guard s051 { discharge with who := .applicant, action := .classifies true false }
#guard !s051 { discharge with who := .otherIndividual, action := .classifies true true }
#guard s051 { discharge with who := .otherIndividual, action := .classifies true true true }
#guard !s051 { discharge with ex := { employerIsParentSpouseOrChild := true } }
#guard !s051 { discharge with ex := { bfoq := some ⟨.sex, true, true, true⟩ } }
#guard s051 { discharge with ex := { bfoq := some ⟨.sex, true, false, true⟩ } }
#guard s051 { discharge with
  action := .otherDiscrimination true, ex := { bfoq := some ⟨.sex, true, true, true⟩ } }
-- A qualification of sex is no defence to a discharge because of age.
#guard s051 { discharge with
  motive := .listed .age, age := 50, ex := { bfoq := some ⟨.sex, true, true, true⟩ } }
#guard !s051 { discharge with
  motive := .listed .religion,
  ex := { religiousOrg := some .educationalInstitutionOrOrganization, prefersOwnReligion := true } }
#guard !s051 { discharge with
  motive := .listed .age, age := 65,
  ex := { compulsoryRetirement := some ⟨2, true, 27_000_00⟩ } }
#guard s051 { discharge with
  motive := .listed .age, age := 65,
  ex := { compulsoryRetirement := some ⟨2, true, 26_999_99⟩ } }
#guard !s051 { discharge with ex := { employedOutsideState := true } }
#guard !s051 { discharge with ex := { hometownPlanParticipant := true } }
#guard liable discharge
-- § 21.116: the practice is still unlawful, but there is no liability.
#guard s051 { discharge with ex :=
  { goodFaithReliance := true, inConformity := true, writtenCommissionOpinion := true } }
#guard !liable { discharge with ex :=
  { goodFaithReliance := true, inConformity := true, writtenCommissionOpinion := true } }
#guard liable { discharge with ex := { goodFaithReliance := true, inConformity := true } }
-- § 21.109(b) takes sex out too, for a church; not for a religious school.
#guard !s051 { discharge with ex :=
  { religiousOrg := some .corporationAssociationOrSociety, religiousActivitiesWork := true } }
#guard s051 { discharge with ex :=
  { religiousOrg := some .educationalInstitutionOrOrganization, religiousActivitiesWork := true } }
#guard !s051 { discharge with
  motive := .listed .age, age := 45, ex := { peaceOfficerOrFireFighterAgeRequirement := true } }

/-- **The ban needs a demonstrated motivating factor.** -/
theorem no_motive_no_violation (p : Practice) (h : p.motivatingFactor = false) :
    s051 p = false := by
  simp [s051, becauseOf, h]

/-- **Reliance on the commission does not make a practice lawful**: the facts
§ 21.116 asks change liability only. -/
theorem reliance_leaves_practice_unlawful (p : Practice) (g c w : Bool) :
    s051 { p with ex := { p.ex with
      goodFaithReliance := g, inConformity := c, writtenCommissionOpinion := w } } = s051 p := rfl

/-- **Age under 40 is not a basis**, whichever way the employer leaned. -/
theorem under_forty (p : Practice) (hm : p.motive = .listed .age) (h : p.age < 40) :
    s051 p = false := by
  have : ¬ 40 ≤ p.age := by omega
  cases hf : p.motivatingFactor <;> cases hd : p.combinedForDiversity <;>
    simp [s051, becauseOf, basisOf, counts, s101, Option.filter, hm, hf, hd, this]

/-- **An occupational qualification excuses its own basis only.** -/
theorem bfoq_only_its_own_basis (p : Practice) (b : Bfoq) (t : Trait)
    (h : p.ex.bfoq = some b) (ht : b.qualification ≠ t) : s119 p t = false := by
  simp [s119, h, ht]

/-- **No occupational qualification excuses race or color.** -/
theorem no_bfoq_for_race_or_color (p : Practice) :
    s119 p .race = false ∧ s119 p .color = false := by simp [s119]

/-- **(1) and (2) are not exclusive.** Segregating employees into job classes on
worse terms is within both; either is enough. -/
theorem limbs_overlap : ∃ a, s051_1 a = true ∧ s051_2 .employee a = true :=
  ⟨.classifies true true true, by decide⟩

/-- **A governmental employer is covered at any size.** -/
theorem public_employer_any_size :
    ∀ k ∈ [EmployerKind.county, .municipality, .stateAgency, .stateInstrumentality],
      isEmployer k = true := by decide

/-! ## 3. § 408.001: exclusive remedy and exemplary damages -/

/-- The employer, by the chapter that provides its coverage. §§ 501.002(a)(6),
502.002(a)(6), 503.002(a)(6), 504.002(a)(6) and 505.002(a)(6) each apply
Chapter 408 "other than Sections 408.001(b) and (c)". -/
inductive Entity where
  /-- Subtitle A alone. -/
  | privateEmployer
  /-- Ch. 501, state employees. -/
  | stateAgency
  /-- Ch. 502, The Texas A&M University System. -/
  | aAndMSystem
  /-- Ch. 503, The University of Texas System. -/
  | utSystem
  /-- Ch. 504. -/
  | politicalSubdivision
  /-- Ch. 505, the Texas Department of Transportation. -/
  | txdot
  deriving DecidableEq, Repr

/-- Is § 406.034 among the provisions that apply? §§ 502.002(a)(5) and
503.002(a)(5) leave it out, and § 504.002(a)(5) excludes it by number;
§§ 501.002(a)(5) and 505.002(a)(5) bring in Subchapter B of chapter 406. -/
def electionAvailable : Entity → Bool
  | .privateEmployer | .stateAgency | .txdot => true
  | .aAndMSystem | .utSystem | .politicalSubdivision => false

/-- The facts of the employee's coverage. -/
structure Coverage where
  entity : Entity := .privateEmployer
  /-- The employer has workers' compensation insurance coverage (§ 401.011(44)). -/
  employerHasCoverage : Bool
  /-- § 406.097(a): an owner or officer "specifically excluded from coverage
  through an endorsement". -/
  excludedByEndorsement : Bool := false
  /-- § 406.034(b)(1): the day the employee "begins the employment". -/
  hired : Day
  /-- The employer was a covered employer then. -/
  coveredAtHire : Bool := true
  /-- § 406.034(b)(2): the day the employee "receives written notice from the
  employer that the employer has obtained" coverage. -/
  coverageNoticeReceived : Option Day := none
  /-- § 406.034(b): the day the employee notified the employer "in writing that
  the employee waives coverage ... and retains all rights of action under common
  law". -/
  retentionNotice : Option Day := none
  deriving DecidableEq, Repr

/-- The day from which § 406.034(b)'s five days run; `none` if they have not
started. -/
def electionStart (c : Coverage) : Option Day :=
  if c.coveredAtHire then some c.hired else c.coverageNoticeReceived

/-- § 406.034(b): "not later than the fifth day after" that day, extended past
a weekend or holiday (Gov't Code § 311.014(b)). -/
def s034b (holiday : Holidays) (c : Coverage) : Bool :=
  electionAvailable c.entity &&
  match c.retentionNotice, electionStart c with
  | some n, some s => n ≤ (s.plus 5).rollPast fun d => isWeekend d || holiday d
  | some _, none => true
  | none, _ => false

/-- "An employee covered by workers' compensation insurance coverage". -/
def covered (holiday : Holidays) (c : Coverage) : Bool :=
  c.employerHasCoverage && !c.excludedByEndorsement && !s034b holiday c

/-- Who sues. -/
structure Claimant where
  /-- The employee, or a suit brought in the employee's own right (§ 408.002:
  the action survives). -/
  inEmployeesRight : Bool := false
  /-- § 401.011(29): "a person entitled to receive a death benefit". -/
  legalBeneficiary : Bool := false
  /-- (b): "the surviving spouse". -/
  survivingSpouse : Bool := false
  /-- (b): "heirs of the body". -/
  heirOfBody : Bool := false
  deriving DecidableEq, Repr

/-- Who is sued. -/
inductive Defendant where
  | employer
  | agentOfEmployer
  | employeeOfEmployer
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

inductive Damages where
  | actual | exemplary
  deriving DecidableEq, Repr

/-- (c): "gross negligence" as in Civil Practice and Remedies Code
§ 41.001(11). -/
structure GrossNegligence where
  /-- (A): "viewed objectively from the standpoint of the actor at the time of
  its occurrence involves an extreme degree of risk". -/
  extremeRisk : Bool := false
  /-- (B): "actual, subjective awareness of the risk involved". -/
  actualAwareness : Bool := false
  /-- (B): "nevertheless proceeds with conscious indifference to the rights,
  safety, or welfare of others". -/
  consciousIndifference : Bool := false
  deriving DecidableEq, Repr

/-- § 408.001(c): both (A) and (B). -/
def s001c (g : GrossNegligence) : Bool :=
  g.extremeRisk && g.actualAwareness && g.consciousIndifference

/-- (d): the sections under which the injury may have been held noncompensable. -/
inductive Noncompensable where
  | s406_032 | s409_002 | s409_004
  deriving DecidableEq, Repr

/-- A claim for the death of, or an injury to, an employee. -/
structure Claim where
  coverage : Coverage
  claimant : Claimant
  defendant : Defendant := .employer
  damages : Damages := .actual
  /-- The employee died of the injury. -/
  died : Bool := false
  /-- The injury, or the death, is work-related (§ 401.011(10), (12)). -/
  workRelated : Bool := true
  /-- (b): the death was "caused by an intentional act or omission of the
  employer". -/
  employerIntentionalAct : Bool := false
  /-- (b), (c): "the employer's gross negligence". -/
  employerNegligence : GrossNegligence := {}
  /-- The defendant itself meant the injury: for the employer, a tort
  attributable directly to it; for a co-employee, that person's own intentional
  assault. A finding (*Medina*). -/
  defendantIntendedInjury : Bool := false
  /-- (d): a determination that the injury is noncompensable. -/
  noncompensable : Option Noncompensable := none
  deriving DecidableEq, Repr

/-- § 408.001(a), its words alone: "Recovery of workers' compensation benefits is
the exclusive remedy of an employee covered by workers' compensation insurance
coverage or a legal beneficiary against the employer or an agent or employee of
the employer for the death of or a work-related injury sustained by the
employee." `true`: the words reach the claim. **A choice:** "work-related"
governs the death as well as the injury. -/
def s001a (holiday : Holidays) (c : Claim) : Bool :=
  covered holiday c.coverage &&
  (c.claimant.inEmployeesRight || c.claimant.legalBeneficiary) &&
  (c.defendant != .other) && c.workRelated

/-- § 408.001(b): "This section does not prohibit the recovery of exemplary
damages by the surviving spouse or heirs of the body of a deceased employee whose
death was caused by an intentional act or omission of the employer or by the
employer's gross negligence." Not for a public employer (`Entity`). **A
choice:** the exception is for a claim against the employer, not against an
agent or employee. -/
def s001b (c : Claim) : Bool :=
  c.coverage.entity == .privateEmployer && c.damages == .exemplary && c.died &&
  (c.claimant.survivingSpouse || c.claimant.heirOfBody) && c.defendant == .employer &&
  (c.employerIntentionalAct || s001c c.employerNegligence)

/-- What *Medina v. Herrera* takes out of (a): a living worker's claim against
the employer for the employer's own intentional tort, or against a co-worker for
that co-worker's own intentional assault (`CaseLaw.employerIntentionalTort_ruling`,
`CaseLaw.coworkerIntentionalAssault_ruling`).

*Medina* was a living worker's suit against an employee and an employer. **A
choice:** it is not carried further, so (a)'s words still bar a claim after the
worker's death, survival action included, even where the intent to injure was the
co-worker's (`CaseLaw.coworkerIntentionalDeath`; for the employer,
`CaseLaw.intentionalDeathActualDamages`), and a claim against an agent who is not
an employee for the agent's own intentional assault
(`CaseLaw.agentIntentionalAssault`). -/
def medina (c : Claim) : Bool :=
  (c.defendant == .employer || c.defendant == .employeeOfEmployer) &&
  c.claimant.inEmployeesRight && !c.died && c.defendantIntendedInjury

/-- Does § 408.001 bar the claim? (a), less (b) and *Medina*. (d): "A
determination under Section 406.032, 409.002, or 409.004 that a work-related
injury is noncompensable does not adversely affect" (a), so `noncompensable` is
not consulted. `false` says only that this section does not bar it. -/
def barred (holiday : Holidays) (c : Claim) : Bool :=
  s001a holiday c && !s001b c && !medina c

/-- Covered since hire, with no election to retain common-law rights. -/
def subscriber : Coverage := { employerHasCoverage := true, hired := date 2024 1 8 }

/-- The employee's own suit against the employer for an injury. -/
def injurySuit : Claim := { coverage := subscriber, claimant := { inEmployeesRight := true } }

/-- A widow's claim for exemplary damages for a death by gross negligence. -/
def widowSuit : Claim :=
  { coverage := subscriber, claimant := { legalBeneficiary := true, survivingSpouse := true },
    damages := .exemplary, died := true, employerNegligence := ⟨true, true, true⟩ }

#guard barred noHolidays injurySuit
#guard !barred noHolidays { injurySuit with defendant := .other }
#guard barred noHolidays { injurySuit with defendant := .agentOfEmployer }
#guard !barred noHolidays { injurySuit with workRelated := false }
#guard !barred noHolidays { injurySuit with
  coverage := { subscriber with employerHasCoverage := false } }
#guard !barred noHolidays { injurySuit with defendantIntendedInjury := true }
#guard !barred noHolidays { injurySuit with
  defendant := .employeeOfEmployer, defendantIntendedInjury := true }
#guard !barred noHolidays widowSuit
#guard barred noHolidays { widowSuit with damages := .actual }
#guard barred noHolidays { widowSuit with employerNegligence := ⟨true, true, false⟩ }
#guard barred noHolidays { widowSuit with defendant := .employeeOfEmployer }
-- A co-worker who meant to kill, and an agent who meant to injure (choices).
#guard barred noHolidays { widowSuit with
  defendant := .employeeOfEmployer, damages := .actual, employerNegligence := {},
  defendantIntendedInjury := true }
#guard barred noHolidays { injurySuit with
  defendant := .employeeOfEmployer, died := true, defendantIntendedInjury := true }
#guard barred noHolidays { injurySuit with
  defendant := .agentOfEmployer, defendantIntendedInjury := true }
#guard !barred noHolidays { widowSuit with
  employerNegligence := {}, employerIntentionalAct := true }
#guard barred noHolidays { widowSuit with
  coverage := { subscriber with entity := .politicalSubdivision } }
-- § 406.034(b): hired Monday 8 January 2024; the fifth day is Saturday the 13th,
-- extended to Monday the 15th.
#guard s034b noHolidays { subscriber with retentionNotice := some (date 2024 1 15) }
#guard !s034b noHolidays { subscriber with retentionNotice := some (date 2024 1 16) }
#guard !barred noHolidays { injurySuit with
  coverage := { subscriber with retentionNotice := some (date 2024 1 8) } }
-- No election under chapter 504.
#guard !s034b noHolidays { subscriber with
  entity := .politicalSubdivision, retentionNotice := some (date 2024 1 8) }
-- Coverage obtained later: the five days run from the written notice.
#guard s034b noHolidays { subscriber with
  coveredAtHire := false, coverageNoticeReceived := some (date 2025 3 3),
  retentionNotice := some (date 2025 3 10) }

/-- **A noncompensability determination changes nothing.** (d). -/
theorem determination_irrelevant (holiday : Holidays) (c : Claim) (n : Option Noncompensable) :
    barred holiday { c with noncompensable := n } = barred holiday c := rfl

/-- **A nonsubscriber has no bar.** -/
theorem nonsubscriber_not_barred (holiday : Holidays) (c : Claim)
    (h : c.coverage.employerHasCoverage = false) : barred holiday c = false := by
  simp [barred, s001a, covered, h]

/-- **Gross negligence does not help a living employee**: without an intended
injury, every covered claim in the employee's own right for a work-related
injury against the employer or its people is barred, exemplary damages
included. -/
theorem living_employee_barred (holiday : Holidays) (c : Claim)
    (hc : covered holiday c.coverage = true) (he : c.claimant.inEmployeesRight = true)
    (hd : c.defendant ≠ .other) (hw : c.workRelated = true) (hl : c.died = false)
    (hi : c.defendantIntendedInjury = false) : barred holiday c = true := by
  simp [barred, s001a, s001b, medina, hc, he, hd, hw, hl, hi]

/-- **Actual damages for a covered employee's death are barred** to a legal
beneficiary, whatever the employer's fault. -/
theorem death_actual_barred (holiday : Holidays) (c : Claim)
    (hc : covered holiday c.coverage = true) (hb : c.claimant.legalBeneficiary = true)
    (hd : c.defendant ≠ .other) (hw : c.workRelated = true) (hx : c.died = true)
    (ha : c.damages = .actual) : barred holiday c = true := by
  simp [barred, s001a, s001b, medina, hc, hb, hd, hw, hx, ha]

/-- **A public employer has no exemplary-damages exception.** -/
theorem public_no_exception (c : Claim) (h : c.coverage.entity ≠ .privateEmployer) :
    s001b c = false := by simp [s001b, h]

/-- **A legal beneficiary who is neither spouse nor heir of the body**, a
dependent parent say, gets no exemplary damages from a covered employer. -/
theorem parent_beneficiary_barred (holiday : Holidays) :
    barred holiday { widowSuit with claimant := { legalBeneficiary := true } }
      = covered holiday subscriber := by
  simp [barred, s001a, s001b, medina, widowSuit]

/-- **(a) names only the employee and legal beneficiaries.** A parent who is
neither is not within its words, although a dependent widow is: the parent
could ask actual damages that she cannot. -/
theorem non_beneficiary_not_reached (holiday : Holidays) :
    barred holiday { widowSuit with claimant := {}, damages := .actual } = false := by
  simp [barred, s001a, widowSuit]

/-! ## 4. § 410.252: time for filing, and venue -/

/-- The three texts of (a) and (d) this file knows. -/
inductive Version where
  /-- (a): 40th day after the decision was filed; (d): "40-day period". -/
  | former
  /-- H.B. 4545, 81st Leg.: (a) 45th day after mailing; (d) not yet changed. -/
  | v2009
  /-- S.B. 809, 82nd Leg.: (d) "45-day period". -/
  | v2011
  deriving DecidableEq, Repr

/-- H.B. 4545 § 2 applies to a proceeding "initiated ... on or after" 1
September 2009, and S.B. 809 § 6 to "a suit for judicial review filed on or
after" 1 September 2011; earlier ones keep the former law. -/
def Version.since : Version → Day
  | .former => date 1993 9 1
  | .v2009 => date 2009 9 1
  | .v2011 => date 2011 9 1

/-- The text for a suit filed on `filed` (`former` before 1993 too). -/
def versionOf (filed : Day) : Version :=
  (inForceOn Version.since [.former, .v2009, .v2011] filed).getD .former

/-- The days (a) allows. -/
def Version.aDays : Version → Nat
  | .former => 40
  | .v2009 | .v2011 => 45

/-- The days (d) names. -/
def Version.dDays : Version → Nat
  | .former | .v2009 => 40
  | .v2011 => 45

/-- (a): "the mailing date is considered to be the fifth day after the date the
decision of the appeals panel was filed with the division". -/
def mailingDate (decisionFiled : Day) : Day := decisionFiled.plus 5

/-- The day the count starts: the mailing date, or, before 1 September 2009,
"the date on which the decision of the appeals panel was filed". -/
def countFrom : Version → Day → Day
  | .former, filed => filed
  | _, filed => mailingDate filed

/-- The last day of an `n`-day period, extended past a weekend or holiday (Gov't
Code § 311.014(a)–(b)). -/
def periodEnd (holiday : Holidays) (start : Day) (n : Nat) : Day :=
  (start.plus n).rollPast fun d => isWeekend d || holiday d

/-- (a)'s last day, for a suit filed on `suitFiled`. **A choice:** the text is
the one for the day suit is filed, even for a decision filed before it took
effect. -/
def deadline (holiday : Holidays) (decisionFiled suitFiled : Day) : Day :=
  periodEnd holiday (countFrom (versionOf suitFiled) decisionFiled) (versionOf suitFiled).aDays

/-- § 410.252(a): "not later than the 45th day after the date on which the
division mailed the party the decision of the appeals panel". -/
def s252a (holiday : Holidays) (decisionFiled suitFiled : Day) : Bool :=
  suitFiled ≤ deadline holiday decisionFiled suitFiled

/-- A Texas county, by name. -/
abbrev County := String

/-- What (b) asks about the employee. -/
structure Residence where
  /-- (b)(2): "in the case of an occupational disease". -/
  occupationalDisease : Bool := false
  /-- (b)(1): "if the employee is deceased". -/
  deceased : Bool := false
  /-- (b)(1): "the county where the employee resided at the time of the injury". -/
  atInjury : County
  /-- (b)(1): "or death". -/
  atDeath : Option County := none
  /-- (b)(2): "the county where the employee resided on the date disability
  began". -/
  atDisability : Option County := none
  /-- (b)(2): "any county agreed to by the parties". -/
  agreed : List County := []
  deriving DecidableEq, Repr

/-- (b)(1). **A choice:** "at the time of the injury or death, if the employee is
deceased" is the county at injury for every employee, and the county at death
too when the employee has died. -/
def s252b1 (r : Residence) : List County :=
  r.atInjury :: if r.deceased then r.atDeath.toList else []

/-- (b)(2). -/
def s252b2 (r : Residence) : List County := r.atDisability.toList ++ r.agreed

/-- § 410.252(b): where the petition must be filed. **A choice:** an occupational
disease goes by (2) alone, the specific paragraph, and the agreed county is open
only there. -/
def properCounties (r : Residence) : List County :=
  if r.occupationalDisease then s252b2 r else s252b1 r

/-- The other reading of the "or" between (1) and (2): an occupational disease
has both. -/
def bothParagraphs (r : Residence) : List County :=
  s252b1 r ++ if r.occupationalDisease then s252b2 r else []

/-- (c): a suit "filed in a county other than the county described by Subsection
(b)" is transferred, "on determining that [the court] does not have
jurisdiction to render judgment on the merits", to a proper court in a county in
`properCounties`. Notice of the transfer is then owed to the parties. -/
def s252c (r : Residence) (suitCounty : County) (noJurisdiction : Bool) : Bool :=
  !(properCounties r).contains suitCounty && noJurisdiction

/-- (c), last sentence: a transferred suit is "considered for all purposes the
same as if originally filed in the court to which it is transferred", so it is
timely if filed in time where it was first filed. -/
def timelyAfterTransfer (holiday : Holidays) (decisionFiled originallyFiled : Day) : Bool :=
  s252a holiday decisionFiled originallyFiled

/-- § 410.252(d): "If a suit is initially filed within the 45-day period in
Subsection (a), and is transferred under Subsection (c), the suit is considered
to be timely filed". `true`: (d)'s words cover the suit. It is a sufficient
condition; (c) gives the rest (`timelyAfterTransfer`). **A choice:** from 2009
to 2011 the "40-day period" is read as 40 days, though (a) then gave 45. -/
def s252d (holiday : Holidays) (decisionFiled initiallyFiled : Day) : Bool :=
  let v := versionOf initiallyFiled
  initiallyFiled ≤ periodEnd holiday (countFrom v decisionFiled) v.dDays

#guard versionOf (date 2009 8 31) = .former
#guard versionOf (date 2009 9 1) = .v2009
#guard versionOf (date 2011 8 31) = .v2009
#guard versionOf (date 2011 9 1) = .v2011
-- Decision filed 3 March 2025: mailed, by (a), 8 March; 45th day 22 April.
#guard mailingDate (date 2025 3 3) = date 2025 3 8
#guard s252a noHolidays (date 2025 3 3) (date 2025 4 22)
#guard !s252a noHolidays (date 2025 3 3) (date 2025 4 23)
-- Decision filed 7 March 2025: the 45th day is Saturday 26 April, so Monday.
#guard deadline noHolidays (date 2025 3 7) (date 2025 4 28) = date 2025 4 28
-- Former law: 40th day after filing (2 June 2008 plus 40 is Saturday 12 July).
#guard s252a noHolidays (date 2008 6 2) (date 2008 7 14)
#guard !s252a noHolidays (date 2008 6 2) (date 2008 7 15)

/-- A living worker hurt while living in Bexar. -/
def injured : Residence := { atInjury := "Bexar" }

/-- A disease: "injured" (§ 408.007) in Harris, disabled in Galveston. -/
def diseased : Residence :=
  { occupationalDisease := true, atInjury := "Harris", atDisability := some "Galveston",
    agreed := ["Travis"] }

#guard properCounties injured = ["Bexar"]
#guard properCounties { injured with deceased := true, atDeath := some "Comal" } = ["Bexar", "Comal"]
#guard properCounties diseased = ["Galveston", "Travis"]
#guard bothParagraphs diseased = ["Harris", "Galveston", "Travis"]
#guard s252c injured "Travis" true
#guard !s252c injured "Travis" false
#guard !s252c injured "Bexar" true

/-- **A suit filed by the 45th day after the deemed mailing is timely** on or
after 1 September 2009, whatever the calendar holds. -/
theorem timely_by_45th (holiday : Holidays) (d f : Day) (hv : versionOf f ≠ .former)
    (h : f ≤ (mailingDate d).plus 45) : s252a holiday d f = true := by
  have key : f ≤ deadline holiday d f := by
    unfold deadline periodEnd
    cases hc : versionOf f with
    | former => exact absurd hc hv
    | v2009 => exact Nat.le_trans h (Day.le_rollPast _ _ _)
    | v2011 => exact Nat.le_trans h (Day.le_rollPast _ _ _)
  simp [s252a, key]

/-- **(d) and (a) agree except between 1 September 2009 and 31 August 2011.** -/
theorem d_matches_a (holiday : Holidays) (d f : Day) (h : versionOf f ≠ .v2009) :
    s252d holiday d f = s252a holiday d f := by
  unfold s252d s252a deadline
  cases hv : versionOf f with
  | former => rfl
  | v2009 => exact absurd hv h
  | v2011 => rfl

/-- **In those two years (d)'s words stop short of (a)'s period**: a suit filed on
the 45th day after mailing was in time under (a) and (c) but outside (d). -/
theorem former_d_short :
    s252a noHolidays (date 2010 3 1) (date 2010 4 20) = true ∧
    s252d noHolidays (date 2010 3 1) (date 2010 4 20) = false ∧
    timelyAfterTransfer noHolidays (date 2010 3 1) (date 2010 4 20) = true := by decide

/-- **A court that does not find it lacks jurisdiction is not told to transfer.** -/
theorem no_determination_no_transfer (r : Residence) (c : County) : s252c r c false = false := by
  simp [s252c]

/-- **The two readings of (b) differ for an occupational disease.** -/
theorem disease_readings_differ : properCounties diseased ≠ bothParagraphs diseased := by decide

/-! ## 5. Citations -/

def cites : List (Code × String) :=
  [(.LA, "21.001"), (.LA, "21.002"), (.LA, "21.051"), (.LA, "21.101"), (.LA, "21.102"),
   (.LA, "21.103"), (.LA, "21.104"), (.LA, "21.105"), (.LA, "21.106"), (.LA, "21.108"),
   (.LA, "21.109"), (.LA, "21.1095"), (.LA, "21.110"), (.LA, "21.111"), (.LA, "21.112"),
   (.LA, "21.116"), (.LA, "21.117"), (.LA, "21.118"), (.LA, "21.119"), (.LA, "21.125"),
   (.LA, "401.011"), (.LA, "406.032"), (.LA, "406.033"), (.LA, "406.034"), (.LA, "406.097"),
   (.LA, "408.001"), (.LA, "408.002"), (.LA, "408.007"), (.LA, "409.002"), (.LA, "409.004"),
   (.LA, "410.252"), (.LA, "410.255"), (.LA, "501.002"), (.LA, "502.002"), (.LA, "503.002"),
   (.LA, "504.002"), (.LA, "505.002"), (.CP, "41.001"), (.GV, "311.014")]

#guard citesExist cites

/-! ## 6. Open questions -/

namespace CaseLaw

/-- `barred`, through `medina`. -/
def employerIntentionalTort : OpenQuestion where
  sections := [(.LA, "408.001")]
  question := "§ 408.001(a) makes benefits the exclusive remedy against the employer for a \
    work-related injury, with no exception in its words for an injury the employer meant. May \
    the worker sue the employer at common law for its own intentional tort?"
  assumed := "Yes: (a) does not bar a living worker's claim for the employer's own intentional \
    tort (`medina`), though an election of remedies, not modelled, may."

def employerIntentionalTort_ruling : Ruling employerIntentionalTort where
  citation := "Medina v. Herrera, 927 S.W.2d 597, 600, 605 (Tex. 1996)"
  opinion := 1686964
  court := .highest
  words := "As previously discussed, the Workers' Compensation Act does not apply to a worker's \
    intentional tort claim against the employer."
  holding := "Yes. The Labor Code keeps the rule of Middleton: an intentional tort attributable \
    directly to the employer is outside the Act, so § 408.001 does not bar the claim. A worker \
    who has taken benefits for an injury whose coverage is undisputed may still be barred by his \
    election of that remedy, as Medina was."
  changed := true
  currency := "§ 408.001(a) is unchanged since the 1993 codification the opinion cites. The \
    only amendment since the opinion added (d) (2005), on determinations under §§ 406.032, \
    409.002 and 409.004 that an injury is noncompensable, which says nothing about intentional \
    torts."

/-- `barred`, through `medina`. -/
def coworkerIntentionalAssault : OpenQuestion where
  sections := [(.LA, "408.001")]
  question := "§ 408.001(a) names an \"employee of the employer\". Does it shield a co-worker \
    from liability for the co-worker's own intentional assault on the worker?"
  assumed := "No: (a) does not bar a living worker's claim against a co-worker for that \
    co-worker's own intentional assault (`medina`)."

def coworkerIntentionalAssault_ruling : Ruling coworkerIntentionalAssault where
  citation := "Medina v. Herrera, 927 S.W.2d 597, 602-03 (Tex. 1996)"
  opinion := 1686964
  court := .highest
  words := "While the exclusivity provision of the Act would, on its face, protect Herrera from \
    common law liability under such circumstances, we conclude that the Legislature could not \
    have intended for the workers' compensation system to shield a worker from liability for his \
    or her own intentional assault on a coworker."
  holding := "No. Although the words of § 408.001 would protect the co-worker, a worker may \
    recover benefits for an employment-related assault and also sue the co-worker who committed \
    it."
  changed := true
  currency := "§ 408.001(a) is unchanged since the 1993 codification; the 2005 addition of (d) \
    does not concern intentional assaults."

/-- `becauseOf`. -/
def motivatingFactorEveryCase : OpenQuestion where
  sections := [(.LA, "21.051"), (.LA, "21.125"), (.LA, "21.001")]
  question := "Is \"a motivating factor\" (§ 21.125(a)) the standard for every claim that an act \
    was \"because of\" a basis in § 21.051, including one proved by showing pretext, or only for \
    mixed-motive cases?"
  assumed := "For every claim (`becauseOf`)."

def motivatingFactorEveryCase_ruling : Ruling motivatingFactorEveryCase where
  citation := "Quantum Chem. Corp. v. Toennies, 47 S.W.3d 473, 479-80 (Tex. 2001)"
  opinion := 1749812
  court := .highest
  words := "The plain meaning of this statute establishes \"a motivating factor\" as the \
    plaintiff's standard of causation in a TCHRA unlawful employment practice claim, regardless \
    of how many factors influenced the employment decision."
  holding := "Every claim. The plain words of § 21.125(a) govern, although § 21.001(1) looks to \
    Title VII, because the federal courts were divided."
  changed := false
  currency := "§ 21.051 is unchanged since 1993 and § 21.125(a) since its amendment in 1997, \
    both before the opinion."

/-- `s001a`. -/
def deathMustBeWorkRelated : OpenQuestion where
  sections := [(.LA, "408.001")]
  question := "§ 408.001(a) speaks of \"the death of or a work-related injury sustained by the \
    employee\". Must a death also be work-related to be within it?"
  assumed := "Yes (`s001a`)."

theorem deathMustBeWorkRelated_settled : Settled deathMustBeWorkRelated := sorry

/-- `non_beneficiary_not_reached`. -/
def nonBeneficiaryClaimants : OpenQuestion where
  sections := [(.LA, "408.001"), (.LA, "406.034")]
  question := "§ 408.001(a) names the covered employee and a legal beneficiary. Does it bar a \
    relative who is neither, such as a parent or spouse not entitled to death benefits, from \
    suing for the employee's death or injury?"
  assumed := "Not by § 408.001 (`non_beneficiary_not_reached`). The waiver in § 406.034(a) and \
    the derivative nature of such actions, which may defeat them, are not modelled."

theorem nonBeneficiaryClaimants_settled : Settled nonBeneficiaryClaimants := sorry

/-- `medina`, `death_actual_barred`. -/
def intentionalDeathActualDamages : OpenQuestion where
  sections := [(.LA, "408.001"), (.LA, "408.002")]
  question := "Where the employer intentionally caused the death, are a legal beneficiary or the \
    estate limited to exemplary damages under § 408.001(b), or does the intentional-tort rule of \
    Medina also open actual damages?"
  assumed := "Actual damages are barred (`death_actual_barred`): Medina decided a living \
    worker's claim, and (b) speaks of intentional deaths."

theorem intentionalDeathActualDamages_settled : Settled intentionalDeathActualDamages := sorry

/-- `medina`. -/
def coworkerIntentionalDeath : OpenQuestion where
  sections := [(.LA, "408.001"), (.LA, "408.002")]
  question := "Where a co-worker's own intentional assault kills the employee, does § 408.001(a) \
    shield the co-worker from a wrongful-death or survival action, for actual or exemplary \
    damages?"
  assumed := "Yes: `medina` takes only a living worker's claim out of (a), and (b) reaches the \
    employer only (`barred`)."

theorem coworkerIntentionalDeath_settled : Settled coworkerIntentionalDeath := sorry

/-- `medina`. -/
def agentIntentionalAssault : OpenQuestion where
  sections := [(.LA, "408.001")]
  question := "Does § 408.001(a), which names an \"agent or employee of the employer\", shield an \
    agent who is not an employee from liability for the agent's own intentional assault on the \
    worker?"
  assumed := "Yes: `medina` reaches the employer and a co-worker only."

theorem agentIntentionalAssault_settled : Settled agentIntentionalAssault := sorry

/-- `basisOf`, `.hairTextureOrStyle`. -/
def hairTextureBeyondEmployees : OpenQuestion where
  sections := [(.LA, "21.1095"), (.LA, "21.002"), (.LA, "21.051")]
  question := "§ 21.1095(b) reaches discrimination because of \"an employee's\" hair texture or \
    protective hairstyle. Does it also supply a race basis for an applicant or another individual \
    who is not employed, as in a refusal to hire?"
  assumed := "Yes: `basisOf` does not look at the individual's standing."

theorem hairTextureBeyondEmployees_settled : Settled hairTextureBeyondEmployees := sorry

/-- `s001b`. -/
def exemplaryAgainstAgentOrEmployee : OpenQuestion where
  sections := [(.LA, "408.001")]
  question := "§ 408.001(b) does not say against whom exemplary damages may be recovered. When \
    the employer's gross negligence or intentional act caused the death, may they be recovered \
    from an agent or employee of the employer?"
  assumed := "No: the exception reaches the employer only (`s001b`)."

theorem exemplaryAgainstAgentOrEmployee_settled : Settled exemplaryAgainstAgentOrEmployee := sorry

/-- `s252b1`. -/
def livingEmployeeCounty : OpenQuestion where
  sections := [(.LA, "410.252")]
  question := "§ 410.252(b)(1) names \"the county where the employee resided at the time of the \
    injury or death, if the employee is deceased\". Does it give a county for a living employee \
    whose injury is not an occupational disease?"
  assumed := "Yes, the county of residence at the time of injury; for a deceased employee, that \
    county or the county at death (`s252b1`)."

theorem livingEmployeeCounty_settled : Settled livingEmployeeCounty := sorry

/-- `disease_readings_differ`. -/
def occupationalDiseaseCounties : OpenQuestion where
  sections := [(.LA, "410.252")]
  question := "In an occupational disease case, is the petition limited to the counties of \
    § 410.252(b)(2), or may it also be filed under (b)(1); and is an agreed county open outside \
    (b)(2)?"
  assumed := "(b)(2) alone governs an occupational disease, and only there may the parties agree \
    on a county (`properCounties`). Texas Gen. Indem. Co. v. Eisler (Tex. App.—Houston [1st \
    Dist.] 1998) lists all three counties together while upholding the county where disability \
    began."

theorem occupationalDiseaseCounties_settled : Settled occupationalDiseaseCounties := sorry

/-- `former_d_short`. -/
def former40DayPeriod : OpenQuestion where
  sections := [(.LA, "410.252")]
  question := "From 1 September 2009 to 31 August 2011, (a) allowed 45 days while (d) still \
    spoke of \"the 40-day period in Subsection (a)\". Did (d) reach a suit filed on days 41 to 45?"
  assumed := "Not by its words (`s252d`), but (c) treats the transferred suit as originally filed \
    in the transferee court, so it was timely anyway (`former_d_short`)."

theorem former40DayPeriod_settled : Settled former40DayPeriod := sorry

/-- `deadline`. -/
def revivalUnder2009Act : OpenQuestion where
  sections := [(.LA, "410.252")]
  question := "H.B. 4545 applies to a proceeding initiated on or after 1 September 2009. Could a \
    suit filed after that date, on a decision whose 40 days had already run, use the new 45 days \
    from mailing?"
  assumed := "Yes, by the act's words: the text is chosen by the day suit is filed (`deadline`)."

theorem revivalUnder2009Act_settled : Settled revivalUnder2009Act := sorry

/-- `s109b`. -/
def religiousWorkAllBases : OpenQuestion where
  sections := [(.LA, "21.109")]
  question := "§ 21.109(b) says Subchapter B does not apply to the employment of an individual of \
    a particular religion for religious-activity work. Does that excuse discrimination on the \
    other bases, such as race or sex, or religion only?"
  assumed := "Every basis (`s109b`)."

theorem religiousWorkAllBases_settled : Settled religiousWorkAllBases := sorry

/-- `s119`. -/
def bfoqWhichActs : OpenQuestion where
  sections := [(.LA, "21.119")]
  question := "§ 21.119 excuses \"an employer hiring and employing an employee\" on a bona fide \
    occupational qualification. Which acts under § 21.051 does that cover?"
  assumed := "Refusal to hire and discharge, not compensation, terms or classification (`s119`)."

theorem bfoqWhichActs_settled : Settled bfoqWhichActs := sorry

/-- `s103`. -/
def retirementExceptionAgeOnly : OpenQuestion where
  sections := [(.LA, "21.103")]
  question := "§ 21.103 says chapter 21 does not prohibit the compulsory retirement of a \
    qualifying executive, without naming a basis. Does it excuse only retirement on the basis of \
    age?"
  assumed := "Only age (`s103`)."

theorem retirementExceptionAgeOnly_settled : Settled retirementExceptionAgeOnly := sorry

end CaseLaw

end TxLaw.Rules.LA.DiscriminationAndExclusiveRemedy
