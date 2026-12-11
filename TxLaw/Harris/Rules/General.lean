import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 1: general provisions, definitions and rules of construction

Chapter 1 of the Harris County Code (Sec 2 compiled pursuant to the Order of
3-14-2023; Sec 10 Order of 3/14/2023): the name of the Code (Sec 1), the
definitions and rules of construction every other chapter relies on (Sec 2),
what parts of the printed Code have legal effect (Secs 3–6), orders left out
of the Code (Sec 8), how the Code is amended (Sec 9) and the County
Attorney's authority to revise it (Sec 10). Sec 11 (severability) is recorded
as narrative in `data/harris/coverage/C01.csv`.

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`:

1. **Types** – kinds of persons, ownership interests, structures, parts of the
   printed Code, deontic words.
2. **The text, clause by clause** – each Sec 2.1 definition used by a rule, the
   computation of time, gender/number/tense, "may"/"shall"/"or"/"and",
   Secs 2.3–2.7, and Secs 1, 3–6, 8, 9, 10.
3. **Statements and proofs**, including where Sec 2 departs from the Code
   Construction Act (GV ch. 311) that Sec 2.3 makes applicable.

Every Sec 2.1 definition is subject to its opening proviso: it applies "unless
such construction would be inconsistent with the manifest intent of
Commissioners Court or the context requires otherwise". That proviso is the
`contextOverrides` flag of `construe`; the definitions below are the default
readings.

Findings stated as theorems rather than settled silently:
* Gender: Sec 2.1 extends only *masculine* words to all persons; GV § 311.012(c)
  says "Words of one gender include the other genders". A feminine word is
  extended by the Act but not by Sec 2.1 (`feminine_not_extended_by_county`).
  Sec 2.3 applies the Act "unless an alternative ... is contained in a
  particular Chapter", so which governs a feminine word depends on whether
  Sec 2.1's silence counts as an alternative instruction (a named choice,
  `CountyFirst`).
* Tense: Sec 2.1 makes the present tense include the *past*; GV § 311.012(a)
  extends it only to the future (`present_includes_past_only_in_county`).
* Computation of time: Sec 2.1 and GV § 311.014(a)–(b) give the same day
  count (`time_agrees_with_311_014`); Sec 2.1 says nothing about periods of
  months, for which only § 311.014(c) (via Sec 2.3) speaks.
* "Shall" is defined twice (the Sec 2.1 entry and Sec 2.4), consistently
  (`shall_defined_twice_consistently`); "must" is not defined in Sec 2, so
  GV § 311.016(3) ("creates or recognizes a condition precedent") is the only
  meaning, via Sec 2.3.
* "Or" may be read "and" and "and" "or" "if the sense requires it": a rule's
  conjunction or disjunction is not fixed by its words (`or_and_swap`).
* Duplicate terms: "County", "Harris County" and "HC" (three definitions, same
  entity); "Code" and "HCC"; "PCS" twice; "Written and in writing" and
  "Writing"; "Signature" and "Signature and subscription by mark"
  (`three_names_for_the_county`).
* "Law Enforcement Officer" cites "Texas Code of Criminal Procedure Article
  2.12", which is not in the corpus (the list is now CCP art. 2A.001); checked
  by `#guard` below.
* "Sheriff" refers to "the duties prescribed by the Regulations", a capitalized
  term Sec 2 does not define; Sec 2.5 makes "regulation" include rule,
  ordinance or order.
* "Person" includes "any governmental or political subdivision", so Harris
  County is itself a person under the Code (`county_is_a_person`).
* Numbering: Sec 2 runs 2.1, 2.3, … (no 2.2), and the chapter runs Sec 6 to
  Sec 8 (no Sec 7) (`numbering_gaps`).
* Sec 10.4: an ambiguity that cannot be resolved without a potential
  substantive effect must be brought to the department and "if necessary"
  to Commissioners Court; the County Attorney cannot settle it alone
  (`substantive_ambiguity_escalates`).

