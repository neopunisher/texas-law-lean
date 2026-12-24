import TxLaw.Rules.Core

/-!
# Health and Safety Code ch. 174: the Texas Genomic Act of 2025

H.B. 130 (89th Leg., R.S., ch. 368), in force **1 September 2025**. A security
statute about genome sequencing and foreign adversaries. It applies to a medical
facility, research facility, company or nonprofit organization that does genome
research or testing **in this state** (§ 174.003), and it says four things such
an entity may not do or must do:

* use no genome sequencer or software produced by or for a foreign adversary or
  an entity tied to one (§ 174.005);
* in bankruptcy, do not sell or transfer Texans' genomic sequencing data to such
  an entity (§ 174.006);
* keep Texans' genome sequencing data out of adversary countries, secure it, and
  make it (unless open data) inaccessible to anyone located there, with one
  exception for studies under 28 C.F.R. Part 202 (§ 174.007);
* certify compliance to the attorney general by 31 December of every year,
  through an attorney (§ 174.008); a 31 December that is a weekend or legal
  holiday is carried to the next day that is not (Gov't Code § 311.014(b), by
  § 1.002; a choice, `CaseLaw.certificationOnAWeekend`).

The State recovers $10,000 for each violation (§ 174.010). A Texas resident who
is a patient or research subject and is harmed by the storage or use of her data
may sue (§ 174.011).

**Dates** (Act, not codified; `data/raw/session-laws/89R/HB00130F.htm`).
Section 2(a): the change in law applies only to a cause of action that accrues
on or after 1 September 2025. Section 2(b): § 174.006 applies only to a
bankruptcy filing on or after that day.

