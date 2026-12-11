import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 48, Subchapter 48B: Equity Guidelines

The *Harris County Equity Guidelines* (adopted 11-9-2021, amended 7-15-2024).
They are guidance rather than commands: who oversees them (Introduction), the
county-wide definition of equity and its three-part model, the three
commitments (Equity Definition and Goals), seven strategies that "can be
adapted as needed" (Equity Strategies) and seven opportunities departments "are
encouraged to pursue" (Equity Opportunities and Resources). Written from the
text in `data/derived/harris/text.jsonl`, in three passes as in
`TxLaw.Rules.Theft`. The Background section (history, the 2020 resolution, the
endnotes) states no rule and is recorded as narrative in
`data/harris/coverage/C48.csv`.

The deontic force is part of the model: every rule here is a permission or an
encouragement, and the file proves that no department is in breach for not
using a strategy or opportunity (`strategies_optional`,
`opportunities_optional`). The one assignment of duty is to DEEO
(`deeo_oversees`).

Findings:
* The Introduction is dated "Adopted November 9, 2021" and recounts events of
  March and April 2024; it is the 7-15-2024 amendment, but Equity Strategies
  carries only "(Order of 11-9-2021)" though the definition section it applies
  is of 2024 (`strategies_order_predates_definition`).
* The "three interrelated parts" of the framework model are named
  "structure, procedure, and socio-emotional intelligence", and the three
  definitions follow; the count agrees (`three_parts`).
* The strategies' disaggregation list ("race, ethnicity, gender, and/or
  geography and other demographic variables") is open-ended.

Not modelled: the list of "Other useful resources" (thirteen titles, data) and
the outside examples (Austin, Madison, Seattle). This is a reading aid, not
legal advice.
-/

namespace TxLaw.Harris.Rules.PersonnelEquity

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The force of a clause. -/
inductive Force where
  /-- A duty ("is charged with", "shall"). -/
  | duty
  /-- A permission ("can be adapted as needed"). -/
  | permission
  /-- An encouragement ("are encouraged to pursue"). -/
  | encouragement
  deriving DecidableEq, Repr

/-- A date as `yyyymmdd`. -/
abbrev Ymd := Nat

/-! ## 2. The text, clause by clause -/

/-! ### Introduction -/

/-- Introduction: "The Department of Economic Equity and Opportunity (DEEO) is
the Department charged with overseeing the implementation of this framework." -/
inductive Department where
  | deeo | officeOfCountyAdministration | humanResources | other
  deriving DecidableEq, Repr

/-- Introduction: the overseer. -/
def overseer : Department := .deeo

/-- Introduction: the guidelines "are intended to serve as a common definition
to be implemented across the county" – every department. -/
def guidelinesApplyTo (_d : Department) : Bool := true

/-- Introduction: dates it recites (yyyymmdd). The ARPA equity framework:
March 30, 2021. The first Chief Equity Officer: March 2024 (day not given, 1
used). The strategic plan framework: "One month later". -/
def arpaFrameworkDate : Ymd := 20210330
def chiefEquityOfficerMonth : Ymd := 20240301
def strategicPlanMonth : Ymd := 20240401

/-- Adoption and amendment dates printed with the Introduction and with each
section's order note. -/
def adopted : Ymd := 20211109
def amended : Ymd := 20240715
/-- "(Order of 7-15-2024)" on Equity Definition and Goals. -/
def definitionOrder : Ymd := 20240715
/-- "(Order of 11-9-2021)" on Equity Strategies. -/
def strategiesOrder : Ymd := 20211109

/-! ### Equity Definition and Goals -/

/-- "The Harris County Equity Framework Model ... consists of three interrelated
parts- structure, procedure, and socio-emotional intelligence." -/
inductive Part where
  /-- Structural Equity: historical, cultural and institutional dynamics "not
  only recognized but actively addressed"; rectifies frameworks, policies and
  practices. -/
  | structural
  /-- Procedural Equity: development, implementation and equitable
  distribution of programs, SOPs and practices reaching groups "otherwise not
  considered". -/
  | procedural
  /-- Socio-emotionally Intelligent Equity: the capacity to recognize,
  understand, address and mitigate the impacts of racism and sexism; locational
  or context-specific. -/
  | socioEmotional
  deriving DecidableEq, Repr

/-- The model's parts. -/
def parts : List Part := [.structural, .procedural, .socioEmotional]

/-- When Structural Equity "is achieved": the dynamics are recognized *and*
actively addressed – recognition alone is not enough. -/
def structuralAchieved (recognized activelyAddressed : Bool) : Bool :=
  recognized && activelyAddressed

/-- "Equity is a conscious practice, grounded in research, and informed by
data": a practice meets the definition only with all three. -/
def isEquityPractice (conscious researchGrounded dataInformed : Bool) : Bool :=
  conscious && researchGrounded && dataInformed

/-- "We are committed to:" the three commitments. -/
inductive Commitment where
  /-- Building capacity: shared language, understanding and analysis; tools and practices. -/
  | buildCapacity
  /-- "Measuring and understanding key disparities within our priority outcomes." -/
  | measureDisparities
  /-- "Closing gaps in our priority outcomes". -/
  | closeGaps
  deriving DecidableEq, Repr

def commitments : List Commitment := [.buildCapacity, .measureDisparities, .closeGaps]

/-! ### Equity Strategies -/