Not modelled: the style guide (Sec 10.5) and the Legislative Drafting Manual
guidelines beyond their list (Sec 10.3). This is a reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.General

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of entity in the Sec 2.1 definition of **Person**. -/
inductive Entity where
  | human
  | governmentOrPoliticalSubdivision
  | publicAgency
  | publicCorporation
  | privateCorporation
  | partnership
  | firm
  | association
  | otherOrganization
  | jointStockCompany
  | jointAdventure
  /-- Receiver, executor, trustee, conservator, assignee, agent or other legal
  representative of any of the foregoing. -/
  | legalRepresentative
  | otherLegalEntity
  /-- Something that is no legal entity at all (an animal, an object). -/
  | nonEntity
  deriving DecidableEq, Repr

/-- Ownership interests in the Sec 2.1 definition of **Owner**. -/
inductive Interest where
  | sole | partOwner | jointOwner | tenantInCommon | tenantInPartnership | jointTenant
  | tenantByEntirety
  /-- A lessee, licensee, lienholder or other non-owner. -/
  | nonOwner
  deriving DecidableEq, Repr

/-- Structures in the Sec 2.1 definition of **Residence**. -/
inductive Structure where
  | house | duplex | apartment | townhouse | condominium | mobileHome | other
  deriving DecidableEq, Repr

/-- Kinds of property (Sec 2.1 **Property**, **Real property**, **Personal
property**). -/
inductive PropertyKind where
  /-- "lands, tenements and hereditaments". -/
  | land | tenement | hereditament
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Grammatical gender of a word. -/
inductive Gender where
  | masculine | feminine | neuter
  deriving DecidableEq, Repr

/-- Tenses. -/
inductive Tense where
  | past | present | future
  deriving DecidableEq, Repr

/-- The parts of the printed Code (Secs 3, 4, 6). -/
inductive Part where
  | text
  /-- Boldface section catchline (Sec 3). -/
  | catchline
  /-- History or source note (Sec 4). -/
  | historyNote
  /-- Editor's note (Sec 6). -/
  | editorNote
  /-- Cross reference (Sec 6). -/
  | crossReference
  /-- State law reference (Sec 6). -/
  | stateLawReference
  deriving DecidableEq, Repr

/-- Deontic force of a word under the Code. -/
inductive Force where
  | mandatory | permissive | conditionPrecedent
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 1 -/

/-- Sec 1: the name by which the codified orders "may be so cited". -/
def citationName : String := "Harris County Code"

/-! ### Sec 2.1 opening proviso -/

/-- Sec 2.1: a Sec 2 definition gives way where it "would be inconsistent with
the manifest intent of Commissioners Court or the context requires
otherwise". `construe` returns the contextual reading in that case. -/
def construe {α : Type} (contextOverrides : Bool) (defined contextual : α) : α :=
  if contextOverrides then contextual else defined

/-! ### Sec 2.1 definitions -/

/-- **Person**: every listed kind of entity, including governments and
"any other legal entity". -/
def isPerson : Entity → Bool
  | .nonEntity => false
  | _ => true

/-- **Owner**, as applied to property, includes part, joint and co-tenancy
interests "of the whole or part of such property". -/
def isOwner : Interest → Bool
  | .nonOwner => false
  | _ => true

/-- **Residence**: the listed structures "or any other structure used as a
human residence". -/
def isResidence (s : Structure) (usedAsHumanResidence : Bool) : Bool :=
  match s with
  | .other => usedAsHumanResidence
  | _ => true

/-- **Real property** includes lands, tenements and hereditaments. -/
def isReal : PropertyKind → Bool
  | .other => false
  | _ => true

/-- **Personal property** means any property other than real property;
**Property** includes both. -/
def isPersonal (k : PropertyKind) : Bool := !isReal k

/-- **Property** includes real and personal property: everything is one or
the other. -/
def isProperty (k : PropertyKind) : Bool := isReal k || isPersonal k

/-- **Officers, departments, etc.**: a reference to officers, departments,
boards, commissions or employees means those of Harris County. -/
def officerOfHarrisCounty (namedElsewhere : Bool) : Bool := !namedElsewhere

/-- **Law Enforcement Officer**: the Sheriff, the Fire Marshal, a Constable,
their deputies, and other peace officers commissioned by Harris County or
Harris County officials. -/
inductive Officer where
  | sheriff | fireMarshal | constable | deputy
  | peaceOfficerCommissionedByCounty
  | peaceOfficerCommissionedElsewhere
  | civilian
  deriving DecidableEq, Repr