**"Foreign adversary"** has the meaning of 15 C.F.R. § 791.4(a), which is not in
the corpus. The list was read on 11 December 2026 from
`law.cornell.edu/cfr/text/15/791.4` (last amendment shown: 89 FR 96893,
6 December 2024): China with Hong Kong and Macau, Cuba, Iran, North Korea,
Russia, and the Venezuelan politician Nicolás Maduro (Maduro Regime). The
reference moves with the regulation (Gov't Code § 311.027), so `adversaryCountry`
must be changed when the list changes.

**What this reading does not reach** (each a theorem below): a sale of data
outside bankruptcy is not reached by § 174.006 (but, as read here,
`CaseLaw.accessDutyAfterSale`, § 174.007(c) is broken if the data, unless open
data or Part 202 study data, can then be opened by someone in an adversary
country); a laboratory that tests Texans' samples outside Texas (assumed); a
customer who is neither a patient nor a research subject (no
private suit); reagents and other goods that are neither a sequencer nor
software; a Venezuelan company (assumed); a private individual who lives in an
adversary country, as the producer or buyer. **What the words reach, perhaps
unexpectedly:** a patient who opens her own results while travelling in China.

**Not modelled.** 28 C.F.R. Part 202 itself; federal bankruptcy law (including
whether it displaces § 174.006, and 11 U.S.C. § 363(b)(1)); false
certifications; limitations; other privacy statutes that apply to the same data
(Bus. & Com. Code chs. 503A and 541, Occ. Code ch. 546, HIPAA). This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.GenomicAct

def cites : List (Code × String) :=
  [(.HS, "174.001"), (.HS, "174.002"), (.HS, "174.003"), (.HS, "174.004"),
   (.HS, "174.005"), (.HS, "174.006"), (.HS, "174.007"), (.HS, "174.008"),
   (.HS, "174.009"), (.HS, "174.010"), (.HS, "174.011"),
   (.HS, "1.002"), (.CP, "41.003"), (.CP, "41.004"), (.GV, "311.014"), (.GV, "311.027")]

#guard citesExist cites

/-- § 174.001: "This chapter may be cited as the Texas Genomic Act of 2025." -/
def shortTitle : String := "Texas Genomic Act of 2025"

/-- Act § 2(a): "applies only to a cause of action that accrues on or after the
effective date of this Act" (1 September 2025). -/
def act2a (accrued : Day) : Bool := decide (date 2025 9 1 ≤ accrued)

/-- Act § 2(b): § 174.006 "applies only to a bankruptcy filing that occurs on or
after the effective date of this Act". -/
def act2b (filed : Day) : Bool := decide (date 2025 9 1 ≤ filed)

/-! ## 1. § 174.002: definitions -/

/-- A country where something is, or where an organization is formed or run.
`china` is the mainland; Hong Kong and Macau are listed with it. -/
inductive Country where
  | china
  | hongKong
  | macau
  | cuba
  | iran
  | northKorea
  | russia
  | venezuela
  | unitedStates
  | otherCountry
  deriving DecidableEq, Repr

/-- § 174.002(3): "'Foreign adversary' has the meaning assigned by 15 C.F.R.
Section 791.4(a)." The countries on that list. Its sixth entry is a person, the
Maduro Regime, not Venezuela (`CaseLaw.maduroRegimeNotACountry`). -/
def adversaryCountry : Country → Bool
  | .china | .hongKong | .macau | .cuba | .iran | .northKorea | .russia => true
  | .venezuela | .unitedStates | .otherCountry => false

/-- Every country above. -/
def allCountries : List Country :=
  [.china, .hongKong, .macau, .cuba, .iran, .northKorea, .russia, .venezuela,
   .unitedStates, .otherCountry]

theorem allCountries_complete (c : Country) : c ∈ allCountries := by
  cases c <;> decide

/-- What §§ 174.002(1)–(2) ask about a business or a nonprofit. -/
structure Organization where
  /-- "a sole proprietorship, organization, association, corporation,
  partnership, joint venture, limited partnership, limited liability
  partnership, or limited liability company". (1) -/
  listedForm : Bool := false
  /-- It "exists to make a profit". (1) -/
  forProfit : Bool := false
  /-- "a wholly owned subsidiary, majority-owned subsidiary, parent company, or
  affiliate" of such a business. (1) -/
  relatedToCompany : Bool := false
  /-- A nonprofit organization (not defined by the chapter). -/
  nonprofit : Bool := false
  /-- Countries in which it is formed, incorporated or registered. (2)(A) -/
  formedIncorporatedOrRegisteredIn : List Country := []
  /-- Where it is headquartered. (2)(A) -/
  headquarteredIn : Option Country := none
  /-- Where its "affairs are primarily conducted". (2)(B) -/
  affairsPrimarilyIn : Option Country := none
  /-- Where "the majority of the company's ownership shares are held". (2)(C) -/
  majorityOfSharesHeldIn : Option Country := none
  deriving DecidableEq, Repr

/-- § 174.002(1): "Company". The second sentence "includes" subsidiaries,
parents and affiliates. -/
def d002_1 (o : Organization) : Bool :=
  (o.listedForm && o.forProfit) || o.relatedToCompany

/-- § 174.002(2)(A): the country in which it "is formed, incorporated, or
registered and headquartered". Read as (formed, incorporated or registered) and
also headquartered there (`CaseLaw.domicileClauseA`). -/
def d002_2A (o : Organization) (c : Country) : Bool :=
  o.formedIncorporatedOrRegisteredIn.contains c && o.headquarteredIn == some c

/-- § 174.002(2)(B): the country in which its "affairs are primarily conducted". -/
def d002_2B (o : Organization) (c : Country) : Bool := o.affairsPrimarilyIn == some c

/-- § 174.002(2)(C): the country in which "the majority of the company's
ownership shares are held". A company only: (C) does not name nonprofits. -/
def d002_2C (o : Organization) (c : Country) : Bool :=
  d002_1 o && o.majorityOfSharesHeldIn == some c

/-- § 174.002(2): "Domicile". The three clauses are joined by "or", so one
organization can have three domiciles. -/
def domicile (o : Organization) (c : Country) : Bool :=
  d002_2A o c || d002_2B o c || d002_2C o c

/-- Is any of its domiciles a country that is a foreign adversary? -/
def domiciledInAdversary (o : Organization) : Bool :=
  allCountries.any fun c => adversaryCountry c && domicile o c

/-- A genome sequencing method, or what a dataset was produced by. -/
structure Method where
  /-- It determines the identity of nucleotide bases. (5) -/
  identityOfBases : Bool := true
  /-- It determines their order. (5) -/
  orderOfBases : Bool := true
  /-- The DNA is of the "set of DNA found in human cells". (6) -/
  dnaFoundInHumanCells : Bool := true
  deriving DecidableEq, Repr

/-- § 174.002(6): "'Human genome' means the set of DNA found in human cells." -/
def d002_6 (dnaFoundInHumanCells : Bool) : Bool := dnaFoundInHumanCells

/-- § 174.002(5): "any method used to determine the identity and order of
nucleotide bases in the human genome." -/
def d002_5 (m : Method) : Bool :=
  m.identityOfBases && m.orderOfBases && d002_6 m.dnaFoundInHumanCells

/-- Who must comply, and what §§ 174.002(7) and 174.003 ask about it. -/
structure Entity where
  org : Organization := {}
  /-- "licensed or registered by a state or federal agency to provide health
  care services". 174.002(7) -/
  healthCareLicense : Bool := false
  /-- It "receives any state funding". 174.002(7) -/
  stateFunding : Bool := false
  /-- It receives "pass-through federal money provided to a state agency for
  grant awards". 174.002(7) -/
  passThroughFederalGrant : Bool := false
  /-- A research facility (not defined by the chapter). 174.003 -/
  researchFacility : Bool := false
  /-- It "conducts research on or testing of genome sequencing or the human
  genome in this state": the work is done in Texas. 174.003 -/
  genomeWorkInTexas : Bool := false
  deriving DecidableEq, Repr

/-- § 174.002(7): "Medical facility". State funding includes the pass-through
federal grant money. -/
def d002_7 (e : Entity) : Bool :=
  e.healthCareLicense && (e.stateFunding || e.passThroughFederalGrant)

/-! ## 2. §§ 174.003 and 174.004: who is covered, and why -/

/-- § 174.003: "applies to a medical facility, research facility, company, or
nonprofit organization that conducts research on or testing of genome
sequencing or the human genome in this state." -/
def a003 (e : Entity) : Bool :=
  (d002_7 e || e.researchFacility || d002_1 e.org || e.org.nonprofit) && e.genomeWorkInTexas

/-- § 174.004(a): the purpose. A purpose clause; the block counts no violation
of it (`CaseLaw.purposeIsNotADuty`). -/
def a004a : String :=
  "to ensure that a medical facility, research facility, company, or nonprofit organization " ++
  "subject to this chapter does not provide a foreign adversary access to the genetic " ++
  "information of residents of this state"

/-- § 174.004(b): the policy of the state. It imposes no duty on anyone. -/
def a004b : List String :=
  ["oppose the collection and analysis of genomic information by a foreign adversary or for " ++
     "use by a foreign adversary",
   "support sanctions the United States Department of Commerce or the United States " ++
     "Department of Defense imposes on a medical facility, research facility, company, or " ++
     "nonprofit organization engaged in the collection and analysis of genomic information " ++
     "for use by a foreign adversary"]

/-- A company, like a research facility or a nonprofit, is covered with no
licence and no state money: the funding test of § 174.002(7) matters only to a
facility that is none of those three, such as a public hospital. -/
theorem funding_irrelevant_for_company (e : Entity) (h : d002_1 e.org = true)
    (w : e.genomeWorkInTexas = true) : a003 e = true := by
  simp [a003, h, w]

/-- **Gap.** Work done outside Texas is outside the chapter, whosever DNA it is
(`CaseLaw.workMustBeInTexas`). -/
theorem out_of_state_work_not_covered (e : Entity) (h : e.genomeWorkInTexas = false) :
    a003 e = false := by
  simp [a003, h]

/-! ## 3. §§ 174.005 and 174.006: the four kinds of listed party -/

/-- One organization a party is tied to, for item (4). -/
structure Tie where
  other : Organization
  /-- The party is its subsidiary. -/
  subsidiary : Bool := false
  /-- The party is its affiliate. -/
  affiliate : Bool := false
  /-- The other organization owns or controls the party. -/
  ownedOrControlled : Bool := false
  deriving DecidableEq, Repr

/-- Whoever produced a sequencer or software, had it produced, or receives data
in a bankruptcy. -/
structure Party where
  org : Organization := {}
  /-- It is the government of this country. -/
  governmentOf : Option Country := none
  /-- It is Nicolás Maduro or the Maduro Regime. -/
  maduroRegime : Bool := false
  /-- It is an enterprise owned by the state of this country. -/
  stateOwnedBy : Option Country := none
  ties : List Tie := []
  deriving DecidableEq, Repr

/-- §§ 174.005(1), 174.006(1): "a foreign adversary". -/
def listed1 (p : Party) : Bool :=
  p.governmentOf.any adversaryCountry || p.maduroRegime

/-- §§ 174.005(2), 174.006(2): "a state-owned enterprise of a foreign adversary". -/
def listed2 (p : Party) : Bool := p.stateOwnedBy.any adversaryCountry

/-- §§ 174.005(3), 174.006(3): "a company or nonprofit organization domiciled
within the borders of a country that is a foreign adversary". -/
def listed3 (p : Party) : Bool :=
  (d002_1 p.org || p.org.nonprofit) && domiciledInAdversary p.org

/-- §§ 174.005(4), 174.006(4): "an owned or controlled subsidiary or affiliate of
a company or nonprofit organization domiciled within the borders of a country
that is a foreign adversary". "Owned or controlled" is read with both nouns
(`CaseLaw.ownedOrControlledModifiesAffiliate`). -/
def listed4 (p : Party) : Bool :=
  p.ties.any fun t =>
    (t.subsidiary || t.affiliate) && t.ownedOrControlled &&
      (d002_1 t.other || t.other.nonprofit) && domiciledInAdversary t.other

/-- Is the party any of the four? -/
def listed (p : Party) : Bool := listed1 p || listed2 p || listed3 p || listed4 p

/-- A sequencer, a program or a piece of equipment in use. -/
structure Product where
  /-- "any device or platform". 174.002(4) -/
  deviceOrPlatform : Bool := false
  /-- It is "used to conduct genome sequencing, resequencing, or isolation or
  other genome research". 174.002(4) -/
  usedForSequencingOrGenomeResearch : Bool := false
  /-- "computer programs and related equipment". 174.002(8) -/
  programOrRelatedEquipment : Bool := false
  /-- Used for "genome sequencing or the operation, control, analysis, research,
  or other functions of genome sequencers". 174.002(8) -/
  usedForSequencingOrSequencerFunctions : Bool := false
  producedBy : Party := {}
  /-- Whom it was produced for, if it was produced "on behalf of" another. -/
  onBehalfOf : Option Party := none
  deriving DecidableEq, Repr

/-- § 174.002(4): "Genome sequencer". -/
def d002_4 (p : Product) : Bool := p.deviceOrPlatform && p.usedForSequencingOrGenomeResearch

/-- § 174.002(8): "Software". It includes "related equipment". -/
def d002_8 (p : Product) : Bool :=
  p.programOrRelatedEquipment && p.usedForSequencingOrSequencerFunctions

/-- § 174.005: "may not use a genome sequencer or software produced by or on
behalf of" a party in (1)–(4). Is using this product forbidden? -/
def a005 (p : Product) : Bool :=
  (d002_4 p || d002_8 p) && (listed p.producedBy || p.onBehalfOf.any listed)

/-- **Gap.** A reagent, chip or kit that is neither a device or platform nor a
program or related equipment may come from anywhere. -/
theorem consumable_not_reached (p : Product) (h : p.deviceOrPlatform = false)
    (h' : p.programOrRelatedEquipment = false) : a005 p = false := by
  simp [a005, d002_4, d002_8, h, h']

/-- **Gap.** A Venezuelan company is in none of the four unless it is tied to a
listed country or is the regime itself: the adversary 791.4(a)(6) names is a
person. -/
theorem venezuelan_company_not_listed :
    listed { org := { listedForm := true, forProfit := true,
                      formedIncorporatedOrRegisteredIn := [.venezuela],
                      headquarteredIn := some .venezuela,
                      affairsPrimarilyIn := some .venezuela,
                      majorityOfSharesHeldIn := some .venezuela } } = false := by
  decide

/-- A Chinese-owned subsidiary in the United States is listed by item (4) even
though none of its own domiciles is China. -/
theorem us_subsidiary_of_chinese_company_listed :
    let parent : Organization :=
      { listedForm := true, forProfit := true, affairsPrimarilyIn := some .china }
    let sub : Party :=
      { org := { listedForm := true, forProfit := true, affairsPrimarilyIn := some .unitedStates },
        ties := [{ other := parent, subsidiary := true, ownedOrControlled := true }] }
    listed3 sub = false ∧ listed4 sub = true := by
  decide

/-- **Gap.** An individual is neither a company (unless a sole proprietorship)
nor a nonprofit, so one who lives and works in China is not listed. -/
theorem individual_abroad_not_listed :
    listed { org := { affairsPrimarilyIn := some .china } } = false := by
  decide

/-- **Two answers.** An affiliate of a Chinese company that the company neither
owns nor controls: not listed as read here, listed if "owned or controlled"
goes with "subsidiary" alone. -/
theorem unowned_affiliate_two_answers :
    ∃ p : Party, listed p = false ∧
      (p.ties.any fun t => t.affiliate && domiciledInAdversary t.other) = true :=
  ⟨{ ties := [{ other := { listedForm := true, forProfit := true,
                           affairsPrimarilyIn := some .china }, affiliate := true }] },
    by decide, by decide⟩

/-- A transfer of one Texan's (or other person's) sequencing data. -/
structure Transfer where
  /-- How the data was produced. -/
  method : Method := {}
  /-- It is data "of residents of this state". -/
  texasResident : Bool := true
  /-- "as part of a bankruptcy proceeding" (any chapter). -/
  inBankruptcyProceeding : Bool := false
  /-- "pursuant to a plan of reorganization under Chapter 11". -/
  underChapter11Plan : Bool := false
  /-- The day of the bankruptcy filing; read only for a bankruptcy transfer. -/
  filed : Day
  /-- To whom it is sold or otherwise transferred. -/
  recipient : Party
  deriving DecidableEq, Repr

/-- § 174.006: "may not sell or otherwise transfer genomic sequencing data of
residents of this state as part of a bankruptcy proceeding or pursuant to a plan
of reorganization under Chapter 11 ... to" a party in (1)–(4). With the filing
date of Act § 2(b). "Genomic sequencing data" is read as the "genome sequencing
data" of § 174.007. -/
def a006 (t : Transfer) : Bool :=
  d002_5 t.method && t.texasResident && (t.inBankruptcyProceeding || t.underChapter11Plan) &&
    act2b t.filed && listed t.recipient

/-- **§ 174.006 is about bankruptcy only**: it says nothing of a sale made outside
one, even to a foreign government. Other words of the chapter can still reach
such a sale: § 174.007(c) requires the data, other than open data, to be
"inaccessible to any person located within the borders of a country that is a
foreign adversary" (see the example after `violations`). -/
theorem sale_outside_bankruptcy_not_reached (t : Transfer)
    (h : t.inBankruptcyProceeding = false) (h' : t.underChapter11Plan = false) :
    a006 t = false := by
  simp [a006, h, h']

/-! ## 4. § 174.007: storage and access -/

/-- One set of genome sequencing data the entity holds, or has stored for it.
**A choice:** data it has sold or transferred is listed too, for (c), which
speaks of the data and of who can reach it, not of what the entity still holds
(`CaseLaw.accessDutyAfterSale`). -/
structure Holding where
  method : Method := {}
  /-- Data "of a resident of this state". -/
  texasResident : Bool := true
  /-- Every country in which a location storing a copy is, the entity's own or a
  storage company's. -/
  storedIn : List Country := []
  /-- "through a contract with a third-party data storage company". (b) -/
  throughStorageCompany : Bool := false
  /-- It is protected by encryption. (b) -/
  encrypted : Bool := false
  /-- Access to it is restricted. (b) -/
  accessRestricted : Bool := false
  /-- Some other cybersecurity practice protects it. (b) -/
  otherSecurityPractices : Bool := false
  /-- Every country from within which some person located there can get at it. (c) -/
  accessibleFrom : List Country := []
  /-- "open data" (not defined): published for anyone. (c) -/
  openData : Bool := false
  /-- "collected as part of a clinical trial or other biomedical research study". (d) -/
  trialOrStudy : Bool := false
  /-- That study is "subject to, or conducted in accordance with, 28 C.F.R. Part 202". (d) -/
  part202 : Bool := false
  deriving DecidableEq, Repr

/-- "genome sequencing data of a resident of this state". -/
def texanData (h : Holding) : Bool := d002_5 h.method && h.texasResident

/-- § 174.007(a): "may not store any genome sequencing data of a resident of
this state at a location within the borders of a country that is a foreign
adversary." The words, before (d). -/
def a007a (h : Holding) : Bool := texanData h && h.storedIn.any adversaryCountry

/-- § 174.007(b): one that stores the data, "including storage ... through a
contract with a third-party data storage company, shall ensure the security" of
it "using reasonable encryption methods, restriction on access, and other
cybersecurity best practices." True if the duty is broken for want of one of the
three; whether what is there is "reasonable" or "best" is left open
(`CaseLaw.reasonableSecurity`). Before (d). -/
def a007b (h : Holding) : Bool :=
  texanData h && !h.storedIn.isEmpty &&
    !(h.encrypted && h.accessRestricted && h.otherSecurityPractices)

/-- § 174.007(c): shall ensure the data, "other than open data, is inaccessible
to any person located within the borders of a country that is a foreign
adversary." True if it is accessible. Before (d). -/
def a007c (h : Holding) : Bool :=
  texanData h && !h.openData && h.accessibleFrom.any adversaryCountry

/-- § 174.007(d): "This section does not apply to the storage of genome
sequencing data ... that is collected as part of a clinical trial or other
biomedical research study subject to, or conducted in accordance with, 28 C.F.R.
Part 202." "This section" is read to lift (c) too
(`CaseLaw.studyExceptionLiftsAccessDuty`). -/
def d007d (h : Holding) : Bool := h.trialOrStudy && h.part202

/-- Open data is excepted from (c) only: keeping it in an adversary country
still breaks (a). -/
theorem open_data_stored_in_china_still_violates :
    let h : Holding := { storedIn := [.china], openData := true, accessibleFrom := [.china] }
    a007a h = true ∧ a007c h = false := by
  decide

/-- **What the words reach.** Any person located in an adversary country
includes the patient herself: data she can open from China is data accessible
there. -/
theorem traveller_access_violates (h : Holding) (ht : texanData h = true)
    (ho : h.openData = false) (ha : .china ∈ h.accessibleFrom) : a007c h = true := by
  have : h.accessibleFrom.any adversaryCountry = true :=
    List.any_eq_true.mpr ⟨_, ha, rfl⟩
  simp [a007c, ht, ho, this]

/-- **Two answers.** Study data under Part 202 that can be read from China: (d)
says "this section" does not apply, so no violation; but its object is "the
storage of" the data, and (c) is a duty about access, not storage. -/
theorem study_access_two_answers :
    ∃ h : Holding, d007d h = true ∧ a007c h = true :=
  ⟨{ accessibleFrom := [.china], trialOrStudy := true, part202 := true }, rfl, rfl⟩

/-! ## 5. § 174.008: the annual certification -/

/-- A certification received by the attorney general. -/
structure Certification where
  submitted : Day
  /-- Submitted by "an attorney representing" the entity. (b) -/
  byAttorney : Bool := false
  /-- It says the entity "is in compliance with this chapter". (a) -/
  statesCompliance : Bool := true
  deriving DecidableEq, Repr

/-- The last day to certify for `year`: "December 31", and under Gov't Code
§ 311.014(b) "If the last day of any period is a Saturday, Sunday, or legal
holiday, the period is extended to include the next day that is not". `holiday`
marks the legal holidays. **A choice:** see `CaseLaw.certificationOnAWeekend`. -/
def certificationDeadline (year : Nat) (holiday : Holidays := noHolidays) : Day :=
  (date year 12 31).rollPast fun d => isWeekend d || holiday d

/-- § 174.008(a): "Not later than December 31 of each year" the entity "shall
certify to the attorney general" that it is in compliance. Does this one serve
for calendar year `year`? A certification made in the days carried into the new
year also serves for the new year, in which it is made. -/
def a008a (year : Nat) (c : Certification) (holiday : Holidays := noHolidays) : Bool :=
  c.statesCompliance && decide (date year 1 1 ≤ c.submitted) &&
    decide (c.submitted ≤ certificationDeadline year holiday)

/-- § 174.008(b): "An attorney representing" the entity "shall submit the
certification". -/
def a008b (c : Certification) : Bool := c.byAttorney

/-- Was the duty of (a) and (b) met for `year`? -/
def certified (year : Nat) (cs : List Certification) (holiday : Holidays := noHolidays) : Bool :=
  cs.any fun c => a008a year c holiday && a008b c

example : certified 2025 [{ submitted := date 2025 12 31, byAttorney := true }] = true := by decide
example : certified 2025 [{ submitted := date 2026 1 1, byAttorney := true }] = false := by decide
/-- An officer who is not the entity's attorney cannot submit it. -/
example : certified 2026 [{ submitted := date 2026 6 1 }] = false := by decide
/-- 31 December 2028 is a Sunday and 1 January 2029 a holiday: Tuesday the 2nd is in
time for 2028, Wednesday the 3rd is not. -/
example : certified 2028 [{ submitted := date 2029 1 2, byAttorney := true }]
      (· == date 2029 1 1) = true ∧
    certified 2028 [{ submitted := date 2029 1 3, byAttorney := true }]
      (· == date 2029 1 1) = false := by decide

/-! ## 6. Violations, and § 174.009: the attorney general -/

/-- The things the chapter forbids or requires, as acts that can be broken. -/
inductive Violation where
  /-- § 174.005 -/
  | usedListedTechnology
  /-- § 174.006 -/
  | bankruptcyTransfer
  /-- § 174.007(a) -/
  | storedInAdversary
  /-- § 174.007(b) -/
  | insecureStorage
  /-- § 174.007(c) -/
  | accessibleFromAdversary
  /-- § 174.008 -/
  | noCertification
  deriving DecidableEq, Repr

/-- What an entity did and held. -/
structure Conduct where
  /-- The day of the use, storage and access described. -/
  day : Day
  /-- Each genome sequencer or software the entity itself used. A contractor's
  own use is not listed (`CaseLaw.useThroughContractor`). -/
  products : List Product := []
  holdings : List Holding := []
  transfers : List Transfer := []
  /-- Calendar years being asked about, whose last day to certify
  (`certificationDeadline`) has passed. -/
  deadlinesPassed : List Nat := []
  certifications : List Certification := []
  /-- Legal holidays that move a 31 December deadline; weekends need not be
  listed. -/
  legalHolidays : List Day := []
  deriving DecidableEq, Repr

/-- The breaches of § 174.007 by one holding, after (d). -/
def breaches007 (h : Holding) : List Violation :=
  if d007d h then [] else
    (if a007a h then [.storedInAdversary] else []) ++
    (if a007b h then [.insecureStorage] else []) ++
    (if a007c h then [.accessibleFromAdversary] else [])

/-- Every violation by this entity in this conduct: one for each forbidden
product, each breach of each holding, each forbidden transfer and each year
without a certification (how to count "each violation" is open,
`CaseLaw.countingViolations`). Nothing for an entity § 174.003 does not reach;
use, storage and access only from 1 September 2025 (Act § 2(a), taking the day
of the act as the day the cause of action accrues). -/
def violations (e : Entity) (c : Conduct) : List Violation :=
  if !a003 e then [] else
    (if act2a c.day then
        (c.products.filter a005).map (fun _ => .usedListedTechnology) ++
        c.holdings.flatMap breaches007
      else []) ++
    (c.transfers.filter a006).map (fun _ => .bankruptcyTransfer) ++
    (c.deadlinesPassed.filter fun y => decide (2025 ≤ y) &&
        !certified y c.certifications fun d => c.legalHolidays.contains d).map
      (fun _ => .noCertification)

/-- A sale to China's government outside bankruptcy: § 174.006 is silent, but data
the buyer can open in China breaks § 174.007(c). -/
example :
    let e : Entity := { researchFacility := true, genomeWorkInTexas := true }
    let sale : Transfer :=
      { filed := date 2026 6 1, recipient := { governmentOf := some .china } }
    let sold : Holding := { accessibleFrom := [.china] }
    a006 sale = false ∧
      violations e { day := date 2026 6 1, transfers := [sale], holdings := [sold] } =
        [.accessibleFromAdversary] := by
  decide

/-- The attorney's certification of Tuesday 2 January 2029 leaves no violation for
2028. -/
example :
    violations { researchFacility := true, genomeWorkInTexas := true }
      { day := date 2029 2 1, deadlinesPassed := [2028], legalHolidays := [date 2029 1 1],
        certifications := [{ submitted := date 2029 1 2, byAttorney := true }] } = [] := by
  decide

/-- § 174.009(a): "The attorney general may investigate an allegation of a
violation of this chapter." -/
def a009a (allegationOfViolation : Bool) : Bool := allegationOfViolation

/-- § 174.009(b): "Any person may notify the attorney general of a violation or
potential violation of this chapter." No condition; the section gives the
notifier no protection or reward. -/
def a009b : Bool := true

/-- Storing data with a storage company changes nothing. -/
theorem storage_company_does_not_excuse (h : Holding) (b : Bool) :
    breaches007 { h with throughStorageCompany := b } = breaches007 h := rfl

/-- An entity outside the chapter violates nothing in it. -/
theorem not_covered_no_violations (e : Entity) (c : Conduct) (h : a003 e = false) :
    violations e c = [] := by
  simp [violations, h]

/-! ## 7. § 174.010: the civil penalty -/

/-- § 174.010(a): "liable to this state for a civil penalty of $10,000 for each
violation". A fixed sum, not a maximum; no intent or notice is asked. -/
def a010a (violationCount : Nat) : Cents := violationCount * 10_000_00

/-- The penalty on what `violations` finds. -/
def civilPenalty (e : Entity) (c : Conduct) : Cents := a010a (violations e c).length

/-- Who sues for the penalty. -/
inductive Suitor where
  | attorneyGeneral
  | anyoneElse
  deriving DecidableEq, Repr

/-- § 174.010(b): "The attorney general may bring an action to recover the civil
penalty". -/
def a010b : Suitor → Bool
  | .attorneyGeneral => true
  | .anyoneElse => false

/-- Where the State sues. -/
structure Forum where
  districtCourt : Bool := false
  travisCounty : Bool := false
  /-- "any part of the violation occurs" in the county. -/
  partOfViolationThere : Bool := false
  deriving DecidableEq, Repr

/-- § 174.010(c): "in a district court in: (1) Travis County; or (2) a county in
which any part of the violation occurs." -/
def a010c (f : Forum) : Bool := f.districtCourt && (f.travisCounty || f.partOfViolationThere)

/-- § 174.010(d): where a collected penalty goes. -/
def a010d : String := "state treasury, to the credit of the general revenue fund"

/-- An expense of the attorney general: court costs, attorney's fees,
investigative costs, witness fees, deposition expenses and the like. -/
structure Expense where
  /-- "incurred in obtaining a civil penalty under this section". -/
  incurredObtainingPenalty : Bool := false
  /-- The reasonable amount of it. -/
  reasonableAmount : Cents := 0
  deriving DecidableEq, Repr

/-- § 174.010(e): the attorney general "may recover reasonable expenses incurred
in obtaining a civil penalty", "including" those listed. -/
def a010e (xs : List Expense) : Cents :=
  ((xs.filter (·.incurredObtainingPenalty)).map (·.reasonableAmount)).sum

/-- Penalty and expenses together. -/
def stateRecovery (e : Entity) (c : Conduct) (xs : List Expense) : Cents :=
  civilPenalty e c + a010e xs

example : a010a 1 = 10_000_00 := by decide
example : a010a 250 = 2_500_000_00 := by decide

/-! ## 8. § 174.011: the private action -/

/-- A would-be plaintiff. -/
structure Claimant where
  /-- "A resident of this state". -/
  texasResident : Bool := false
  /-- A patient of the defendant. -/
  patient : Bool := false
  /-- A research subject of the defendant. -/
  researchSubject : Bool := false
  /-- She "is harmed by the storage or use" of her own genome sequencing data. -/
  harmed : Bool := false
  /-- The part of the defendant's conduct that was storage or use of *her* data
  and harmed her. -/
  ownData : Conduct
  /-- The day her cause of action accrued. -/
  accrued : Day
  actualDamages : Cents := 0
  /-- The statutory damages the factfinder would fix, up to the limit. -/
  statutoryFound : Cents := 0
  courtCostsAndFees : Cents := 0
  deriving DecidableEq, Repr

/-- "harmed by the storage or use": every violation but the missing
certification is storage or use of data. A bankruptcy sale is counted
(`CaseLaw.transferIsUse`). -/
def storageOrUse : Violation → Bool
  | .usedListedTechnology | .storedInAdversary | .insecureStorage
  | .accessibleFromAdversary | .bankruptcyTransfer => true
  | .noCertification => false

/-- The violations that touched her data. -/
def violationsToClaimant (e : Entity) (k : Claimant) : List Violation :=
  (violations e k.ownData).filter storageOrUse

/-- § 174.011(a), who may sue: "A resident of this state who is a patient or
research subject" of a covered entity "and who is harmed by the storage or use
of the patient's or subject's genome sequencing data in violation of this
chapter". -/
def a011a (e : Entity) (k : Claimant) : Bool :=
  k.texasResident && (k.patient || k.researchSubject) && k.harmed &&
    act2a k.accrued && !(violationsToClaimant e k).isEmpty

/-- § 174.011(a)(1)(B): "statutory damages in an amount not to exceed $5,000 for
each violation". -/
def a011a1B (violationCount : Nat) : Cents := violationCount * 5_000_00

/-- § 174.011(a)(1): "the greater of" actual damages or statutory damages. -/
def a011a1 (actual statutoryFound : Cents) (violationCount : Nat) : Cents :=
  max actual (min statutoryFound (a011a1B violationCount))

/-- § 174.011(a)(1)–(2): what she obtains, with "court costs and reasonable
attorney's fees"; nothing if she may not sue. -/
def privateRecovery (e : Entity) (k : Claimant) : Cents :=
  if a011a e k then
    a011a1 k.actualDamages k.statutoryFound (violationsToClaimant e k).length + k.courtCostsAndFees
  else 0

example : a011a1 2_000_00 50_000_00 3 = 15_000_00 := by decide
example : a011a1 40_000_00 15_000_00 3 = 40_000_00 := by decide
example : a011a1 0 0 3 = 0 := by decide

/-- § 174.011(b): the action "may be brought in the county in which the
plaintiff resides". A permission; it does not say "only". -/
def a011b (plaintiffResidesInCounty : Bool) : Bool := plaintiffResidesInCounty

/-- The exemplary damages rules of Civil Practice and Remedies Code ch. 41. -/
inductive ExemplaryRule where
  /-- § 41.003: clear and convincing proof of fraud, malice or gross
  negligence; a unanimous jury. -/
  | standards41003
  /-- § 41.004: no exemplary damages without actual damages, or with multiplied
  recovery. -/
  | preclusion41004
  /-- Any other rule of ch. 41. -/
  | otherChapter41
  deriving DecidableEq, Repr

/-- § 174.011(c): "Sections 41.003 and 41.004, Civil Practice and Remedies Code,
do not apply". Does the rule apply to this action, as far as (c) says? -/
def a011c : ExemplaryRule → Bool
  | .standards41003 | .preclusion41004 => false
  | .otherChapter41 => true

/-- **Gap.** A customer who bought a test and is neither patient nor research
subject has no action, whatever was done with her data. -/
theorem customer_has_no_action (e : Entity) (k : Claimant)
    (h : k.patient = false) (h' : k.researchSubject = false) : a011a e k = false := by
  simp [a011a, h, h']

/-- A missed certification alone gives no private action. -/
theorem certification_alone_gives_no_action (e : Entity) (k : Claimant)
    (hp : k.ownData.products = []) (hh : k.ownData.holdings = [])
    (ht : k.ownData.transfers = []) : a011a e k = false := by
  have key : violationsToClaimant e k = [] := by
    unfold violationsToClaimant violations
    split
    · rfl
    · simp only [hp, hh, ht, List.filter_nil, List.map_nil, List.flatMap_nil, List.append_nil,
        ite_self, List.nil_append, List.filter_eq_nil_iff, List.mem_map]
      rintro v ⟨_, _, rfl⟩
      simp [storageOrUse]
  simp [a011a, key]

/-- A covered entity that holds no data at all still owes $10,000 for a year it
did not certify. -/
theorem certification_owed_without_data :
    let e : Entity := { researchFacility := true, genomeWorkInTexas := true }
    civilPenalty e { day := date 2026 1 1, deadlinesPassed := [2025] } = 10_000_00 := by
  decide

/-! ## 9. Open questions -/

namespace CaseLaw

def maduroRegimeNotACountry : OpenQuestion where
  sections := [(.HS, "174.002"), (.HS, "174.005"), (.HS, "174.006"), (.HS, "174.007")]
  question := "15 C.F.R. § 791.4(a)(6) lists a person, the Maduro Regime, not a country. Is \
    Venezuela \"a country that is a foreign adversary\" for domicile, storage and access?"
  assumed := "No (`adversaryCountry`); the regime itself is \"a foreign adversary\" (`listed1`)."

theorem maduroRegimeNotACountry_settled : Settled maduroRegimeNotACountry := sorry

def domicileClauseA : OpenQuestion where
  sections := [(.HS, "174.002")]
  question := "\"formed, incorporated, or registered and headquartered\": must an organization \
    be headquartered in the country where it is formed or incorporated, or does formation or \
    incorporation alone give a domicile?"
  assumed := "Headquarters must be there too (`d002_2A`)."

theorem domicileClauseA_settled : Settled domicileClauseA := sorry

def ownedOrControlledModifiesAffiliate : OpenQuestion where
  sections := [(.HS, "174.005"), (.HS, "174.006")]
  question := "In \"an owned or controlled subsidiary or affiliate of\", must an affiliate be \
    owned or controlled by the listed-country organization, or is any affiliate enough?"
  assumed := "It must be owned or controlled (`listed4`)."

theorem ownedOrControlledModifiesAffiliate_settled :
    Settled ownedOrControlledModifiesAffiliate := sorry

def workMustBeInTexas : OpenQuestion where
  sections := [(.HS, "174.003")]
  question := "Does \"in this state\" ask that the research or testing be done in Texas, or \
    does an out-of-state laboratory that sells tests to Texans and sequences their samples \
    elsewhere conduct testing \"in this state\"?"
  assumed := "The work must be done in Texas (`Entity.genomeWorkInTexas`)."

theorem workMustBeInTexas_settled : Settled workMustBeInTexas := sorry

def purposeIsNotADuty : OpenQuestion where
  sections := [(.HS, "174.004"), (.HS, "174.010")]
  question := "Is it a violation of the chapter to give a foreign adversary access to Texans' \
    genetic information in a way no operative section names (such as a sale outside \
    bankruptcy to a listed company that leaves the data closed to everyone in an adversary country), given the purpose stated in § 174.004(a)?"
  assumed := "No: only §§ 174.005–174.008 can be violated (`violations`)."

theorem purposeIsNotADuty_settled : Settled purposeIsNotADuty := sorry

def studyExceptionLiftsAccessDuty : OpenQuestion where
  sections := [(.HS, "174.007")]
  question := "§ 174.007(d) says \"this section does not apply to the storage of\" study data \
    under 28 C.F.R. Part 202. Does that lift the access duty of (c), or only the storage \
    rules of (a) and (b)?"
  assumed := "All of the section, (c) included (`breaches007`)."

theorem studyExceptionLiftsAccessDuty_settled : Settled studyExceptionLiftsAccessDuty := sorry

def reasonableSecurity : OpenQuestion where
  sections := [(.HS, "174.007")]
  question := "What are \"reasonable encryption methods\" and \"other cybersecurity best \
    practices\", and is \"ensure ... inaccessible\" met by reasonable blocking or only by \
    actual inaccessibility?"
  assumed := "Encryption, an access restriction and some other practice, if present, are not \
    counted as broken; access is judged by what a person abroad can in fact do (`a007b`, \
    `a007c`)."

theorem reasonableSecurity_settled : Settled reasonableSecurity := sorry

def countingViolations : OpenQuestion where
  sections := [(.HS, "174.010"), (.HS, "174.011")]
  question := "What is \"each violation\": each product, dataset, resident, record, access or \
    day?"
  assumed := "One for each forbidden product, each duty broken for each holding, each \
    forbidden transfer and each uncertified year (`violations`)."

theorem countingViolations_settled : Settled countingViolations := sorry

def useThroughContractor : OpenQuestion where
  sections := [(.HS, "174.005")]
  question := "Does an entity \"use\" a genome sequencer or software when a contract laboratory \
    or cloud service runs it on the entity's samples or data? (§ 174.007(b) names storage \
    through a contractor; § 174.005 says nothing about one.)"
  assumed := "No: only the entity's own use (`Conduct.products`); a contractor that does the \
    work in Texas is covered in its own right."

theorem useThroughContractor_settled : Settled useThroughContractor := sorry

def transferIsUse : OpenQuestion where
  sections := [(.HS, "174.011"), (.HS, "174.006")]
  question := "Is a person harmed by a sale of her data in bankruptcy harmed by its \"storage \
    or use\", so that she may sue under § 174.011?"
  assumed := "Yes (`storageOrUse`)."

theorem transferIsUse_settled : Settled transferIsUse := sorry

def certificationOnAWeekend : OpenQuestion where
  sections := [(.HS, "174.008"), (.HS, "1.002"), (.GV, "311.014")]
  question := "§ 174.008(a) asks for a certification 'Not later than December 31 of each \
    year'. If that day is a Saturday, Sunday, or legal holiday, does Gov't Code § 311.014(b) \
    let one made on the next business day count for that year, and does the same \
    certification, made in the new year, also count for the new one?"
  assumed := "Yes to both (`certificationDeadline`, `a008a`)."

theorem certificationOnAWeekend_settled : Settled certificationOnAWeekend := sorry

def accessDutyAfterSale : OpenQuestion where
  sections := [(.HS, "174.007"), (.HS, "174.006")]
  question := "Does the duty of § 174.007(c) to ensure that Texans' data 'is inaccessible to \
    any person located within' an adversary country reach data the entity has sold or \
    transferred outside bankruptcy, so that a sale giving a person there access breaks it?"
  assumed := "Yes: the words name the data, not only what the entity still holds \
    (`Conduct.holdings`, `breaches007`)."

theorem accessDutyAfterSale_settled : Settled accessDutyAfterSale := sorry

end CaseLaw

end TxLaw.Rules.HS.GenomicAct