/-- The seven strategies, in order. -/
inductive Strategy where
  /-- Identify inequities, disaggregating data by race, ethnicity, gender,
  geography and other demographic variables. -/
  | identify
  /-- Analyze underlying factors and adjust program design. -/
  | analyze
  /-- Elevate community representatives of disproportionately impacted groups. -/
  | elevate
  /-- Target resources to minimize burdens and maximize access. -/
  | target
  /-- Evaluate performance through defined metrics. -/
  | evaluate
  /-- Benchmark against other jurisdictions; share best practices. -/
  | benchmark
  /-- Publish transparent results via a publicly available website and other outlets. -/
  | publish
  deriving DecidableEq, Repr

def strategies : List Strategy :=
  [.identify, .analyze, .elevate, .target, .evaluate, .benchmark, .publish]

/-- What the strategies may be applied to: "any investment decisions, program
development and delivery, or ongoing county service offerings". -/
inductive Decision where
  | investment | program | service
  deriving DecidableEq, Repr

/-- Equity Strategies: the strategies "can be adapted as needed" – a permission. -/
def strategyForce : Force := .permission

/-- Equity Strategies: every strategy may be applied to every listed kind of decision. -/
def mayApply (_s : Strategy) (_d : Decision) : Bool := true

/-- The demographic variables named for disaggregation; "and other demographic
variables" leaves the list open. -/
inductive Variable where
  | race | ethnicity | gender | geography | otherDemographic
  deriving DecidableEq, Repr

/-- "Identify inequities, disaggregating ... by race, ethnicity, gender, and/or
geography and other demographic variables": any listed variable will do. -/
def disaggregationVariable (_v : Variable) : Bool := true

/-! ### Equity Opportunities and Resources -/

/-- The seven opportunities departments "are encouraged to pursue". -/
inductive Opportunity where
  /-- Ongoing equity training (GARE or similar). -/
  | training
  /-- Equity champions in each department. -/
  | champions
  /-- An equity action team including external stakeholders. -/
  | actionTeam
  /-- An equity hiring tool ("support available from Human Resources"). -/
  | hiringTool
  /-- Equity performance measures and targets. -/
  | performanceMeasures
  /-- An equity assessment template for policy proposals and projects. -/
  | assessmentTemplate
  /-- Burden and/or benefit analysis of services and decisions. -/
  | impactAnalysis
  deriving DecidableEq, Repr

def opportunities : List Opportunity :=
  [.training, .champions, .actionTeam, .hiringTool, .performanceMeasures,
   .assessmentTemplate, .impactAnalysis]

/-- "County departments are encouraged to pursue these additional opportunities". -/
def opportunityForce : Force := .encouragement

/-- Who supports an opportunity, where the text says: the hiring tool, Human
Resources. -/
def supportFrom : Opportunity → Option Department
  | .hiringTool => some .humanResources
  | _ => none

/-- The impact analysis "might involve" two approaches. -/
inductive AnalysisApproach where
  | impactEvaluationOrganization | accountabilityInitiative
  deriving DecidableEq, Repr

/-- An equity action team must include external stakeholders to be one. -/
def isEquityActionTeam (includesExternalStakeholders : Bool) : Bool :=
  includesExternalStakeholders

/-- Is a department in breach for leaving a clause of given force undone? Only
a duty can be breached. -/
def breach (f : Force) (done : Bool) : Bool := f == .duty && !done

/-! ## 3. Statements and proofs -/

/-- Introduction: DEEO, and only DEEO, is charged with oversight. -/
theorem deeo_oversees : overseer = .deeo := rfl

/-- The guidelines reach every department. -/
theorem guidelines_countywide (d : Department) : guidelinesApplyTo d = true := rfl

/-- The model has three parts, as the text says. -/
theorem three_parts : parts.length = 3 := rfl

/-- Three commitments, seven strategies, seven opportunities. -/
theorem counts : commitments.length = 3 ∧ strategies.length = 7 ∧ opportunities.length = 7 :=
  ⟨rfl, rfl, rfl⟩

/-- Recognition without action is not structural equity. -/
theorem recognition_not_enough : structuralAchieved true false = false := rfl

/-- **Strategies are optional.** A department that uses none breaches nothing. -/
theorem strategies_optional : breach strategyForce false = false := rfl

/-- **Opportunities are optional.** -/
theorem opportunities_optional : breach opportunityForce false = false := rfl

/-- The recited sequence: the ARPA framework precedes the Chief Equity Officer,
who precedes the strategic plan; all precede the July 2024 amendment. -/
theorem recited_order :
    arpaFrameworkDate < chiefEquityOfficerMonth ∧ chiefEquityOfficerMonth < strategicPlanMonth
    ∧ strategicPlanMonth < amended := by decide

/-- **Dates.** The Introduction's 2024 recitals post-date its 2021 adoption
date, so the text is the 2024 amendment; Equity Strategies still carries only
the 2021 order, older than the definition it applies. -/
theorem strategies_order_predates_definition :
    adopted < chiefEquityOfficerMonth ∧ strategiesOrder < definitionOrder := by decide

/-- Only the hiring tool names a source of support. -/
theorem only_hiring_tool_supported (o : Opportunity) (h : o ≠ .hiringTool) : supportFrom o = none := by
  cases o <;> simp_all [supportFrom]

/-! ### Worked cases -/

-- A flood-bond prioritization may use the "identify" strategy, disaggregating by geography.
example : mayApply .identify .investment = true ∧ disaggregationVariable .geography = true := ⟨rfl, rfl⟩
-- An internal task force with no outside members is not an equity action team.
example : isEquityActionTeam false = false := rfl

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(48, "Introduction,_Equity_Guidelines"),
   (48, "Equity_Definition_And_Goals"),
   (48, "Equity_Strategies"),
   (48, "Equity_Opportunities_And_Resources")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.PersonnelEquity