/-- Sec 2.1 **Law Enforcement Officer**. -/
def isLawEnforcementOfficer : Officer → Bool
  | .peaceOfficerCommissionedElsewhere | .civilian => false
  | _ => true

/-- **County Road**: operated *and* maintained by the County *and* listed on
the Harris County Road log. -/
def isCountyRoad (operated maintained onRoadLog : Bool) : Bool :=
  operated && maintained && onRoadLog

/-- **Right-of-Way**. A parcel is in the ROW if an instrument (real property
instrument, plat or Commissioners Court order) vests a real property interest
in HC or HCFCD; toll road land is included, including land between frontage
roads where the County operates and maintains by agreement with TxDOT; land
where TxDOT operates and maintains frontage roads adjacent to a toll road is
excluded. -/
structure Parcel where
  vestedInHCorHCFCD : Bool
  tollRoadSystem : Bool
  betweenFrontageRoadsCountyOM : Bool
  txdotFrontageRoad : Bool
  deriving DecidableEq, Repr

/-- Sec 2.1 **Right-of-Way** (also **ROW**). -/
def Parcel.isROW (p : Parcel) : Bool :=
  !p.txdotFrontageRoad && (p.vestedInHCorHCFCD || p.tollRoadSystem || p.betweenFrontageRoadsCountyOM)

/-- **School**: primary and secondary public or private school facilities
with their appurtenances; not a college or university "unless the context
indicates otherwise". -/
inductive Institution where
  | primary | secondary | college | university | other
  deriving DecidableEq, Repr

/-- Sec 2.1 **School**. -/
def isSchool (context : Bool) : Institution → Bool
  | .primary | .secondary => true
  | .college | .university => context
  | .other => false

/-- **Sidewalk**: the part of a street between the curb or lateral line of the
roadway and the adjacent property line, intended for pedestrians. -/
def isSidewalk (betweenCurbAndPropertyLine forPedestrians : Bool) : Bool :=
  betweenCurbAndPropertyLine && forPedestrians

/-- **Street and highway**: the entire width between the boundary lines of a
publicly maintained way any part of which is open to the public for vehicles. -/
def isStreet (publiclyMaintained partOpenToVehicles : Bool) : Bool :=
  publiclyMaintained && partOpenToVehicles

/-- **Unincorporated Harris County**: the part not within a municipality,
town or village. -/
def isUnincorporated (withinMunicipality : Bool) : Bool := !withinMunicipality

/-- **Official time** is local time in Harris County: an offset from UTC in
hours is a parameter (Central Standard or Daylight Time). -/
def officialTime (utcOffsetHours : Int) (utcHour : Int) : Int := (utcHour + utcOffsetHours) % 24

/-- **Signature** (a)–(c) and **Signature and subscription by mark**. -/
inductive SigForm where
  /-- Any mark or sign written, printed, electronically inserted, stamped,
  engraved or placed on the document. -/
  | mark
  /-- An electronic sound, symbol or process attached to or associated with the record. -/
  | electronic
  /-- A digital signature under GV § 2054.060. -/
  | digital
  deriving DecidableEq, Repr

/-- A signature attempt. -/
structure SigAttempt where
  form : SigForm
  /-- Placed or adopted with intent to sign (execute, acknowledge, attest,
  endorse or authenticate). -/
  intent : Bool
  /-- For a mark by one who cannot write: the signer's name written near it by
  a witness who writes the witness's own name nearby. -/
  signerCannotWrite : Bool := false
  witnessWroteBothNames : Bool := false
  deriving DecidableEq, Repr

/-- Sec 2.1 **Signature**: (a) and (b) need intent; (c) is whatever GV
§ 2054.060 makes a digital signature (taken as given). A mark by someone who
cannot write counts only with the witness formalities. -/
def SigAttempt.valid (s : SigAttempt) : Bool :=
  match s.form with
  | .mark => s.intent && (!s.signerCannotWrite || s.witnessWroteBothNames)
  | .electronic => s.intent
  | .digital => true

/-- **Notarization**: an online notarization (GV § 406.101) or electronic
notarization (GV § 406.026) satisfies a notarization requirement. -/
inductive Notarization where
  | inPerson | online | electronic | none
  deriving DecidableEq, Repr

/-- Sec 2.1 **Notarization**. -/
def notarizationOk : Notarization → Bool
  | .none => false
  | _ => true

/-- **Oath**: an affirmation is equivalent; "swear"/"sworn" read as
"affirm"/"affirmed". -/
def sworn (tookOath affirmed : Bool) : Bool := tookOath || affirmed

/-- **Written and in writing** / **Writing**: printing, on paper or in
electronic form, counts. -/
inductive Medium where
  | handwritten | printedPaper | electronic | oral
  deriving DecidableEq, Repr

/-- Sec 2.1 **Writing**. -/
def isWriting : Medium → Bool
  | .oral => false
  | _ => true

/-- The Sec 2.1 abbreviations and the entities they name. Several name the
same entity. -/
def abbreviations : List (String × String) :=
  [("Code", "Harris County Code"), ("HCC", "Harris County Code"),
   ("County", "Harris County"), ("Harris County", "Harris County"), ("HC", "Harris County"),
   ("CFR", "Code of Federal Regulations"), ("Commissioners Court", "Commissioners Court of Harris County"),
   ("Order", "Harris County Commissioners Court Order"),
   ("EPA", "United States Environmental Protection Agency"),
   ("HCBCO", "Harris County Board Office"), ("HCFCD", "Harris County Flood Control District"),
   ("HCSO", "Harris County Sheriff's Office"), ("HCTRA", "Harris County Toll Road Authority"),
   ("PCS", "Harris County Pollution Control Services Department"),
   ("ROW", "Right-of-Way"), ("State", "The State of Texas"),
   ("TCEQ", "Texas Commission on Environmental Quality"),
   ("Vernon's Ann. Civ. St.", "Vernon's Annotated Civil Statutes"),
   ("V.T.C.A.", "Vernon's Texas Code Annotated")]

/-- Look up what an abbreviation means. -/
def means (abbr : String) : Option String := (abbreviations.find? (·.1 == abbr)).map (·.2)

/-! ### Computation of time -/

/-- Sec 2.1 **Computation of time**. Days are numbered; `isOff d` says day
`d` is a Saturday, Sunday or legal holiday (a calendar parameter). The day of
the triggering event is excluded, so a period of `n` days from day `start`
nominally ends on `start + n`; if that day is off, the period runs to the end
of the next day that is not. `fuel` bounds the search (any bound larger than
the longest run of off days). -/
def nextOpen (isOff : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | fuel + 1, d => if isOff d then nextOpen isOff fuel (d + 1) else d

/-- The last day of a period of `n` days counted from `start`. -/
def lastDay (isOff : Nat → Bool) (fuel start n : Nat) : Nat := nextOpen isOff fuel (start + n)

/-- GV § 311.014(a)–(b), as the Act states it: exclude the first day, include
the last, extend past a Saturday, Sunday or legal holiday. -/
def lastDay311 (isOff : Nat → Bool) (fuel start n : Nat) : Nat := nextOpen isOff fuel (start + n)

/-- A calendar with weekends only: day 0 is a Monday; days 5 and 6 of each
week are Saturday and Sunday. Legal holidays are a list. -/
def weekendOrHoliday (holidays : List Nat) (d : Nat) : Bool :=
  d % 7 == 5 || d % 7 == 6 || holidays.contains d

/-! ### Gender, number, tense -/

/-- Sec 2.1 **Gender**: a masculine word extends to all persons regardless of
sex or gender identity, and to firms, partnerships and corporations. Other
words keep their gender. Does a word of gender `g` reach a referent of gender
`r`? -/
def countyGenderExtends (g r : Gender) : Bool := g == .masculine || g == r

/-- GV § 311.012(c): "Words of one gender include the other genders." -/
def actGenderExtends (_g _r : Gender) : Bool := true

/-- Sec 2.1 **Number**: singular includes plural and plural includes
singular. Does a word in number `wordPlural` reach a count `k` of things? -/
def numberExtends (_wordPlural : Bool) (k : Nat) : Bool := k ≥ 1

/-- Sec 2.1 **Tenses**: present includes past and future; future includes
present. Does a word in tense `w` reach an event in tense `e`? -/
def countyTenseExtends : Tense → Tense → Bool
  | .present, _ => true
  | .future, .future | .future, .present => true
  | .past, .past => true
  | _, _ => false

/-- GV § 311.012(a): "Words in the present tense include the future tense." -/
def actTenseExtends : Tense → Tense → Bool
  | .present, .present | .present, .future => true
  | w, e => w == e

/-- Sec 2.3: the Code Construction Act applies "unless an alternative
instruction, definition or application is contained in a particular
Chapter". Whether Sec 2.1's own rules are such an alternative for Chapter 1
and every chapter it governs is read here as yes (`CountyFirst = true`); the
other reading lets the Act's rule supplement the county's. -/
def genderReaches (countyFirst : Bool) (g r : Gender) : Bool :=
  if countyFirst then countyGenderExtends g r else countyGenderExtends g r || actGenderExtends g r

/-! ### May, shall, or/and -/

/-- Sec 2.1 **May**, **Shall**, Sec 2.4 "shall", and (via Sec 2.3)
GV § 311.016(3) "must". -/
def force : String → Option Force
  | "may" => some .permissive
  | "shall" => some .mandatory
  | "must" => some .conditionPrecedent
  | _ => none

/-- Sec 2.4: "shall" is mandatory "and not directory". -/
def shallSec24 : Force := .mandatory

/-- Sec 2.1 **Or, And**: either may be read as the other "if the sense
requires it". A two-condition rule written with `and` (`written = true`) is
read as a conjunction unless the sense requires the swap. -/
def readConnective (writtenAnd senseRequiresSwap : Bool) (a b : Bool) : Bool :=
  if writtenAnd != senseRequiresSwap then a && b else a || b

/-! ### Secs 2.5–2.7 -/

/-- Sec 2.5: "regulation" includes "rule", "ordinance" and "order", all with
the same meaning. -/
def regulationWords : List String := ["regulation", "rule", "ordinance", "order"]

/-- Sec 2.5. -/
def isRegulationWord (w : String) : Bool := regulationWords.contains w

/-- Sec 2.6: provisions are liberally construed to give effect to their
purpose and to assure compliance with state and federal law. Of two readings
of a provision, one consistent with state and federal law is preferred. -/
def preferReading (aCompliesWithLaw bCompliesWithLaw : Bool) : Bool :=
  -- true = choose reading a
  aCompliesWithLaw || !bCompliesWithLaw

/-- Sec 2.7 and PE § 1.03(b): Penal Code Titles 1–3 apply to the Code's penal
provisions to the extent the Penal Code mandates, i.e. unless the provision
defining the offense provides otherwise. -/
def penalTitlesApply (penalProvision definingProvisionOptsOut : Bool) : Bool :=
  penalProvision && !definingProvisionOptsOut

/-! ### Secs 3–6, 8 -/

/-- Secs 3, 4, 6: only the text has legal effect; catchlines are "mere
catchwords" (unless expressly so provided), history notes, editor's notes,
cross references and state law references "have no legal effect". -/
def hasLegalEffect (expresslyMadeTitle : Bool) : Part → Bool
  | .text => true
  | .catchline => expresslyMadeTitle
  | _ => false

/-- Sec 5: a reference to a chapter or section is to one of this Code unless
otherwise specified. -/
def referenceIsToCode (otherwiseSpecified : Bool) : Bool := !otherwiseSpecified

/-- Sec 8: an order (or part) not included in the Code keeps its validity;
inclusion is not a condition of validity. -/
def orderValid (validWhenAdopted _includedInCode : Bool) : Bool := validWhenAdopted

/-! ### Sec 9 Amendments -/

/-- Kinds of amending order. -/
inductive AmendKind where
  | amend | create | repeal
  deriving DecidableEq, Repr

/-- An order affecting the Code. -/
structure AmendingOrder where
  kind : AmendKind
  /-- Refers specifically to the section (or chapter, article, division,
  subdivision) of the Code. -/
  specificReference : Bool
  /-- Sets out the new provisions in full (amend, create). -/
  setsOutInFull : Bool
  /-- For a repeal: sets out the repealed provisions in full. -/
  setsOutRepealedInFull : Bool := false
  deriving DecidableEq, Repr

/-- Sec 9: the drafting form. Amendments are made "by specific reference ...
in substantially the following language", setting out the new provisions in
full; additions "may" use the creating language; repeals "should" be by
number or by setting the repealed text out in full. -/
def AmendingOrder.inForm (o : AmendingOrder) : Bool :=
  match o.kind with
  | .amend => o.specificReference && o.setsOutInFull
  | .create => true
  | .repeal => o.specificReference || o.setsOutRepealedInFull

/-- Sec 9: subsequent orders, as numbered and printed (or omitted on repeal),
are prima facie evidence of themselves until the Code and those orders are
readopted as a new Code. -/
def primaFacieEvidence (numberedAndPrinted readoptedSince : Bool) : Bool :=
  numberedAndPrinted && !readoptedSince

/-! ### Sec 10 Revision -/

/-- The nine kinds of change Sec 10.2(a)–(i) authorizes in the nonsubstantive
revision. -/
inductive RevisionAct where
  | arrangeUnits | assignNumbers | catchlines | replaceThisOrder | uniformDefinitions
  | removeRedundancy | explanatoryNotes | eliminateDiscrepancies | otherNonsubstantive
  /-- A change of substance (outside the authority). -/
  | substantive
  deriving DecidableEq, Repr

/-- Sec 10.1–10.2: the County Attorney, working with the County
Administrator, may make the listed changes, all nonsubstantive "while
preserving the original meaning". -/
def revisionAuthorized : RevisionAct → Bool
  | .substantive => false
  | _ => true

/-- Sec 10.3(a)–(e): the drafting guidelines the County Attorney "may in his
discretion" follow. -/
def draftingGuidelines : List String :=
  ["present tense, active voice, singular", "gender-neutral terms",
   "no typographical symbols such as section or registered marks in text (dollar sign allowed)",
   "spell out article, chapter, percent, section, pounds, feet, inches (except formulas and tables)",
   "no footnotes, indentions, specialized fonts"]

/-- Sec 10.4: what the County Attorney does with an ambiguity in a source
order: resolve it in the revision if that can be done with no potential
substantive effect; otherwise refer it to the department or office, and to
Commissioners Court if necessary. -/
inductive AmbiguityStep where
  | resolveInRevision | referToDepartment | referToCommissionersCourt
  deriving DecidableEq, Repr

/-- Sec 10.4. -/
def ambiguitySteps (resolvableWithoutSubstantiveEffect departmentCannotResolve : Bool) :
    List AmbiguityStep :=
  if resolvableWithoutSubstantiveEffect then [.resolveInRevision]
  else if departmentCannotResolve then [.referToDepartment, .referToCommissionersCourt]
  else [.referToDepartment]

/-- Sec 2's printed subsection numbers and the chapter's section numbers. -/
def sec2Subsections : List Nat := [1, 3, 4, 5, 6, 7]
def chapter1Sections : List Nat := [1, 2, 3, 4, 5, 6, 8, 9, 10, 11]

/-! ## 3. Statements and proofs -/

/-- Harris County is a person under Sec 2.1. -/
theorem county_is_a_person : isPerson .governmentOrPoliticalSubdivision = true := rfl

/-- Every co-tenancy interest makes its holder an owner. -/
theorem cotenants_are_owners (i : Interest) (h : i ≠ .nonOwner) : isOwner i = true := by
  cases i <;> simp_all [isOwner]

/-- Every property is real or personal, never both. -/
theorem property_partition (k : PropertyKind) :
    isProperty k = true ∧ !(isReal k && isPersonal k) = true := by
  cases k <;> decide

/-- A mobile home is a residence whatever its use; an unnamed structure only
if used as a human residence. -/
example : isResidence .mobileHome false = true ∧ isResidence .other false = false := by decide

/-- TxDOT frontage road land is never ROW, even on the toll road system. -/
theorem txdot_frontage_not_row (p : Parcel) (h : p.txdotFrontageRoad = true) : p.isROW = false := by
  simp [Parcel.isROW, h]

/-- Colleges are schools only by context. -/
example : isSchool false .college = false ∧ isSchool true .college = true := by decide

/-- A peace officer commissioned elsewhere (say by a city) is not a "Law
Enforcement Officer" under Sec 2.1. -/
example : isLawEnforcementOfficer .peaceOfficerCommissionedElsewhere = false := rfl

/-- A road the County maintains but that is not on the road log is not a
County Road. -/
example : isCountyRoad true true false = false := rfl

/-- Finding: "County", "Harris County" and "HC" name the same entity; "Code"
and "HCC" too. -/
theorem three_names_for_the_county :
    means "County" = means "HC" ∧ means "Harris County" = means "HC" ∧ means "Code" = means "HCC" := by
  decide

/-- A mark by one who cannot write without the witness formalities is no
signature; with them it is. -/
def unwitnessedMark : SigAttempt :=
  { form := SigForm.mark, intent := true, signerCannotWrite := true }

def witnessedMark : SigAttempt := { unwitnessedMark with witnessWroteBothNames := true }

example : unwitnessedMark.valid = false ∧ witnessedMark.valid = true := by decide

/-- Electronic signatures need intent. -/
theorem electronic_needs_intent (s : SigAttempt) (hf : s.form = .electronic) (hi : s.intent = false) :
    s.valid = false := by
  simp [SigAttempt.valid, hf, hi]

/-- Online and electronic notarization satisfy notarization. -/
example : notarizationOk .online = true ∧ notarizationOk .electronic = true := by decide

/-- Oral statements are not writings; electronic text is. -/
example : isWriting .oral = false ∧ isWriting .electronic = true := by decide

/-- If the nominal last day is a working day, it is the last day. -/
theorem last_day_on_working_day (isOff : Nat → Bool) (fuel start n : Nat)
    (h : isOff (start + n) = false) : lastDay isOff fuel start n = start + n := by
  cases fuel <;> simp [lastDay, nextOpen, h]

/-- The period never ends before its nominal last day. -/
theorem nextOpen_ge (isOff : Nat → Bool) : ∀ fuel d, nextOpen isOff fuel d ≥ d
  | 0, d => by simp [nextOpen]
  | fuel + 1, d => by
    simp only [nextOpen]
    split
    · have := nextOpen_ge isOff fuel (d + 1); omega
    · omega

/-- The period never ends before its nominal last day. -/
theorem last_day_not_early (isOff : Nat → Bool) (fuel start n : Nat) :
    lastDay isOff fuel start n ≥ start + n := nextOpen_ge isOff fuel (start + n)

/-- With enough fuel the period ends on a day that is not off. -/
theorem nextOpen_working (isOff : Nat → Bool) : ∀ fuel d,
    (∃ k, k < fuel + 1 ∧ isOff (d + k) = false) → isOff (nextOpen isOff fuel d) = false
  | 0, d, ⟨k, hk, h⟩ => by
    have : k = 0 := by omega
    subst this; simpa [nextOpen] using h
  | fuel + 1, d, ⟨k, hk, h⟩ => by
    simp only [nextOpen]
    split
    · next hd =>
      apply nextOpen_working isOff fuel (d + 1)
      cases k with
      | zero => simp_all
      | succ k => exact ⟨k, by omega, by rw [show d + 1 + k = d + (k + 1) by omega]; exact h⟩
    · next hd => simpa using hd

/-- Finding: Sec 2.1's computation of time and GV § 311.014(a)–(b) agree. -/
theorem time_agrees_with_311_014 (isOff : Nat → Bool) (fuel start n : Nat) :
    lastDay isOff fuel start n = lastDay311 isOff fuel start n := rfl

/-- Example: a 10-day period starting on a Monday (day 0) nominally ends on
day 10, a Thursday of the next week; one ending on day 12 (a Saturday) runs to
Monday, day 14; with Monday a holiday, to Tuesday, day 15. -/
example : lastDay (weekendOrHoliday []) 7 0 10 = 10 ∧ lastDay (weekendOrHoliday []) 7 0 12 = 14 ∧
    lastDay (weekendOrHoliday [14]) 7 0 12 = 15 := by decide

/-- Finding: a feminine word is extended to a masculine referent by the Act
but not by Sec 2.1. -/
theorem feminine_not_extended_by_county :
    countyGenderExtends .feminine .masculine = false ∧ actGenderExtends .feminine .masculine = true := by
  decide

/-- The two Sec 2.3 readings differ only for non-masculine words. -/
theorem gender_readings (g r : Gender) (hg : g = .masculine) :
    genderReaches true g r = genderReaches false g r := by
  subst hg; cases r <;> rfl

/-- Finding: the present tense reaches the past under Sec 2.1 but not under
GV § 311.012(a). -/
theorem present_includes_past_only_in_county :
    countyTenseExtends .present .past = true ∧ actTenseExtends .present .past = false := by decide

/-- Both agree that the present includes the future. -/
example : countyTenseExtends .present .future = true ∧ actTenseExtends .present .future = true := by
  decide

/-- Finding: "shall" is defined twice (Sec 2.1 and Sec 2.4) and both say
mandatory. -/
theorem shall_defined_twice_consistently : force "shall" = some shallSec24 := rfl

/-- "May" is permissive, not mandatory. -/
theorem may_not_mandatory : force "may" ≠ some .mandatory := by decide

/-- Finding: whether a rule written with "and" is a conjunction depends on
"the sense", which the words do not fix. -/
theorem or_and_swap :
    readConnective true false true false = false ∧ readConnective true true true false = true := by
  decide

/-- Sec 2.5: an "ordinance" is a regulation. -/
example : isRegulationWord "ordinance" = true := rfl

/-- Sec 2.6: a reading that complies with law is always preferable to one
that does not. -/
theorem prefer_lawful : preferReading true false = true ∧ preferReading false true = false := by decide

/-- Sec 2.7: Penal Code Titles 1–3 never apply to non-penal provisions. -/
theorem titles_only_penal (o : Bool) : penalTitlesApply false o = false := rfl

/-- Secs 3, 4, 6: history and editor's notes never have legal effect. -/
theorem notes_no_effect (e : Bool) :
    hasLegalEffect e .historyNote = false ∧ hasLegalEffect e .editorNote = false
      ∧ hasLegalEffect e .stateLawReference = false := by
  simp [hasLegalEffect]

/-- Sec 8: leaving an order out of the Code does not affect its validity. -/
theorem omission_keeps_validity (v : Bool) : orderValid v false = orderValid v true := rfl

/-- Sec 9: an amendment without a specific reference is not in form. -/
theorem amendment_needs_reference (o : AmendingOrder) (hk : o.kind = .amend)
    (hr : o.specificReference = false) : o.inForm = false := by
  simp [AmendingOrder.inForm, hk, hr]

/-- Sec 9: readoption ends the prima facie status. -/
theorem readoption_ends_prima_facie (p : Bool) : primaFacieEvidence p true = false := by
  simp [primaFacieEvidence]

/-- Sec 10: a substantive change is never authorized. -/
theorem no_substantive_revision : revisionAuthorized .substantive = false := rfl

/-- Finding: an ambiguity with potential substantive effect always goes to the
department; the County Attorney cannot resolve it in the revision. -/
theorem substantive_ambiguity_escalates (d : Bool) :
    (ambiguitySteps false d).contains .referToDepartment = true ∧
      (ambiguitySteps false d).contains .resolveInRevision = false := by
  cases d <;> decide

/-- Finding: Sec 2 has no subsection 2.2 and Chapter 1 has no Sec 7. -/
theorem numbering_gaps : sec2Subsections.contains 2 = false ∧ chapter1Sections.contains 7 = false := by
  decide

/-- Sec 10.3 lists five guidelines. -/
example : draftingGuidelines.length = 5 := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(1, "Sec_1_Designation_And_Citation_Of_Code"),
   (1, "Sec_2_Definitions_And_Rules_Of_Construction"),
   (1, "Sec_3_Catchlines_Of_Sections"),
   (1, "Sec_4_History_Notes"),
   (1, "Sec_5_References_To_Chapters_Or_Sections"),
   (1, "Sec_6_References_And_Editor's_Notes"),
   (1, "Sec_8_Certain_Orders_Not_Affected_By_Code"),
   (1, "Sec_9_Amendments_To_Code;_Effect_Of_New_Orders;_Amendatory_Language"),
   (1, "Sec_10_Revision_Of_Code")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.GV, "311.012"), (.GV, "311.014"), (.GV, "311.016"), (.GV, "406.101"), (.GV, "406.026"),
   (.GV, "2054.060"), (.PE, "1.03"), (.CR, "2A.001")]

#guard citesExist cites

-- The "Article 2.12" that **Law Enforcement Officer** cites is not in the corpus.
#guard !citesExist [(.CR, "2.12")]

end TxLaw.Harris.Rules.General
