import TxLaw.Rules.Core

/-!
# City rules outside city limits, dangerous buildings, permit vesting and land sales

Local Government Code §§ 212.003 (extension of rules to extraterritorial
jurisdiction), 214.0012 (judicial review of a dangerous-structure order),
245.002 (uniformity of permit requirements) and 272.001 (notice and bidding
for the sale of political subdivision land), from the official text as
downloaded (current through the 89th Legislature, 2025). `Etj` is § 212.003,
`DangerousStructure` is § 214.0012, `Uniformity` is § 245.002 with the
applicability and exemption rules it turns on (§§ 245.003, 245.004), and
`LandSale` is § 272.001 with the municipal auction route of § 253.008.

**Modelled.** § 212.001(1) (what the extraterritorial jurisdiction is) and
§ 212.003(a)–(c). § 214.0012(a)–(i). § 245.002(a)–(g), including the text of
(a) for a project commenced before April 27, 2005; § 245.003; § 245.004(1)–(11).
§ 272.001(a)–(l); § 253.008; and the exemption of § 253.001(g).

Six answers from Texas courts are followed (`CaseLaw`): a minimum lot size that
controls density regulates units per acre (*Town of Annetta South v. Seadrift*);
a water quality control ordinance is outside §§ 212.002–212.003 (*Quick v. City
of Austin*), which the words of § 212.003 do not show; a petition's missing
verification is waived unless excepted to (*City of Houston v. Carlson*); a
zoning rule that affects property classification is not exempt under
§ 245.004(2) (*FLCT v. City of Frisco*); a county filing fixes nothing for a
city's permits (*Shumaker v. City of Austin*, a mining permit); and a sale under
§ 272.001(a) needs an appraisal (*Killam Ranch v. Webb County*).

**Not modelled.** Plat agreements between a city and a county (§§ 212.0025,
242.001) and how Chapter 42 measures the extraterritorial jurisdiction; what
else authorizes a regulation there. Under § 214.0012: the grounds and hearing
of § 214.001 itself, what "substantial evidence" requires, the Rules of Appellate
Procedure, and that a takings claim is not bound by the substantial evidence
finding (*City of Dallas v. Stewart*, Tex. 2012; the majority opinion is not on
disk, so nothing is recorded here). Under Chapter 245: what is a "permit" or
"project" (§ 245.001, given as findings), the conditions on which § 245.005
allows an expiration date for a dormant project (taken as findings), remedies
(§ 245.006), county buildings (§ 245.007), the predecessor statute (former
Gov't Code ch. 481), older lists in § 245.004, and a plat or related-permit
filing with the county that § 242.001(c) or § 242.003(c) keeps effective after
the city's extraterritorial jurisdiction changes. Under chapter
272: county sales under §§ 263.001 and 263.007 (the latter "an alternative
procedure to" § 272.001); park elections (§ 253.001(b)); other conveyance
statutes; and the Constitution's ban on gratuitous grants (art. III, § 52), so a
donation this section does not reach is not thereby lawful. Nor the older texts
of § 212.003 (amended 2001 and 2003), § 214.0012 (signature confirmation was
added later) or § 272.001. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LG.PlattingPermitsAndLandSales

/-- The day a period ends after Gov't Code § 311.014(b), which Local Gov't Code
§ 1.002 applies: "If the last day of any period is a Saturday, Sunday, or legal
holiday, the period is extended to include the next day that is not a Saturday,
Sunday, or legal holiday." Which days are legal holidays is the caller's. -/
def rolled (holiday : Holidays) (d : Day) : Day := d.rollPast (fun x => isWeekend x || holiday x)

def cites : List (Code × String) :=
  [(.LG, "1.002"), (.LG, "212.001"), (.LG, "212.002"), (.LG, "212.003"), (.LG, "214.001"),
   (.LG, "214.0012"), (.LG, "245.001"), (.LG, "245.002"), (.LG, "245.003"), (.LG, "245.004"),
   (.LG, "245.005"), (.LG, "253.001"), (.LG, "253.008"), (.LG, "263.007"), (.LG, "272.001"),
   (.GV, "311.014"), (.WA, "13.002")]

#guard citesExist cites

namespace Etj

/-! ## 1. §§ 212.001(1) and 212.003: city rules outside the city limits -/

/-- § 212.001(1): the jurisdiction "as determined under Chapter 42, except that
for a municipality that has a population of 5,000 or more and is located in a
county bordering the Rio Grande River, 'extraterritorial jurisdiction' means the
area outside the municipal limits but within five miles of those limits."
`feetOutside` is the distance outside the limits (`0` is inside them);
`underChapter42` is Chapter 42's answer. -/
def s212_001_1 (population : Nat) (countyBordersRioGrande : Bool) (feetOutside : Nat)
    (underChapter42 : Bool) : Bool :=
  if 5_000 ≤ population && countyBordersRioGrande then 0 < feetOutside && feetOutside ≤ 5 * 5_280
  else underChapter42

#guard s212_001_1 5_000 true 26_400 false && !s212_001_1 5_000 true 26_401 true
#guard s212_001_1 4_999 true 30_000 true && !s212_001_1 9_000 true 0 true

/-- The kind of ordinance a city would extend. -/
inductive OrdinanceKind where
  /-- "municipal ordinances adopted under Section 212.002" (plats and subdivisions). -/
  | platRules212002
  /-- "other municipal ordinances relating to access to public roads" -/
  | roadAccess
  /-- "... or the pumping, extraction, and use of groundwater". `userIsRetailPublicUtility`:
  the user regulated is a "retail public utility" (Water Code § 13.002).
  `toPreventThreat`: "for the purpose of preventing the use or contact with
  groundwater that presents an actual or potential threat to human health". -/
  | groundwater (userIsRetailPublicUtility toPreventThreat : Bool)
  | other
  deriving DecidableEq, Repr

/-- § 212.003(a), first sentence: "The governing body of a municipality by
ordinance may extend to the extraterritorial jurisdiction" the listed ordinances.

**A choice:** "by persons other than retail public utilities" and "for the
purpose of preventing ..." belong to the groundwater clause only
(`CaseLaw.groundwaterClauses`). -/
def s212_003_a_extends (byOrdinance : Bool) : OrdinanceKind → Bool
  | .platRules212002 | .roadAccess => byOrdinance
  | .groundwater utility threat => byOrdinance && !utility && threat
  | .other => false

#guard s212_003_a_extends true .platRules212002 && !s212_003_a_extends false .platRules212002
#guard s212_003_a_extends true (.groundwater false true) && !s212_003_a_extends true (.groundwater true true)
#guard !s212_003_a_extends true (.groundwater false false) && !s212_003_a_extends true .other

/-- An on-site system serving the tract. § 212.003(a)(5)(B)(ii) -/
structure OnSite where
  /-- A septic system (a); otherwise a water well (b). -/
  septic : Bool
  constructed : Day
  /-- A septic system fails "to provide adequate services"; a well fails "to
  provide an adequate supply of safe drinking water". -/
  failsToBeAdequate : Bool
  deriving DecidableEq, Repr

/-- What § 212.003(a)(5) asks about a water or wastewater facility and the
developed tract it would serve. -/
structure WaterFacility where
  /-- (A): "meets the minimum standards established for water or wastewater
  facilities by state and federal regulatory entities". -/
  meetsMinimumStandards : Bool
  /-- (B)(i): the population of the county the tract is in. -/
  countyPopulation : Nat
  /-- (B)(ii) -/
  servedBy : List OnSite
  deriving DecidableEq, Repr

/-- (a)(5)(B)(ii)(a)–(b): "constructed before September 1, 2001, that fail". -/
def OnSite.qualifies (s : OnSite) : Bool := s.constructed < date 2001 9 1 && s.failsToBeAdequate

/-- (a)(5)(A) and (B): the two conditions of subdivision (5), joined by "and". -/
def s212_003_a5 (f : WaterFacility) : Bool :=
  f.meetsMinimumStandards && 2_800_000 ≤ f.countyPopulation && f.servedBy.any OnSite.qualifies

/-- What a rule applied outside the city controls, expressly or implicitly. -/
inductive Subject where
  /-- (a)(1): "the use of any building or property for business, industrial,
  residential, or other purposes". -/
  | use
  /-- (a)(2): "the bulk, height, or number of buildings constructed on a
  particular tract of land". -/
  | bulkHeightNumber
  /-- (a)(3): "the size of a building that can be constructed on a particular
  tract of land", floor-area ratios included. -/
  | buildingSize
  /-- (a)(4): "the number of residential units that can be built per acre of land". -/
  | unitsPerAcre
  /-- (a)(5): "the size, type, or method of construction of a water or
  wastewater facility", which is barred only on the facts of (A) and (B). -/
  | waterFacility (f : WaterFacility)
  | somethingElse
  deriving DecidableEq, Repr

def Subject.listed : Subject → Bool
  | .use | .bulkHeightNumber | .buildingSize | .unitsPerAcre => true
  | .waterFacility f => s212_003_a5 f
  | .somethingElse => false

/-- A regulation a city applies in its extraterritorial jurisdiction. -/
structure Regulation where
  /-- Everything it controls. A rule that controls a subject indirectly counts
  (`CaseLaw.unitsPerAcreImplicit_ruling`). -/
  subjects : List Subject
  /-- "unless otherwise authorized by state law" -/
  authorizedByStateLaw : Bool := false
  /-- A water control measure designed to protect water quality and not a zoning
  regulation (`CaseLaw.waterQualityMeasure_ruling`). -/
  waterQualityMeasure : Bool := false
  deriving DecidableEq, Repr

/-- § 212.003(a), second sentence: "unless otherwise authorized by state law, in
its extraterritorial jurisdiction a municipality shall not regulate" (1)–(5).
`true` = barred. -/
def s212_003_a_barred (r : Regulation) : Bool :=
  !r.authorizedByStateLaw && !r.waterQualityMeasure && r.subjects.any Subject.listed

/-- An extension that § 212.003(a) does not defeat: one both sentences permit, or
a water quality measure, which the section does not govern
(`CaseLaw.waterQualityMeasure_ruling`); the city's authority for such a measure
is not modelled. -/
def validExtension (byOrdinance : Bool) (k : OrdinanceKind) (r : Regulation) : Bool :=
  r.waterQualityMeasure || (s212_003_a_extends byOrdinance k && !s212_003_a_barred r)

/-- A two-acre minimum lot size that controls density. -/
def minimumLotSize : Regulation := { subjects := [.unitsPerAcre] }

#guard s212_003_a_barred minimumLotSize
#guard !validExtension true .platRules212002 minimumLotSize
#guard validExtension true .platRules212002 { subjects := [.somethingElse] }
#guard !s212_003_a_barred { subjects := [.buildingSize], authorizedByStateLaw := true }
#guard validExtension true .other { subjects := [.buildingSize], waterQualityMeasure := true }

/-- A failing septic system from 2000 in a county of 2.8 million: the facility
rule is barred. One built on September 1, 2001, is not "before". -/
def sampleFacility (built : Day) (pop : Nat) : WaterFacility :=
  { meetsMinimumStandards := true, countyPopulation := pop,
    servedBy := [{ septic := true, constructed := built, failsToBeAdequate := true }] }

#guard s212_003_a5 (sampleFacility (date 2000 5 1) 2_800_000)
#guard !s212_003_a5 (sampleFacility (date 2001 9 1) 3_000_000)
#guard !s212_003_a5 (sampleFacility (date 2000 5 1) 2_799_999)

/-- § 212.003(b): "A fine or criminal penalty prescribed by the ordinance does
not apply to a violation in the extraterritorial jurisdiction." -/
def s212_003_b_penaltyApplies (violationInEtj : Bool) : Bool := !violationInEtj

#guard s212_003_b_penaltyApplies false && !s212_003_b_penaltyApplies true

/-- § 212.003(c): "entitled to appropriate injunctive relief in district court to
enjoin a violation of municipal ordinances or codes applicable in the
extraterritorial jurisdiction." -/
def s212_003_c (applicableInEtj violated inDistrictCourt : Bool) : Bool :=
  applicableInEtj && violated && inDistrictCourt

#guard s212_003_c true true true && !s212_003_c true true false && !s212_003_c false true true

/-- Absent other authority or a water quality measure, any rule that controls
units per acre is barred, whatever else it does. -/
theorem units_per_acre_barred (r : Regulation) (h : .unitsPerAcre ∈ r.subjects)
    (ha : r.authorizedByStateLaw = false) (hw : r.waterQualityMeasure = false) :
    s212_003_a_barred r = true := by
  simp only [s212_003_a_barred, ha, hw, Bool.not_false, Bool.true_and, List.any_eq_true]
  exact ⟨_, h, rfl⟩

/-- Outside the city an extended ordinance is enforced by injunction, never by
the ordinance's fine. -/
theorem etj_injunction_not_fine :
    s212_003_b_penaltyApplies true = false ∧ s212_003_c true true true = true := by decide

/-- Subdivision (5) bars nothing in a county under 2.8 million. -/
theorem a5_needs_the_large_county (f : WaterFacility) (h : f.countyPopulation < 2_800_000) :
    s212_003_a5 f = false := by
  have : decide (2_800_000 ≤ f.countyPopulation) = false := decide_eq_false (Nat.not_le.mpr h)
  simp [s212_003_a5, this]

end Etj

namespace DangerousStructure

/-! ## 2. § 214.0012: review of a dangerous-structure order -/

inductive Interest where
  | owner | lienholder | mortgagee | other
  deriving DecidableEq, Repr

structure Person where
  interest : Interest
  /-- "of record". **A choice:** it qualifies all three
  (`CaseLaw.ofRecordScope`). -/
  ofRecord : Bool := true
  /-- "jointly or severally aggrieved by an order" -/
  aggrieved : Bool := true
  deriving DecidableEq, Repr

/-- § 214.0012(a), who may petition: "Any owner, lienholder, or mortgagee of
record of property jointly or severally aggrieved by an order of a municipality
issued under Section 214.001". -/
def s214_0012_a_standing (p : Person) (orderUnder214001 : Bool) : Bool :=
  orderUnder214001 && p.interest != .other && p.ofRecord && p.aggrieved

#guard s214_0012_a_standing { interest := .lienholder } true
#guard !s214_0012_a_standing { interest := .other } true && !s214_0012_a_standing { interest := .owner } false

/-- A copy of the final decision sent or handed to one person. -/
inductive Copy where
  /-- "personally delivered to them", on that day. -/
  | personallyDelivered (day : Day)
  /-- "mailed to them by first class mail with certified return receipt
  requested": the period runs from the mailing. -/
  | certifiedMail (mailed : Day)
  /-- "delivered to them by the United States Postal Service using signature
  confirmation service": the period runs from the delivery. -/
  | signatureConfirmation (delivered : Day)
  /-- Any other way. -/
  | otherWay (day : Day)
  deriving DecidableEq, Repr

/-- The day a copy starts the period, if it is one of the three ways named. -/
def Copy.starts : Copy → Option Day
  | .personallyDelivered d | .certifiedMail d | .signatureConfirmation d => some d
  | .otherWay _ => none

/-- The day this person's period starts. **A choice:** when more than one
qualifying copy reaches the same person, the first starts it
(`CaseLaw.severalCopies`). -/
def startDay (copies : List Copy) : Option Day :=
  (copies.filterMap Copy.starts).foldl (fun a d => some (a.elim d (·.earlier d))) none

/-- (a): "within 30 calendar days after the respective dates". The last day of
this person's period, carried past a weekend or holiday (**a choice** for a
period in "calendar days": `CaseLaw.calendarDaysRoll`). `none`: no qualifying
copy, so no period has begun. -/
def lastDay (holiday : Holidays) (copies : List Copy) : Option Day :=
  (startDay copies).map fun d => rolled holiday (d.plus 30)

structure Petition where
  filed : Day
  inDistrictCourt : Bool := true
  /-- "a verified petition" -/
  verified : Bool := true
  /-- The city specially excepted to a missing verification. -/
  verificationObjected : Bool := true
  /-- "setting forth that the decision is illegal, in whole or in part" -/
  setsForthIllegality : Bool := true
  /-- "and specifying the grounds of the illegality" -/
  specifiesGrounds : Bool := true
  deriving DecidableEq, Repr

/-- (a): the petition's contents and court.

A missing verification defeats the petition only if objected to: the Fourteenth
Court of Appeals holds the defect not jurisdictional and waived by not specially
excepting (`CaseLaw.unverifiedPetition_ruling`). -/
def Petition.proper (p : Petition) : Bool :=
  p.inDistrictCourt && (p.verified || !p.verificationObjected) && p.setsForthIllegality &&
    p.specifiesGrounds

/-- (a): "must be filed ... within 30 calendar days". A petition filed before
any period has begun is not late. -/
def timely (holiday : Holidays) (copies : List Copy) (filed : Day) : Bool :=
  (lastDay holiday copies).all (filed ≤ ·)

/-- The district court may review the order on this person's petition. -/
def reviewable (holiday : Holidays) (p : Person) (orderUnder214001 : Bool) (copies : List Copy)
    (pet : Petition) : Bool :=
  s214_0012_a_standing p orderUnder214001 && pet.proper && timely holiday copies pet.filed

/-- (a): "or such decision shall become final as to each of them upon the
expiration of each such 30 calendar day period." Final as to this person on
`today`: the period has expired with no proper petition filed in it. -/
def finalAsTo (holiday : Holidays) (copies : List Copy) (pet : Option Petition) (today : Day) : Bool :=
  (lastDay holiday copies).any fun l => l < today && !(pet.any fun q => q.proper && q.filed ≤ l)

-- Delivered Thursday 1 January 2026: the 30th day is Saturday the 31st, so Monday 2 February.
#guard lastDay noHolidays [.personallyDelivered (date 2026 1 1)] == some (date 2026 2 2)
#guard timely noHolidays [.certifiedMail (date 2026 1 1)] (date 2026 2 2)
#guard !timely noHolidays [.certifiedMail (date 2026 1 1)] (date 2026 2 3)
#guard startDay [.signatureConfirmation (date 2026 1 9), .certifiedMail (date 2026 1 5)] == some (date 2026 1 5)
#guard startDay [.otherWay (date 2026 1 5)] == none
#guard finalAsTo noHolidays [.personallyDelivered (date 2026 1 1)] none (date 2026 2 3)
#guard !finalAsTo noHolidays [.personallyDelivered (date 2026 1 1)] none (date 2026 2 2)
#guard !finalAsTo noHolidays [.personallyDelivered (date 2026 1 1)]
  (some { filed := date 2026 2 2 }) (date 2026 3 1)
#guard reviewable noHolidays { interest := .owner } true [.certifiedMail (date 2026 1 1)]
  { filed := date 2026 1 20 }
#guard !reviewable noHolidays { interest := .owner } true [] { filed := date 2026 1 20, verified := false }
#guard Petition.proper { filed := date 2026 1 20, verified := false, verificationObjected := false }

/-- (b): the writ "shall prescribe ... the time within which a return on the writ
must be made, which must be longer than 10 days, and served on the relator or
the relator's attorney." -/
def s214_0012_b (returnDays : Nat) (servedOnRelatorOrAttorney : Bool) : Bool :=
  10 < returnDays && servedOnRelatorOrAttorney

#guard s214_0012_b 11 true && !s214_0012_b 10 true && !s214_0012_b 20 false

inductive PaperForm where
  | original | certifiedCopy | swornCopy | unattestedCopy
  deriving DecidableEq, Repr

/-- (c): the city "may not be required to return the original papers", and "it is
sufficient for the municipality to return certified or sworn copies". -/
def s214_0012_c_sufficient : PaperForm → Bool
  | .original | .certifiedCopy | .swornCopy => true
  | .unattestedCopy => false

/-- (c): may the city be made to send the originals? -/
def s214_0012_c_originalsRequired : Bool := false

#guard s214_0012_c_sufficient .swornCopy && !s214_0012_c_sufficient .unattestedCopy
#guard !s214_0012_c_originalsRequired

/-- (d): the return "must concisely set forth other facts as may be pertinent and
material to show the grounds of the decision appealed from and shall be
verified." -/
def s214_0012_d (concise setsForthPertinentFacts verified : Bool) : Bool :=
  concise && setsForthPertinentFacts && verified

#guard s214_0012_d true true true && !s214_0012_d true true false

/-- (e): "The issuance of the writ does not stay proceedings on the decision
appealed from." Only something else can: a separate order. -/
def s214_0012_e_stayed (_writIssued otherOrderStays : Bool) : Bool := otherOrderStays

#guard !s214_0012_e_stayed true false && s214_0012_e_stayed true true

inductive Standard where
  | substantialEvidence | trialDeNovo
  deriving DecidableEq, Repr

/-- (f): the appeal "shall be limited to a hearing under the substantial
evidence rule." -/
def s214_0012_f_standard : Standard := .substantialEvidence

/-- (f): "The court may reverse or affirm, in whole or in part, or may modify". -/
inductive Disposition where
  | affirmed
  | reversed
  | affirmedInPartReversedInPart
  | modified
  deriving DecidableEq, Repr

#guard s214_0012_f_standard == .substantialEvidence

/-- (g): "Costs may not be allowed against the municipality." What of `sought`
may be taxed against it. -/
def s214_0012_g_costsAgainstCity (_sought : Cents) : Cents := 0

#guard s214_0012_g_costsAgainstCity 500_00 == 0

/-- (h): "If the decision of the municipality is affirmed or not substantially
reversed but only modified, the district court shall allow to the municipality
all attorney's fees and other costs and expenses incurred". `substantiallyReversed`
is a finding about a partial reversal or a modification.

**A choice:** a partial reversal that is not substantial counts as "not
substantially reversed but only modified" (`CaseLaw.partialReversalFees`). -/
def s214_0012_h_mandatory (d : Disposition) (substantiallyReversed : Bool) : Bool :=
  match d with
  | .affirmed => true
  | .reversed => false
  | .affirmedInPartReversedInPart | .modified => !substantiallyReversed

/-- (h): what the court "shall allow to the municipality": "all attorney's fees
and other costs and expenses incurred by it". -/
def s214_0012_h_award (d : Disposition) (substantiallyReversed : Bool) (incurred : Cents) : Cents :=
  if s214_0012_h_mandatory d substantiallyReversed then incurred else 0

/-- (h): against whom the judgment "may be entered". -/
inductive Debtor where
  | propertyOwner | lienholder | mortgagee
  /-- One of "all persons subject to the proceedings before the municipality". -/
  | subjectToCityProceedings
  | stranger
  deriving DecidableEq, Repr

def s214_0012_h_against : Debtor → Bool
  | .stranger => false
  | _ => true

#guard s214_0012_h_award .affirmed false 5_000_00 == 5_000_00
#guard s214_0012_h_award .modified false 5_000_00 == 5_000_00
#guard s214_0012_h_award .modified true 5_000_00 == 0
#guard s214_0012_h_award .reversed false 5_000_00 == 0
#guard s214_0012_h_against .mortgagee && !s214_0012_h_against .stranger

/-- (i): an appeal where "a municipality with a population of 500,000 or more is
a party is governed by the procedures for accelerated appeals in civil cases". -/
def s214_0012_i_accelerated (cityIsParty : Bool) (population : Nat) : Bool :=
  cityIsParty && 500_000 ≤ population

/-- (i): "The district court shall render its final order or judgment with the
least possible delay." **A choice:** the sentence is about the appeals (i)'s
first sentence describes (`CaseLaw.leastDelayScope`). -/
def s214_0012_i_leastDelay (cityIsParty : Bool) (population : Nat) : Bool :=
  s214_0012_i_accelerated cityIsParty population

#guard s214_0012_i_accelerated true 500_000 && !s214_0012_i_accelerated true 499_999
#guard !s214_0012_i_accelerated false 2_000_000 && s214_0012_i_leastDelay true 2_000_000

/-- The city never pays costs, and recovers its own whenever it is affirmed. -/
theorem costs_run_one_way (sought incurred : Cents) (s : Bool) :
    s214_0012_g_costsAgainstCity sought = 0 ∧ s214_0012_h_award .affirmed s incurred = incurred :=
  ⟨rfl, rfl⟩

/-- A person to whom no copy went in any of the three ways is never out of time,
and the decision does not become final as to him. -/
theorem no_copy_no_deadline (holiday : Holidays) (copies : List Copy) (h : startDay copies = none)
    (filed today : Day) (pet : Option Petition) :
    timely holiday copies filed = true ∧ finalAsTo holiday copies pet today = false := by
  simp [timely, finalAsTo, lastDay, h]

/-- A proper petition is either in time or the decision, once the period has
expired, is final: filing on time keeps it from becoming final. -/
theorem timely_petition_prevents_finality (holiday : Holidays) (copies : List Copy) (pet : Petition)
    (today : Day) (hp : pet.proper = true) (ht : timely holiday copies pet.filed = true) :
    finalAsTo holiday copies (some pet) today = false := by
  unfold finalAsTo timely at *
  cases h : lastDay holiday copies with
  | none => rfl
  | some l =>
    rw [h] at ht
    have : pet.filed ≤ l := by simpa using ht
    simp [hp, this]

end DangerousStructure

namespace Uniformity

/-! ## 3. §§ 245.002–245.004: the rules in effect when the project was filed -/

/-- The day S.B. 848 (2005) took effect, the line § 245.002(g) draws. -/
def sb848 : Day := date 2005 4 27

/-- How an application or plan reached the agency. § 245.002(a-1) -/
inductive Transmission where
  /-- "the applicant delivers the application or plan to the regulatory agency" -/
  | delivered (day : Day)
  /-- "deposits the application or plan with the United States Postal Service by
  certified mail addressed to the regulatory agency". `arrived`: when it got there. -/
  | certifiedMail (deposited : Day) (addressedToAgency : Bool) (arrived : Option Day)
  /-- Mailed any other way, and the day it arrived. -/
  | otherMail (arrived : Day)
  deriving DecidableEq, Repr

/-- (a-1): the day it "is considered filed". Before S.B. 848 the text defined no
filing date (**a choice:** arrival; `CaseLaw.oldFilingDate`). -/
def s245_002_a1_filedOn (newText : Bool) : Transmission → Option Day
  | .delivered d => some d
  | .certifiedMail dep addressed arrived => if newText && addressed then some dep else arrived
  | .otherMail d => some d

/-- (a-1): "A certified mail receipt obtained by the applicant at the time of
deposit is prima facie evidence of the date" of deposit: it stands unless other
evidence shows another day. -/
def s245_002_a1_depositDay (receiptDay shownOtherwise : Option Day) : Option Day :=
  shownOtherwise <|> receiptDay

#guard s245_002_a1_filedOn true (.certifiedMail (date 2026 3 2) true (some (date 2026 3 5))) == some (date 2026 3 2)
#guard s245_002_a1_filedOn true (.certifiedMail (date 2026 3 2) false (some (date 2026 3 5))) == some (date 2026 3 5)
#guard s245_002_a1_filedOn true (.otherMail (date 2026 3 5)) == some (date 2026 3 5)
#guard s245_002_a1_depositDay (some (date 2026 3 2)) none == some (date 2026 3 2)
#guard s245_002_a1_depositDay (some (date 2026 3 2)) (some (date 2026 3 4)) == some (date 2026 3 4)

inductive FilingKind where
  /-- (a)(1): "the original application for the permit ... filed for review for
  any purpose, including review for administrative completeness". -/
  | permitApplication
  /-- (a)(2): "a plan for development of real property". `seeksApproval`: it is
  a preliminary plan, site plan or other plan filed for the agency's approval,
  one of the "development permits" (b) counts in the series. -/
  | developmentPlan (seeksApproval : Bool)
  /-- (a)(2): "or plat application". -/
  | platApplication
  deriving DecidableEq, Repr

/-- Is this an application for one of the permits of the series? (b):
"Preliminary plans and related subdivision plats, site plans, and all other
development permits". -/
def FilingKind.appliesForPermit : FilingKind → Bool
  | .permitApplication | .platApplication => true
  | .developmentPlan seeksApproval => seeksApproval

/-- The agency a filing went to, as against the one now considering the permit. -/
inductive Recipient where
  | thisAgency
  /-- Another "bureau, department, division, board, commission, or other agency"
  of the same political subdivision (§ 245.001). -/
  | otherAgencySameSubdivision
  /-- An agency of another political subdivision, such as the county when a city
  considers the permit. -/
  | otherSubdivision
  deriving DecidableEq, Repr

structure Filing where
  kind : FilingKind
  sent : Transmission
  /-- (a-1): "gives the regulatory agency fair notice of the project and the
  nature of the permit sought". -/
  fairNotice : Bool := true
  /-- With whom (`CaseLaw.otherAgencyFiling_ruling`,
  `CaseLaw.sameSubdivisionAgency`). -/
  filedWith : Recipient := .thisAgency
  /-- The application expired under (e) (`CaseLaw.expiredApplication`). -/
  expired : Bool := false
  deriving DecidableEq, Repr

/-- § 245.003(1) and (2), a project "in progress on September 1, 1997". -/
structure Progress1997 where
  /-- (1)(A): a day an agency "approved or issued one or more permits". -/
  permitIssued : Option Day := none
  /-- (1)(B): a day an application for a permit "was filed". -/
  applicationFiled : Option Day := none
  /-- (2): a day the agency "enacts, enforces, or otherwise imposes" a (A)
  retroactive change of duration, (B) new deadline, or (C) new requirement. -/
  newImposition : Option Day := none
  deriving DecidableEq, Repr

structure Project where
  commenced : Day
  /-- The permit applications and plans for the project. All permits for a
  project are one series (b). -/
  filings : List Filing
  progress : Progress1997 := {}
  deriving DecidableEq, Repr

/-- § 245.003's definition: (1) before September 1, 1997, a permit or an
application, "and" (2) on or after that day, a new imposition. -/
def s245_003_inProgress (p : Progress1997) : Bool :=
  (p.permitIssued.any (· < date 1997 9 1) || p.applicationFiled.any (· < date 1997 9 1)) &&
    p.newImposition.any (date 1997 9 1 ≤ ·)

/-- § 245.003: "only to a project in progress on or commenced after September 1,
1997". -/
def s245_003 (p : Project) : Bool := date 1997 9 1 < p.commenced || s245_003_inProgress p.progress

/-- § 245.002(g): the 2005 text of (a), (a-1), (e) and (f) applies "only to a
project commenced on or after the effective date of that Act". -/
def s245_002_g (p : Project) : Bool := sb848 ≤ p.commenced

/-- The day a filing fixes the rules, if it does. Under the 2005 text: any of the
three kinds, giving fair notice, considered filed as (a-1) says. Before it, (a)
read "in effect at the time the original application for the permit is filed"
(the 1999 text, not in today's code; quoted in *Harper Park Two v. City of
Austin*, Tex. App.—Austin 2011), and (b) counted preliminary plans among the
permits of the series as it does now. **A choice:** under that text a filing
fixes the rules when it applies for a permit of the series, a preliminary plan
filed for approval included (*Harper Park Two* applied (b) from such a filing,
the parties not disputing it; `CaseLaw.oldTextPlans`), and no fair notice is
asked.

A filing with another political subdivision's agency fixes nothing here
(`CaseLaw.otherAgencyFiling_ruling`). Not modelled: a plat or related-permit
filing with the county that § 242.001(c) or § 242.003(c) keeps effective after
the city's extraterritorial jurisdiction changes; *Shumaker* concerned a mining
permit and did not decide it. **A choice:** one with another agency of
the same subdivision counts (`CaseLaw.sameSubdivisionAgency`). -/
def fixingDay (newText : Bool) (f : Filing) : Option Day :=
  if f.filedWith != .otherSubdivision && !f.expired &&
      (if newText then f.fairNotice else f.kind.appliesForPermit) then
    s245_002_a1_filedOn newText f.sent
  else none

/-- (a), (a-1) and (b): the day whose requirements govern every permit of the
project. **A choice:** (a) names (1) "or" (2), and the first of the filings
controls, as (b) says for "the first permit in that series"
(`CaseLaw.firstOfTwoEvents`). -/
def vestingDay (p : Project) : Option Day :=
  (p.filings.filterMap (fixingDay (s245_002_g p))).foldl
    (fun a d => some (a.elim d (·.earlier d))) none

/-- The subjects the exemptions of § 245.004 name. -/
inductive Aspect where
  | landscaping | treePreservation | openSpaceDedication | parkDedication
  | propertyClassification | lotSize | lotDimensions | lotCoverage | buildingSize
  | residentialDensity | commercialDensity | projectTiming
  deriving DecidableEq, Repr

/-- The kind of requirement, as § 245.004(2)–(11) sorts them. -/
inductive RegKind where
  /-- (2): "municipal zoning regulations". -/
  | municipalZoning (affects : List Aspect) (changesCovenantDevelopment : Bool)
  /-- (3): "regulations that specifically control only the use of land in a
  municipality that does not have zoning". -/
  | landUseNoZoning (affects : List Aspect)
  /-- (4) -/
  | sexuallyOrientedBusiness
  /-- (5): "municipal or county ordinances ... affecting colonias". -/
  | colonias
  /-- (6): "fees imposed in conjunction with development permits". -/
  | developmentPermitFee
  /-- (7): "regulations for annexation". -/
  | annexation (affects : List Aspect)
  /-- (8): "regulations for utility connections". -/
  | utilityConnection
  /-- (9): to prevent imminent destruction or injury "from flooding". -/
  | flood (imminent onlyInFederalFloodPlain protectsPublicOccupancyBuildings : Bool)
  /-- (10): "construction standards for public works located on public lands or
  easements". -/
  | publicWorksStandard
  /-- (11): "regulations to prevent the imminent destruction of property or
  injury to persons". -/
  | imminentHazard (affects : List Aspect) (changesCovenantDevelopment : Bool)
  | other
  deriving DecidableEq, Repr

/-- The subjects of (2). -/
def aspects2 : List Aspect :=
  [.landscaping, .treePreservation, .openSpaceDedication, .parkDedication,
   .propertyClassification, .lotSize, .lotDimensions, .lotCoverage, .buildingSize]

/-- The subjects of (3): (2)'s without "property classification". -/
def aspects3 : List Aspect :=
  [.landscaping, .treePreservation, .openSpaceDedication, .parkDedication,
   .lotSize, .lotDimensions, .lotCoverage, .buildingSize]

/-- The subjects of (7). -/
def aspects7 : List Aspect :=
  [.landscaping, .treePreservation, .openSpaceDedication, .parkDedication]

/-- The subjects of (11)(A). -/
def aspects11 : List Aspect :=
  [.landscaping, .treePreservation, .openSpaceDedication, .parkDedication, .lotSize,
   .lotDimensions, .lotCoverage, .buildingSize, .residentialDensity, .commercialDensity,
   .projectTiming]

def touches (affects listed : List Aspect) : Bool := affects.any fun a => listed.contains a

/-- § 245.004(2)–(11): "This chapter does not apply to" these. `true` = exempt.

(2) exempts zoning regulations "that do not affect" the listed subjects "or that
do not change development permitted by a restrictive covenant". The Fort Worth
Court of Appeals asks whether the rule affects a subject or changes that
development, and either keeps it within the chapter: exempt only if it does
neither (`CaseLaw.zoningExemptionOr_ruling`). -/
def s245_004 : RegKind → Bool
  | .municipalZoning affects changes => !touches affects aspects2 && !changes
  | .landUseNoZoning affects => !touches affects aspects3
  | .sexuallyOrientedBusiness | .colonias | .developmentPermitFee | .utilityConnection
  | .publicWorksStandard => true
  | .annexation affects => !touches affects aspects7
  | .flood imminent plain publicBuildings => imminent && plain && publicBuildings
  | .imminentHazard affects changes => !touches affects aspects11 && !changes
  | .other => false

/-- The reading of (2) the court did not take: either "do not" is enough. -/
def s245_004_2_either (affects : List Aspect) (changes : Bool) : Bool :=
  !touches affects aspects2 || !changes

/-- What the laws a building permit was issued under adopt. § 245.004(1) -/
inductive Adopted where
  /-- (A): "uniform building, fire, electrical, plumbing, or mechanical codes
  adopted by a recognized national code organization". -/
  | uniformCode
  /-- (B): "local amendments to those codes enacted solely to address imminent
  threats of destruction of property or injury to persons". -/
  | imminentThreatAmendment
  | anythingElse
  deriving DecidableEq, Repr

structure BuildingPermit where
  issued : Day
  /-- "for the construction of a building or structure intended for human
  occupancy or habitation" -/
  humanOccupancy : Bool
  issuedUnder : List Adopted
  deriving DecidableEq, Repr

/-- § 245.004(1): a permit "at least two years old", for human occupancy, issued
under laws "adopting only" (A) or (B). -/
def s245_004_1 (b : BuildingPermit) (today : Day) : Bool :=
  plusYears b.issued 2 ≤ today && b.humanOccupancy && !b.issuedUnder.isEmpty &&
    b.issuedUnder.all (· != .anythingElse)

#guard s245_004 (.municipalZoning [] false) && !s245_004 (.municipalZoning [.lotSize] false)
#guard !s245_004 (.municipalZoning [.propertyClassification] false)
#guard !s245_004 (.municipalZoning [] true) && !s245_004 (.municipalZoning [.lotSize] true)
#guard s245_004 (.landUseNoZoning [.propertyClassification]) && !s245_004 (.landUseNoZoning [.lotSize])
#guard !s245_004 (.imminentHazard [.projectTiming] false) && !s245_004 (.imminentHazard [] true)
#guard s245_004 (.flood true true true) && !s245_004 (.flood true false true) && !s245_004 .other
#guard s245_004_1 ⟨date 2020 5 1, true, [.uniformCode]⟩ (date 2022 5 1)
#guard !s245_004_1 ⟨date 2020 5 1, true, [.uniformCode]⟩ (date 2022 4 30)
#guard !s245_004_1 ⟨date 2020 5 1, true, [.uniformCode, .anythingElse]⟩ (date 2025 1 1)

/-- One of the agency's "orders, regulations, ordinances, rules, expiration
dates, or other properly adopted requirements". -/
structure Requirement where
  kind : RegKind
  /-- The day it took effect. -/
  effective : Day
  /-- The first day it was no longer in effect. -/
  repealed : Option Day := none
  /-- (f): a technical requirement "relating to the form and content of an
  application". -/
  formAndContent : Bool := false
  /-- (d): a change that would "enhance or protect the project". -/
  enhancesOrProtects : Bool := false
  /-- An expiration date § 245.005 authorizes for a project without progress (its
  conditions are not modelled). -/
  dormancyExpiration : Bool := false
  deriving DecidableEq, Repr

def Requirement.inEffect (r : Requirement) (d : Day) : Bool :=
  r.effective ≤ d && r.repealed.all (d < ·)

/-- Chapter 245 reaches this requirement for this project (§§ 245.003, 245.004). -/
def covered (p : Project) (r : Requirement) : Bool := s245_003 p && !s245_004 r.kind

/-- (f): a technical form-and-content requirement "in effect at the time the
application was filed", for the application now before the agency. -/
def s245_002_f (p : Project) (applicationFiled : Day) (r : Requirement) : Bool :=
  s245_002_g p && r.formAndContent && r.inEffect applicationFiled

/-- What (d) lets a permit holder take advantage of. -/
inductive Advantage where
  /-- "recorded subdivision plat notes" -/
  | platNote (recorded : Bool)
  /-- "recorded restrictive covenants required by a regulatory agency" -/
  | covenant (recorded requiredByAgency : Bool)
  /-- "a change to the laws, rules, regulations, or ordinances of a regulatory
  agency that enhance or protect the project, including changes that lengthen the
  effective life of the permit after the date the application for the permit was
  made". -/
  | laterChange (enhancesOrProtects : Bool)
  deriving DecidableEq, Repr

/-- (d): "a permit holder may take advantage of" these "without forfeiting any
rights under this chapter". **A choice:** "that enhance or protect the project"
limits the change in law only (`CaseLaw.enhanceScope`). -/
def s245_002_d (permitHolder : Bool) : Advantage → Bool
  | .platNote recorded => permitHolder && recorded
  | .covenant recorded required => permitHolder && recorded && required
  | .laterChange enhances => permitHolder && enhances

#guard s245_002_d true (.laterChange true) && !s245_002_d true (.laterChange false)
#guard !s245_002_d false (.laterChange true) && !s245_002_d true (.covenant true false)

/-- (a) and (b): may the agency make `r` a basis for deciding an application of
this project filed on `applicationFiled`? The chapter does not bar it if it does
not reach `r`, or if no filing has fixed any rights. Otherwise `r` must have been
in effect on the vesting day, or come within (f); or be a change that enhances or
protects the project and that the permit holder elects to take advantage of
(d, "Notwithstanding any provision of this chapter to the contrary"); or be a
dormant project's expiration date (§ 245.005, "Notwithstanding any other
provision of this chapter"). -/
def mayBeBasis (p : Project) (applicationFiled : Day) (r : Requirement)
    (holderElects : Bool := false) : Bool :=
  !covered p r || (vestingDay p).all (r.inEffect ·) || s245_002_f p applicationFiled r ||
    s245_002_d holderElects (.laterChange r.enhancesOrProtects) || r.dormancyExpiration

/-- A change to how long a permit lasts. Durations are in days; `none` is no
expiration. -/
structure DurationChange where
  day : Day
  old : Option Nat
  new : Option Nat
  deriving DecidableEq, Repr

def DurationChange.shortens (c : DurationChange) : Bool := c.new.any fun n => c.old.all (n < ·)

/-- (c): "After an application for a project is filed, a regulatory agency may
not shorten the duration of any permit required for the project."
`chapterReaches`: §§ 245.003 and 245.004(1) leave the permit within the chapter.
`dormancyRule`: an expiration date § 245.005 authorizes for a project without
progress ("Notwithstanding any other provision of this chapter"; its conditions
are not modelled). -/
def s245_002_c (filed : Option Day) (c : DurationChange) (chapterReaches : Bool := true)
    (dormancyRule : Bool := false) : Bool :=
  !(chapterReaches && filed.any (· < c.day) && c.shortens) || dormancyRule

#guard !s245_002_c (some (date 2026 3 2)) ⟨date 2026 6 1, some 730, some 365⟩
#guard !s245_002_c (some (date 2026 3 2)) ⟨date 2026 6 1, none, some 730⟩
#guard s245_002_c (some (date 2026 3 2)) ⟨date 2026 6 1, some 365, some 730⟩
#guard s245_002_c none ⟨date 2026 6 1, some 730, some 365⟩
-- A permit § 245.004(1) takes out of the chapter may be shortened.
#guard s245_002_c (some (date 2026 3 2)) ⟨date 2026 6 1, some 730, some 365⟩
  (!s245_004_1 ⟨date 2020 5 1, true, [.uniformCode]⟩ (date 2026 6 1))

/-- (e)(2): the agency's notice of what is missing. -/
structure Deficiency where
  sent : Day
  written : Bool := true
  /-- "specifies the necessary documents or other information" -/
  specifiesWhat : Bool := true
  /-- "and the date the application will expire" -/
  statesExpiry : Bool := true
  /-- The last day of "the time provided in the notice" to supply them. -/
  provideBy : Day
  expiresOn : Day
  deriving DecidableEq, Repr

structure Incomplete where
  filed : Day
  /-- The agency has provided that applications expire. -/
  agencyProvides : Bool := true
  /-- (1): the applicant failed to provide what is "necessary to comply with the
  agency's technical requirements relating to the form and content". -/
  missing : Bool := true
  notice : Option Deficiency
  /-- The day the missing items were supplied. -/
  supplied : Option Day := none
  deriving DecidableEq, Repr

/-- (e)(2) and the floor of the lead-in: notice "not later than the 10th business
day after the date the application is filed", and an expiration "on or after the
45th day after" that date. -/
def s245_002_e2 (holiday : Holidays) (filed : Day) (n : Deficiency) : Bool :=
  n.written && n.specifiesWhat && n.statesExpiry &&
    n.sent ≤ plusBusinessDays holiday filed 10 && filed.plus 45 ≤ n.expiresOn

/-- (e)(3): "fails to provide ... within the time provided in the notice": that
time has run by `today` (its last day, `provideBy`, is still within it), and
nothing was supplied in it. -/
def s245_002_e3 (n : Deficiency) (supplied : Option Day) (today : Day) : Bool :=
  n.provideBy < today && supplied.all (n.provideBy < ·)

/-- (e): has the application expired by `today`? Only for a project the 2005
text reaches (g). -/
def s245_002_e (holiday : Holidays) (newText : Bool) (a : Incomplete) (today : Day) : Bool :=
  newText && a.agencyProvides && a.missing && a.notice.any fun n =>
    s245_002_e2 holiday a.filed n && s245_002_e3 n a.supplied today && n.expiresOn ≤ today

/-- Filed Monday 2 March 2026: the 10th business day is 16 March, the 45th day 16 April. -/
def sampleNotice (sent expiresOn : Day) : Deficiency :=
  { sent := sent, provideBy := date 2026 4 15, expiresOn := expiresOn }

#guard s245_002_e2 noHolidays (date 2026 3 2) (sampleNotice (date 2026 3 16) (date 2026 4 16))
#guard !s245_002_e2 noHolidays (date 2026 3 2) (sampleNotice (date 2026 3 17) (date 2026 4 16))
#guard !s245_002_e2 noHolidays (date 2026 3 2) (sampleNotice (date 2026 3 16) (date 2026 4 15))
#guard s245_002_e noHolidays true
  { filed := date 2026 3 2, notice := some (sampleNotice (date 2026 3 9) (date 2026 4 16)) } (date 2026 4 16)
#guard !s245_002_e noHolidays true
  { filed := date 2026 3 2, notice := some (sampleNotice (date 2026 3 9) (date 2026 4 16)),
    supplied := some (date 2026 4 15) } (date 2026 5 1)
#guard !s245_002_e noHolidays false
  { filed := date 2026 3 2, notice := some (sampleNotice (date 2026 3 9) (date 2026 4 16)) } (date 2026 5 1)
/-- A notice giving until `provideBy`, stating that the application expires 16 April. -/
def noticeUntil (provideBy : Day) : Incomplete :=
  { filed := date 2026 3 2,
    notice := some { sent := date 2026 3 9, provideBy := provideBy, expiresOn := date 2026 4 16 } }

-- The time in the notice is still running, though the stated expiry date has come.
#guard !s245_002_e noHolidays true (noticeUntil (date 2026 5 30)) (date 2026 4 20)
-- On the last day to supply, not yet; the next day, expired.
#guard !s245_002_e noHolidays true (noticeUntil (date 2026 4 16)) (date 2026 4 16)
#guard s245_002_e noHolidays true (noticeUntil (date 2026 4 16)) (date 2026 4 17)

/-- A 2020 project: a plat application in March 2020, a building permit later. -/
def sampleProject : Project :=
  { commenced := date 2020 1 6,
    filings := [{ kind := .permitApplication, sent := .delivered (date 2021 8 2) },
                { kind := .platApplication, sent := .delivered (date 2020 3 2) }] }

#guard vestingDay sampleProject == some (date 2020 3 2)
-- Adopted before the plat application: applies, even if repealed since.
#guard mayBeBasis sampleProject (date 2021 8 2)
  { kind := .other, effective := date 2019 1 1, repealed := some (date 2021 1 1) }
-- Adopted after it: does not, unless the chapter does not reach it or (f) does.
#guard !mayBeBasis sampleProject (date 2021 8 2) { kind := .other, effective := date 2021 1 1 }
#guard mayBeBasis sampleProject (date 2021 8 2) { kind := .developmentPermitFee, effective := date 2021 1 1 }
#guard mayBeBasis sampleProject (date 2021 8 2)
  { kind := .other, effective := date 2021 1 1, formAndContent := true }
-- A later change that helps the project, if the holder elects it (d).
#guard mayBeBasis sampleProject (date 2021 8 2)
  { kind := .other, effective := date 2021 1 1, enhancesOrProtects := true } true
#guard !mayBeBasis sampleProject (date 2021 8 2)
  { kind := .other, effective := date 2021 1 1, enhancesOrProtects := true }
#guard !mayBeBasis sampleProject (date 2021 8 2) { kind := .other, effective := date 2021 1 1 } true
-- A dormant project's expiration date (§ 245.005).
#guard mayBeBasis sampleProject (date 2026 8 2)
  { kind := .other, effective := date 2026 1 1, dormancyExpiration := true }

/-- A project commenced in 2004 keeps the old (a): a plan filed for no approval
does not fix the rules, and neither fair notice nor the certified-mail rule of
(a-1) applies. -/
def oldProject : Project :=
  { commenced := date 2004 2 2,
    filings := [{ kind := .developmentPlan false, sent := .delivered (date 2004 3 1) },
                { kind := .permitApplication,
                  sent := .certifiedMail (date 2004 6 1) true (some (date 2004 6 4)),
                  fairNotice := false }] }

#guard vestingDay oldProject == some (date 2004 6 4)
#guard vestingDay { oldProject with commenced := date 2005 4 27 } == some (date 2004 3 1)
#guard !s245_002_g oldProject && s245_003 oldProject
-- A preliminary plan filed for approval is in the series under the old text too.
#guard vestingDay { oldProject with filings :=
  { kind := .developmentPlan true, sent := .delivered (date 2004 3 1) } :: oldProject.filings }
  == some (date 2004 3 1)
-- A county filing fixes nothing for the city; another city department's does.
#guard vestingDay { sampleProject with filings :=
  [{ kind := .permitApplication, sent := .delivered (date 2020 3 2),
     filedWith := .otherSubdivision }] } == none
#guard vestingDay { sampleProject with filings :=
  [{ kind := .permitApplication, sent := .delivered (date 2020 3 2),
     filedWith := .otherAgencySameSubdivision }] } == some (date 2020 3 2)

-- In progress on 1 September 1997: an earlier application and a later new requirement.
#guard s245_003 { commenced := date 1996 5 1, filings := [],
                  progress := { applicationFiled := some (date 1997 8 31),
                                newImposition := some (date 1997 9 1) } }
#guard !s245_003 { commenced := date 1996 5 1, filings := [],
                   progress := { applicationFiled := some (date 1997 8 31) } }

/-- (b): a requirement adopted after the vesting day is no basis for any later
permit of the project, whenever that permit is applied for, unless the chapter
does not reach it, it is a (f) requirement, the permit holder elects it as a
change that enhances or protects the project (d), or it is a § 245.005
expiration date. -/
theorem later_rules_frozen_out (p : Project) (v : Day) (hv : vestingDay p = some v)
    (r : Requirement) (hc : covered p r = true) (hlate : v < r.effective)
    (hf : r.formAndContent = false) (hd : r.dormancyExpiration = false)
    (applied : Day) (elects : Bool) (he : (elects && r.enhancesOrProtects) = false) :
    mayBeBasis p applied r elects = false := by
  have hnot : r.inEffect v = false := by
    have : ¬ r.effective ≤ v := Nat.not_le.mpr hlate
    simp [Requirement.inEffect, this]
  simp [mayBeBasis, s245_002_f, s245_002_d, hc, hv, hnot, hf, hd, he]

/-- The two readings of § 245.004(2) part on a zoning change that shrinks
building size and touches no covenant. -/
theorem zoning_exemption_two_readings :
    s245_004 (.municipalZoning [.buildingSize] false) = false ∧
    s245_004_2_either [.buildingSize] false = true := by decide

/-- § 245.003 leaves out a project commenced on September 1, 1997 itself: it is
not "commenced after", and nothing filed before that day puts it "in progress". -/
theorem commenced_on_the_day_not_covered (fs : List Filing) :
    s245_003 { commenced := date 1997 9 1, filings := fs } = false := by rfl

end Uniformity

namespace LandSale

/-! ## 4. § 272.001: selling a political subdivision's land -/

inductive Act where
  | sale
  | exchangeForLand
  | donation
  | lease
  deriving DecidableEq, Repr

/-- Why land "cannot be used independently". § 272.001(b)(1) -/
inductive Unusable where
  | shape | lackOfRoadAccess | smallArea
  deriving DecidableEq, Repr

/-- The types of land and interests of § 272.001(b)(1)–(7). -/
inductive BLand where
  /-- (1): "narrow strips of land" (`narrowStrip`), "or land that because of its
  shape, lack of access to public roads, or small area cannot be used
  independently under its current zoning or under applicable subdivision or other
  development control ordinances". -/
  | stripOrUnusable (narrowStrip : Bool) (unusable : Option Unusable)
  /-- (2): "streets or alleys, owned in fee or used by easement". -/
  | streetOrAlley
  /-- (3): "originally acquired for streets, rights-of-way, or easements" that the
  subdivision "chooses to exchange for other land to be used for streets,
  rights-of-way, easements, or other public purposes". -/
  | rowExchange (acquiredForRow otherLandForPublicUse : Bool)
  /-- (4): "land that the political subdivision wants to have developed by
  contract with an independent foundation". -/
  | foundationDevelopment
  /-- (5): "a real property interest conveyed to a governmental entity that has
  the power of eminent domain". -/
  | toCondemnor
  /-- (6): "a municipality's land" in a designated reinvestment zone that it
  "desires to have developed under a project plan adopted ... for the zone". -/
  | reinvestmentZone (municipalLand inDesignatedZone wantsPlanDevelopment : Bool)
  /-- (7): a property interest owned by a Chapter 378 defense base development
  authority. -/
  | defenseBaseAuthority
  deriving DecidableEq, Repr

/-- Is the transaction of this type, on these facts? (3) is an exchange. -/
def BLand.covers (act : Act) : BLand → Bool
  | .stripOrUnusable strip unusable => strip || unusable.isSome
  | .streetOrAlley | .foundationDevelopment | .toCondemnor | .defenseBaseAuthority => true
  | .rowExchange acquired publicUse => acquired && publicUse && act == .exchangeForLand
  | .reinvestmentZone municipal zone wants => municipal && zone && wants

#guard BLand.covers .sale (.stripOrUnusable false (some .smallArea))
#guard !BLand.covers .sale (.stripOrUnusable false none)
#guard BLand.covers .exchangeForLand (.rowExchange true true) && !BLand.covers .sale (.rowExchange true true)
#guard !BLand.covers .sale (.reinvestmentZone false true true)

/-- (g): land for low-income or moderate-income housing. -/
structure Housing where
  /-- "may acquire or assemble ... except by condemnation" -/
  acquiredByCondemnation : Bool := false
  /-- To "an individual, corporation, partnership, or other legal entity" for the
  development of such housing. -/
  toEntityForSuchHousing : Bool := true
  /-- Terms set "so as to effectuate and maintain the public purpose". -/
  termsMaintainPurpose : Bool := true
  /-- "If conveyance of land under this subsection serves a public purpose" -/
  servesPublicPurpose : Bool := true
  deriving DecidableEq, Repr

def s272_001_g (h : Housing) : Bool :=
  !h.acquiredByCondemnation && h.toEntityForSuchHousing && h.termsMaintainPurpose

#guard s272_001_g {} && !s272_001_g { acquiredByCondemnation := true }

/-- (h): municipal land near a lake. -/
structure LakeLand where
  municipalityPopulation : Nat
  /-- The population of the county the city "is located primarily in". -/
  primaryCountyPopulation : Nat
  /-- Feet from "where the shoreline of a lake would be if the lake were filled
  to its storage capacity". -/
  feetFromShoreline : Nat
  /-- Storage capacity in acre-feet. -/
  capacityAcreFeet : Nat
  /-- "an inland body of standing water" -/
  inlandStandingWater : Bool := true
  /-- "an impoundment of salt water or brackish water" -/
  saltOrBrackishImpoundment : Bool := false
  underLease : Bool
  /-- The buyer is "the person leasing the land". -/
  buyerIsLessee : Bool
  /-- The value "as determined by a certified appraiser". -/
  certifiedAppraisal : Option Cents
  /-- The conveyance states that the Water Code § 11.142(a) exemption does not apply. -/
  instrumentStatesNoExemption : Bool := true
  deriving DecidableEq, Repr

/-- (h): the land it describes. The city excluded is one "with a population of
more than one million that is located primarily in a county with a population of
2.5 million or more". -/
def s272_001_h_land (l : LakeLand) : Bool :=
  !(1_000_000 < l.municipalityPopulation && 2_500_000 ≤ l.primaryCountyPopulation) &&
    l.feetFromShoreline ≤ 5_000 && l.inlandStandingWater && !l.saltOrBrackishImpoundment &&
    10_000 < l.capacityAcreFeet

/-- (h): "may, without notice or the solicitation of bids, sell the land to the
person leasing the land for the fair market value". **A choice:** the price is
that value, neither less nor more (`CaseLaw.lakePrice`). **A choice:** the
provision the instrument "must include" is a condition of the excuse, since it is
required of property sold "under this subsection"
(`CaseLaw.lakeInstrument`). -/
def s272_001_h_sale (l : LakeLand) (price : Cents) : Bool :=
  s272_001_h_land l && l.buyerIsLessee && l.certifiedAppraisal == some price &&
    l.instrumentStatesNoExemption

/-- (h): "While land described by this subsection is under lease, the
municipality owning the land may not sell the land to any person other than the
person leasing the land." `true` = barred. -/
def s272_001_h_bar (l : LakeLand) : Bool := s272_001_h_land l && l.underLease && !l.buyerIsLessee

def sampleLake : LakeLand :=
  { municipalityPopulation := 100_000, primaryCountyPopulation := 300_000, feetFromShoreline := 5_000,
    capacityAcreFeet := 10_001, underLease := true, buyerIsLessee := true,
    certifiedAppraisal := some 90_000_00 }

#guard s272_001_h_sale sampleLake 90_000_00 && !s272_001_h_sale sampleLake 89_999_99
#guard !s272_001_h_land { sampleLake with capacityAcreFeet := 10_000 }
#guard !s272_001_h_land { sampleLake with feetFromShoreline := 5_001 }
#guard s272_001_h_land { sampleLake with municipalityPopulation := 2_000_000 }
#guard !s272_001_h_land { sampleLake with municipalityPopulation := 2_000_000, primaryCountyPopulation := 2_500_000 }
#guard s272_001_h_bar { sampleLake with buyerIsLessee := false }

/-- (i): land bought with community development block grant economic development funds. -/
structure Cdbg where
  /-- Acquired "with funds received for economic development purposes from the
  community development block grant nonentitlement program". -/
  boughtWithThoseFunds : Bool := true
  /-- The recipient is a for-profit or nonprofit entity "that is a party to a
  contract with the political subdivision". -/
  contractingEntity : Bool := true
  /-- The land "will be used ... in carrying out the purpose of the entity's grant
  or contract". -/
  usedForGrantPurpose : Bool := true
  /-- A resolution "stating the conditions and circumstances ... and the public
  purpose". -/
  resolutionAdopted : Bool := true
  deriving DecidableEq, Repr

/-- (i): "may lease or convey the land or interest, without the solicitation of bids". -/
def s272_001_i (c : Cdbg) : Bool :=
  c.boughtWithThoseFunds && c.contractingEntity && c.usedForGrantPurpose && c.resolutionAdopted

#guard s272_001_i {} && !s272_001_i { resolutionAdopted := false }

/-- (j): to an institution of higher education. -/
structure HigherEd where
  /-- "as that term is defined by Section 61.003, Education Code" -/
  institution : Bool := true
  promotesHigherEducationPurpose : Bool := true
  termsMaintainPurpose : Bool := true
  deriving DecidableEq, Repr

def s272_001_j (h : HigherEd) : Bool :=
  h.institution && h.promotesHigherEducationPurpose && h.termsMaintainPurpose

#guard s272_001_j {} && !s272_001_j { institution := false }

/-- (k): land of a municipally owned electric or gas utility (a river authority
in the electric business included). -/
structure Utility where
  /-- The municipality operates "a municipally owned electric or gas utility". -/
  cityOperatesUtility : Bool := true
  /-- Held or managed by the utility, or by its "unbundled electric or gas
  operations". -/
  heldByUtility : Bool := true
  /-- "a resolution stating the conditions and circumstances ... and the public
  purpose". -/
  resolutionAdopted : Bool := true
  deriving DecidableEq, Repr

/-- (k): "This section does not apply to sales or exchanges" of such land. -/
def s272_001_k (u : Utility) (act : Act) : Bool :=
  (act == .sale || act == .exchangeForLand) && u.cityOperatesUtility && u.heldByUtility &&
    u.resolutionAdopted

#guard s272_001_k {} .sale && !s272_001_k {} .donation && !s272_001_k { resolutionAdopted := false } .sale

/-- (l): to another political subdivision. -/
structure Sister where
  /-- (1): used "in carrying out a purpose that benefits the public interest of
  the donating or selling political subdivision". -/
  benefitsGrantor : Bool := true
  /-- (2): "under terms that effect and maintain the public purpose". -/
  termsMaintainPurpose : Bool := true
  /-- (3): title and possession "revert ... if the acquiring political
  subdivision ceases to use the land or interest in carrying out the public
  purpose". -/
  revertsOnCessation : Bool := true
  /-- The price is "less than fair market value": a finding, read only when no
  appraisal or auction price fixes that value ((l) asks for neither). -/
  forLessThanValue : Bool := true
  deriving DecidableEq, Repr

/-- (l): "may donate or sell for less than fair market value ... if" (1), (2) and
(3). A sale at full value is not "made under this subsection"
(`CaseLaw.sisterAtFullValue`). -/
def s272_001_l (s : Sister) (act : Act) (belowMarket : Bool) : Bool :=
  (act == .donation || (act == .sale && belowMarket)) && s.benefitsGrantor &&
    s.termsMaintainPurpose && s.revertsOnCessation

#guard s272_001_l {} .donation false && s272_001_l {} .sale true && !s272_001_l {} .sale false
#guard !s272_001_l { revertsOnCessation := false } .donation true

inductive Holder where
  | grantor | acquirer
  deriving DecidableEq, Repr

/-- (l)(3): who holds title once the acquiring subdivision has or has not ceased
the public use. -/
def s272_001_l3_title (ceasedUse : Bool) : Holder := if ceasedUse then .grantor else .acquirer

#guard s272_001_l3_title true == .grantor && s272_001_l3_title false == .acquirer

/-- A newspaper of general circulation a notice appeared in. -/
inductive Paper where
  | countyOfLand
  | adjoiningCounty
  | elsewhere
  deriving DecidableEq, Repr

structure Publication where
  day : Day
  paper : Paper := .countyOfLand
  deriving DecidableEq, Repr

/-- (a): "in either the county in which the land is located or, if there is no
such newspaper, in an adjoining county". -/
def s272_001_a_paper (countyHasPaper : Bool) : Paper → Bool
  | .countyOfLand => countyHasPaper
  | .adjoiningCounty => !countyHasPaper
  | .elsewhere => false

/-- (a): "published on two separate dates and the sale or exchange may not be
made until after the 14th day after the date of the second publication." Two
publications in proper newspapers on different days, and `made` later than the
14th day after the later one. **A choice:** a waiting period is not extended when
its 14th day falls on a weekend or holiday (`CaseLaw.waitingPeriodWeekend`). -/
def s272_001_a_timing (countyHasPaper : Bool) (pubs : List Publication) (made : Day) : Bool :=
  let good := pubs.filter fun p => s272_001_a_paper countyHasPaper p.paper
  good.any fun p => good.any fun q => p.day < q.day && q.day.plus 14 < made

-- Published 2 and 9 March 2026: the 14th day after is the 23rd, so the 24th at the earliest.
#guard s272_001_a_timing true [⟨date 2026 3 2, .countyOfLand⟩, ⟨date 2026 3 9, .countyOfLand⟩] (date 2026 3 24)
#guard !s272_001_a_timing true [⟨date 2026 3 2, .countyOfLand⟩, ⟨date 2026 3 9, .countyOfLand⟩] (date 2026 3 23)
#guard !s272_001_a_timing true [⟨date 2026 3 2, .countyOfLand⟩, ⟨date 2026 3 2, .countyOfLand⟩] (date 2026 5 1)
#guard !s272_001_a_timing true [⟨date 2026 3 2, .adjoiningCounty⟩, ⟨date 2026 3 9, .adjoiningCounty⟩] (date 2026 5 1)
#guard s272_001_a_timing false [⟨date 2026 3 2, .adjoiningCounty⟩, ⟨date 2026 3 9, .adjoiningCounty⟩] (date 2026 5 1)

/-- The published notice of an offer under (a). -/
structure Notice where
  countyHasPaper : Bool := true
  pubs : List Publication
  /-- "a description of the land, including its location" -/
  describesLandAndLocation : Bool := true
  /-- "the procedure by which sealed bids ... or offers to exchange the land may
  be submitted" -/
  statesBidProcedure : Bool := true
  /-- The land went to a sealed bid or exchange offer so submitted. -/
  onSealedBidOrOffer : Bool := true
  deriving DecidableEq, Repr

/-- (a), what the words require: notice, its contents, bids and the wait. -/
def s272_001_a_text (n : Notice) (made : Day) : Bool :=
  s272_001_a_timing n.countyHasPaper n.pubs made && n.describesLandAndLocation &&
    n.statesBidProcedure && n.onSealedBidOrOffer

/-- (a) as applied. (a) names no appraisal or price, but the courts of appeals
read an appraisal of fair market value into it (*Collins v. County of El Paso*,
954 S.W.2d 137, followed in *Killam Ranch*): one must be obtained and support the
price (`CaseLaw.appraisalUnderA_ruling`). -/
def s272_001_a (n : Notice) (made : Day) (appraisal : Option Cents) (price : Cents) : Bool :=
  s272_001_a_text n made && appraisal.any (· ≤ price)

/-- § 253.008(b): the notice of a municipality's public auction. -/
structure AuctionNotice where
  /-- Publication days in a newspaper of general circulation in the county of the
  municipality. -/
  cityCountyDays : List Day
  /-- The land is in another county. -/
  landElsewhere : Bool := false
  /-- Publication days in the county where the land is. -/
  landCountyDays : List Day := []
  /-- "a description of the real property, including its location" -/
  describesProperty : Bool := true
  /-- "the date, time, and location at which the auction is to be held" -/
  statesDateTimePlace : Bool := true
  deriving DecidableEq, Repr

/-- The Monday-to-Sunday week a day is in. -/
def week (d : Day) : Nat := (d.n + 2) / 7

/-- § 253.008(b): "publish notice of the auction before the 20th day before the
date the auction is held", "once a week for three consecutive weeks before the
date". **A choice:** consecutive calendar weeks, and "before the 20th day" binds
the first of the three (`CaseLaw.auctionTwentiethDay`). -/
def threeWeeks (days : List Day) (auction : Day) : Bool :=
  days.any fun first => first < auction.minus 20 &&
    days.any (fun d => week d == week first + 1 && d < auction) &&
    days.any (fun d => week d == week first + 2 && d < auction)

def s253_008_b (a : AuctionNotice) (auction : Day) : Bool :=
  threeWeeks a.cityCountyDays auction && (!a.landElsewhere || threeWeeks a.landCountyDays auction) &&
    a.describesProperty && a.statesDateTimePlace

-- An auction on Friday 1 May 2026: the 20th day before is 11 April.
#guard s253_008_b ⟨[date 2026 4 6, date 2026 4 13, date 2026 4 20], false, [], true, true⟩ (date 2026 5 1)
#guard !s253_008_b ⟨[date 2026 4 13, date 2026 4 20, date 2026 4 27], false, [], true, true⟩ (date 2026 5 1)
#guard !s253_008_b ⟨[date 2026 3 30, date 2026 4 13, date 2026 4 20], false, [], true, true⟩ (date 2026 5 1)
#guard !s253_008_b ⟨[date 2026 4 6, date 2026 4 13, date 2026 4 20], true, [], true, true⟩ (date 2026 5 1)

/-- (b): the home-rule municipality's public auction that may fix fair market
value, noticed "in the manner described by Subsection (a)". -/
structure ValueAuction where
  countyHasPaper : Bool := true
  pubs : List Publication
  day : Day
  /-- "a description of the land, including its location, the date, time, and
  location of the auction, and the procedures to be followed at the auction". -/
  contentsComplete : Bool := true
  price : Cents
  deriving DecidableEq, Repr

/-- **A choice:** "the manner described by Subsection (a)" includes the two dates
and the 14-day wait before the auction (`CaseLaw.valueAuctionWait`). -/
def ValueAuction.proper (a : ValueAuction) : Bool :=
  s272_001_a_timing a.countyHasPaper a.pubs a.day && a.contentsComplete

/-- A disposition of land and everything § 272.001 asks about it. -/
structure Deal where
  act : Act
  /-- The consideration, or the value of the land received in exchange. -/
  price : Cents
  /-- The day the sale or exchange is made. -/
  made : Day
  /-- (b)(1)–(7): the types claimed for the land. -/
  bTypes : List BLand := []
  /-- The buyer is one of the "abutting property owners who own the underlying
  fee simple". -/
  buyerAbutsAndOwnsFee : Bool := false
  /-- The appraisal the subdivision obtained. -/
  appraisal : Option Cents := none
  homeRuleCity : Bool := false
  valueAuction : Option ValueAuction := none
  /-- (e): permanent school fund land "authorized by legislation to be exchanged
  for other land of at least equal value". -/
  schoolFundExchangeLand : Bool := false
  housing : Option Housing := none
  lake : Option LakeLand := none
  cdbg : Option Cdbg := none
  higherEd : Option HigherEd := none
  utility : Option Utility := none
  sister : Option Sister := none
  /-- § 253.001(g): a park-land sale "made under Subsection (e) or (j)" of § 253.001. -/
  parkSale253001ej : Bool := false
  /-- The offer published under (a). -/
  notice : Option Notice := none
  /-- The seller is a municipality selling at public auction under § 253.008,
  with this notice. -/
  cityAuction : Option AuctionNotice := none
  deriving DecidableEq, Repr

/-- (e) and (k): when the section does not apply at all. -/
def sectionApplies (d : Deal) : Bool :=
  !d.schoolFundExchangeLand && !(d.utility.any fun u => s272_001_k u d.act)

def isBLand (d : Deal) : Bool := d.bTypes.any (BLand.covers d.act)

/-- (b)(3): an exchange of right-of-way land. -/
def isRowExchange (d : Deal) : Bool :=
  d.bTypes.any fun b => match b with
    | .rowExchange .. => b.covers d.act
    | _ => false

/-- (b) and (f): the fair market value that is "conclusive": the appraisal, or
for a home-rule municipality the price at a proper public auction, except for a
(b)(3) exchange, which (f) leaves to appraisal alone. **A choice:** when both
exist the auction price is used (`CaseLaw.appraisalOrAuction`). -/
def fairMarketValue (d : Deal) : Option Cents :=
  match d.valueAuction with
  | some a => if d.homeRuleCity && a.proper && !isRowExchange d then some a.price else d.appraisal
  | none => d.appraisal

/-- (l): is the price under fair market value? Under the value the appraisal or
auction fixes, when there is one. **A choice:** without one it is a finding,
`Sister.forLessThanValue` (`CaseLaw.sisterValueUnknown`). -/
def belowMarket (d : Deal) (s : Sister) : Bool :=
  match fairMarketValue d with
  | some v => d.price < v
  | none => s.forLessThanValue

/-- An improvement of which (f) speaks. -/
inductive ImprovementState where
  /-- "constructed on the affected land" -/
  | constructed
  /-- "to be constructed by an entity other than the political subdivision" -/
  | toBeConstructed (byOtherThanSubdivision : Bool)
  deriving DecidableEq, Repr

/-- (f), second sentence: "The cost of any streets, utilities, or other
improvements constructed on the affected land or to be constructed by an entity
other than the political subdivision on the affected land may be considered in
determining that fair market value": the value in a (b)(3) exchange. It permits
and does not require. **A choice:** "by an entity other than the political
subdivision" limits only improvements still to be built
(`CaseLaw.improvementsByWhom`). -/
def s272_001_f_mayConsider (d : Deal) (onAffectedLand : Bool) (i : ImprovementState) : Bool :=
  isRowExchange d && onAffectedLand &&
    match i with
    | .constructed => true
    | .toBeConstructed byOther => byOther

/-- (g), (j) and (l): the three subsections that allow less than fair market value. -/
def belowValueAllowed (d : Deal) : Bool :=
  (d.housing.any fun h => s272_001_g h && h.servesPublicPurpose) ||
  d.higherEd.any s272_001_j ||
  d.sister.any fun s => s272_001_l s d.act (belowMarket d s)

/-- (b), second sentence: (b) land "may not be conveyed, sold, or exchanged for
less than the fair market value ... unless" it goes to abutting owners of the
underlying fee. **A choice:** (g), (j) and (l) override it
(`CaseLaw.belowValueOverFloor`). -/
def s272_001_b_price (d : Deal) : Bool :=
  !(isBLand d && d.act != .lease) || d.buyerAbutsAndOwnsFee || belowValueAllowed d ||
    (fairMarketValue d).any (· ≤ d.price)

/-- (a), first sentence: the exceptions. (h) excuses notice for the sale to the
lessee (`CaseLaw.lakeLandToOthers`). -/
def noticeExcepted (d : Deal) : Bool :=
  isBLand d ||
  d.housing.any s272_001_g ||
  (d.act == .sale && d.lake.any fun l => s272_001_h_sale l d.price) ||
  d.cdbg.any s272_001_i ||
  d.higherEd.any s272_001_j ||
  (d.sister.any fun s => s272_001_l s d.act (belowMarket d s)) ||
  (d.act == .sale && d.parkSale253001ej)

/-- (a): notice is required "before land ... may be sold or exchanged for other land". -/
def noticeRequired (d : Deal) : Bool :=
  sectionApplies d && (d.act == .sale || d.act == .exchangeForLand) && !noticeExcepted d

/-- (a) "except as provided by Section 253.008": a municipality's auction. -/
def auctionRoute (d : Deal) : Bool :=
  d.act == .sale && d.cityAuction.any fun a => s253_008_b a d.made

/-- Does § 272.001 allow the deal? -/
def allowed (d : Deal) : Bool :=
  !sectionApplies d ||
  (!(d.act == .sale && d.lake.any s272_001_h_bar) && s272_001_b_price d &&
    (!noticeRequired d || (d.notice.any fun n => s272_001_a n d.made d.appraisal d.price) ||
      auctionRoute d))

/-- (c): (b)(1) and (2) land "may be sold to: (1) abutting property owners in the
same subdivision if the land has been subdivided; or (2) abutting property
owners in proportion to their abutting ownership". Is this a sale (c) describes?
(c) permits; `CaseLaw.othersMayBuyStrips` is whether it also forbids. -/
def s272_001_c (abutting subdivided sameSubdivision proportionalAndEquitable : Bool) : Bool :=
  abutting && ((subdivided && sameSubdivision) || proportionalAndEquitable)

/-- (c)(2): shares "in proportion to their abutting ownership". `parts` pairs
each owner's frontage with the area allotted. -/
def s272_001_c2_proportional (parts : List (Nat × Nat)) : Bool :=
  let frontage := (parts.map (·.1)).sum
  let area := (parts.map (·.2)).sum
  parts.all fun p => p.2 * frontage == p.1 * area

#guard s272_001_c true true true false && s272_001_c true false false true && !s272_001_c false true true true
#guard s272_001_c2_proportional [(100, 200), (50, 100)] && !s272_001_c2_proportional [(100, 150), (50, 150)]

/-- (d): "does not require the governing body ... to accept any bid or offer or
to complete a sale or exchange." -/
def s272_001_d_mustAccept : Bool := false

#guard !s272_001_d_mustAccept

def sampleNotice : Notice := { pubs := [⟨date 2026 3 2, .countyOfLand⟩, ⟨date 2026 3 9, .countyOfLand⟩] }

def ordinary : Deal :=
  { act := .sale, price := 100_000_00, made := date 2026 3 24, appraisal := some 95_000_00,
    notice := some sampleNotice }

#guard noticeRequired ordinary && allowed ordinary
#guard !allowed { ordinary with made := date 2026 3 23 }
#guard !allowed { ordinary with notice := none }
#guard !allowed { ordinary with price := 90_000_00 }
-- A street: no notice; full value unless the buyer abuts and owns the fee.
#guard allowed { ordinary with bTypes := [.streetOrAlley], notice := none, price := 95_000_00 }
#guard !allowed { ordinary with bTypes := [.streetOrAlley], notice := none, price := 94_999_99 }
#guard allowed { ordinary with bTypes := [.streetOrAlley], notice := none, price := 1_00,
                               buyerAbutsAndOwnsFee := true }
-- To a university, for less than value, without notice.
#guard allowed { ordinary with price := 0, act := .donation, notice := none, higherEd := some {} }
-- Lake land under lease: not to anyone else, even with notice.
#guard !allowed { ordinary with lake := some { sampleLake with buyerIsLessee := false } }
#guard allowed { ordinary with price := 90_000_00, notice := none, lake := some sampleLake }
-- The city's auction under § 253.008 instead of sealed bids.
def sampleAuction : AuctionNotice :=
  { cityCountyDays := [date 2026 4 6, date 2026 4 13, date 2026 4 20] }

#guard allowed { ordinary with notice := none, made := date 2026 5 1, cityAuction := some sampleAuction }
-- To another subdivision for a nominal price, with no appraisal: (l) asks for none.
#guard allowed { ordinary with price := 1_00, appraisal := none, notice := none, sister := some {} }
#guard !allowed { ordinary with price := 1_00, appraisal := none, notice := none,
                                sister := some { forLessThanValue := false } }
-- At or above an appraised value the sale is not "made under this subsection".
#guard !allowed { ordinary with notice := none, sister := some {} }
-- (f): in a right-of-way exchange, streets the other party will build may be counted.
def rowDeal : Deal := { ordinary with act := .exchangeForLand, bTypes := [.rowExchange true true] }
#guard s272_001_f_mayConsider rowDeal true (.toBeConstructed true)
#guard s272_001_f_mayConsider rowDeal true .constructed
#guard !s272_001_f_mayConsider rowDeal true (.toBeConstructed false)
#guard !s272_001_f_mayConsider rowDeal false .constructed
#guard !s272_001_f_mayConsider ordinary true .constructed
-- School fund land and utility land: the section does not apply.
#guard allowed { ordinary with notice := none, price := 0, schoolFundExchangeLand := true }
#guard allowed { ordinary with notice := none, price := 0, utility := some {} }

/-- A sale of ordinary land, with none of the exceptions, needs a published offer
or a municipal auction. -/
theorem no_quiet_sale (d : Deal) (hr : noticeRequired d = true) (hn : d.notice = none)
    (ha : d.cityAuction = none) : allowed d = false := by
  have hs : sectionApplies d = true := by
    simp only [noticeRequired, Bool.and_eq_true] at hr; exact hr.1.1
  simp [allowed, hr, hs, hn, auctionRoute, ha]

/-- Never within 14 days: a sale made on or before the 14th day after every
publication fails (a). -/
theorem no_sale_within_fourteen_days (hp : Bool) (pubs : List Publication) (made : Day)
    (h : ∀ p ∈ pubs, made ≤ p.day.plus 14) : s272_001_a_timing hp pubs made = false := by
  simp only [s272_001_a_timing, List.any_eq_false, List.mem_filter, Bool.not_eq_true,
    Bool.and_eq_false_imp, decide_eq_false_iff_not]
  intro p _ q hq _
  exact Nat.not_lt.mpr (h q hq.1)

/-- The two readings of (a): the words alone allow a noticed sale for less than
the appraisal; the courts' implied appraisal does not. -/
theorem appraisal_two_answers :
    s272_001_a_text sampleNotice (date 2026 3 24) = true ∧
    s272_001_a sampleNotice (date 2026 3 24) (some 95_000_00) 90_000_00 = false := by decide

end LandSale

/-! ## 5. Questions the text leaves open -/

namespace CaseLaw

def unitsPerAcreImplicit : OpenQuestion where
  sections := [(.LG, "212.003")]
  question := "Does § 212.003(a)(4) bar a rule for the extraterritorial jurisdiction that does \
    not speak of residential units but sets a minimum lot size that controls their number?"
  assumed := "Yes: a regulation's subjects include what it controls implicitly (`minimumLotSize`)."

def unitsPerAcreImplicit_ruling : Ruling unitsPerAcreImplicit where
  citation := "Town of Annetta South v. Seadrift Development, L.P., 446 S.W.3d 823 (Tex. \
    App.—Fort Worth 2014, pets. denied)"
  opinion := 2737219
  court := .appeals
  words := "it is clear that Ordinance 011 does control or “regulate” the number of residential \
    units that can be built per acre on land within the Town’s ETJ"
  holding := "A two-acre minimum lot size applied in the extraterritorial jurisdiction regulates \
    units per acre and violates § 212.003(a)(4)."
  changed := false
  currency := "§ 212.003(a)(4) has not changed since the opinion."

def waterQualityMeasure : OpenQuestion where
  sections := [(.LG, "212.002"), (.LG, "212.003")]
  question := "Do §§ 212.002 and 212.003 govern a water quality control ordinance whose limits, \
    such as on impervious cover, affect what may be built outside the city?"
  assumed := "No: `waterQualityMeasure` takes it out of the bar of § 212.003(a)."

def waterQualityMeasure_ruling : Ruling waterQualityMeasure where
  citation := "Quick v. City of Austin, 7 S.W.3d 109, 121 (Tex. 1998)"
  opinion := 1870416
  court := .highest
  words := "We therefore conclude that sections 212.002 and 212.003 apply only to zoning \
    statutes, not water control measures such as the Ordinance."
  holding := "A water quality control ordinance that is not a zoning regulation is not subject to \
    §§ 212.002 and 212.003, though it limits impervious cover."
  changed := true
  currency := "§ 212.003(a) was amended in 2001 (adding (a)(5)) and 2003 (adding groundwater \
    ordinances); (a)(1)-(4), which Quick read, are unchanged, and Annetta South (2014) \
    distinguishes Quick as a water control case without questioning it."

def groundwaterClauses : OpenQuestion where
  sections := [(.LG, "212.003")]
  question := "In § 212.003(a), do \"by persons other than retail public utilities\" and \"for \
    the purpose of preventing ...\" limit only the groundwater ordinances, or also the road \
    access ordinances?"
  assumed := "Only the groundwater ordinances (`s212_003_a_extends`)."

def severalCopies : OpenQuestion where
  sections := [(.LG, "214.0012"), (.LG, "214.001")]
  question := "When a city sends one person the final decision in more than one of the ways \
    § 214.0012(a) names, from which date do the 30 days run?"
  assumed := "The first (`startDay`)."

def calendarDaysRoll : OpenQuestion where
  sections := [(.LG, "214.0012"), (.GV, "311.014"), (.LG, "1.002")]
  question := "Is the period of \"30 calendar days\" in § 214.0012(a) extended under Gov't Code \
    § 311.014(b) when its last day is a weekend or legal holiday?"
  assumed := "Yes (`lastDay`)."

def unverifiedPetition : OpenQuestion where
  sections := [(.LG, "214.0012")]
  question := "Does a petition without the verification § 214.0012(a) names fail to invoke \
    review even when the city does not object to the defect?"
  assumed := "No: the defect defeats it only if objected to (`Petition.proper`)."

def unverifiedPetition_ruling : Ruling unverifiedPetition where
  citation := "City of Houston v. Carlson, 393 S.W.3d 350 (Tex. App.—Houston [14th Dist.] 2012)"
  opinion := 5112766
  court := .appeals
  words := "We hold a defect in verification under Section 214.0012 is not jurisdictional and \
    the City waived any complaint regarding defects in verification by not specially excepting."
  holding := "A missing verification does not keep the district court from hearing the petition, \
    and the city waives the complaint unless it specially excepts."
  changed := false
  currency := "§ 214.0012 was last amended in 2019, after the opinion; the words of (a) asking \
    for a verified petition, which it read, are in today's text."

def partialReversalFees : OpenQuestion where
  sections := [(.LG, "214.0012")]
  question := "Under § 214.0012(h), is a decision affirmed in part and reversed in part, but \
    not substantially reversed, \"not substantially reversed but only modified\"?"
  assumed := "Yes (`s214_0012_h_mandatory`)."

def leastDelayScope : OpenQuestion where
  sections := [(.LG, "214.0012")]
  question := "Does the second sentence of § 214.0012(i), on least possible delay, reach every \
    appeal under the section or only those with a city of 500,000 or more?"
  assumed := "Only those (`s214_0012_i_leastDelay`)."

def zoningExemptionOr : OpenQuestion where
  sections := [(.LG, "245.004")]
  question := "Is a municipal zoning regulation exempt under § 245.004(2) when it either does \
    not affect the listed subjects or does not change development permitted by a required \
    covenant, or only when it does neither?"
  assumed := "Only when it does neither (`s245_004`)."

def zoningExemptionOr_ruling : Ruling zoningExemptionOr where
  citation := "FLCT, Ltd. v. City of Frisco, 493 S.W.3d 238 (Tex. App.—Fort Worth 2016)"
  opinion := 5285590
  court := .appeals
  words := "we conclude and hold that Owners’ pleadings and evidentiary facts show that ,the \
    exemption in section 245.004(2) does not preclude their remaining chapter 245 claims."
  holding := "The court asked whether the zoning ordinance affected a listed subject or changed \
    development permitted by a required covenant, and held that affecting property \
    classification kept the exemption from applying, with no change to a covenant shown."
  changed := true
  currency := "§ 245.004 was last amended in 2005; the opinion quotes and reads the present (2)."

def otherAgencyFiling : OpenQuestion where
  sections := [(.LG, "245.002")]
  question := "Does a filing with an agency of one political subdivision, say a county, fix the \
    rules an agency of another, say a city, may apply to its own permits for the project?"
  assumed := "No (`Recipient.otherSubdivision`)."

def otherAgencyFiling_ruling : Ruling otherAgencyFiling where
  citation := "Shumaker Enterprises, Inc. v. City of Austin, 325 S.W.3d 812 (Tex. App.—Austin \
    2010, no pet.)"
  opinion := 2290665
  court := .appeals
  words := "Accordingly, we hold that Shumaker’s filing with the County did not impact the City’s \
    imposition of requirements for the issuance of a City permit."
  holding := "An application filed with the county does not fix the requirements the city applies \
    to its own permit. Section 242.001(c), which keeps accrued chapter 245 rights when the \
    extraterritorial jurisdiction changes, was held inapplicable only because the project was a \
    mining operation and not a subdivision, so the answer does not reach plats and related \
    permits under it. The court expressly did not decide about another agency of the same \
    political subdivision, or a county permit issued before the city's jurisdiction grew."
  changed := false
  currency := "§ 245.002 has not been amended since 2005; the opinion reads the present (a) and (a-1)."

def sameSubdivisionAgency : OpenQuestion where
  sections := [(.LG, "245.002"), (.LG, "245.001")]
  question := "Does a filing with one agency of a political subdivision fix the rules another \
    agency of the same subdivision may apply to the project? Shumaker expressly did not decide \
    it, though its reasoning speaks of a filing with the agency that decides the permit."
  assumed := "Yes (`fixingDay`)."

def oldTextPlans : OpenQuestion where
  sections := [(.LG, "245.002")]
  question := "For a project commenced before April 27, 2005, which filings fix the rules: is a \
    preliminary plan or other plan filed for approval an application for the first permit in \
    the series, and is fair notice asked?"
  assumed := "Any application for a permit of the series, a preliminary plan filed for approval \
    included, with no fair notice asked (`fixingDay`). Harper Park Two, LP v. City of Austin, \
    359 S.W.3d 247 (Tex. App.—Austin 2011), applied the 1999 text from a preliminary plan \
    application where the parties did not dispute that it invoked chapter 245."

def oldFilingDate : OpenQuestion where
  sections := [(.LG, "245.002")]
  question := "For a project commenced before April 27, 2005, on what day is a mailed \
    application filed, when the text then defined none?"
  assumed := "The day it arrives (`s245_002_a1_filedOn`)."

def firstOfTwoEvents : OpenQuestion where
  sections := [(.LG, "245.002")]
  question := "§ 245.002(a) fixes the requirements in effect when (1) the permit application or \
    (2) a development plan or plat application is filed. When both are, which governs?"
  assumed := "The first filed (`vestingDay`)."

def expiredApplication : OpenQuestion where
  sections := [(.LG, "245.002")]
  question := "Does the filing of an application that later expired under § 245.002(e) still fix \
    the rules for the project?"
  assumed := "No (`fixingDay`)."

def enhanceScope : OpenQuestion where
  sections := [(.LG, "245.002")]
  question := "In § 245.002(d), does \"that enhance or protect the project\" also limit the \
    recorded plat notes and restrictive covenants?"
  assumed := "No, only the change in law (`s245_002_d`)."

def commencedOnTheDay : OpenQuestion where
  sections := [(.LG, "245.003")]
  question := "Does chapter 245 reach a project commenced on September 1, 1997, with nothing \
    filed or issued before that day?"
  assumed := "No (`commenced_on_the_day_not_covered`)."

def appraisalUnderA : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Does a sale on published notice under § 272.001(a) need an appraisal of fair \
    market value that supports the price?"
  assumed := "Yes (`s272_001_a`), though the words of (a) ask for none (`s272_001_a_text`)."

def appraisalUnderA_ruling : Ruling appraisalUnderA where
  citation := "Killam Ranch Properties, Ltd. v. Webb County, 376 S.W.3d 146 (Tex. App.—San \
    Antonio 2012) (en banc)"
  opinion := 9818784
  court := .appeals
  words := "As stated in Collins “[s]ection 263.007(c)(1) requires only that county officials \
    obtain an appraisal to establish the fair market value of the land and section 272.001(a) \
    implicitly requires the same procedure.”"
  holding := "Following Collins v. County of El Paso, a sale under § 272.001(a) needs an appraisal; \
    one that supports the fair market value and the accepted bid satisfies it."
  changed := false
  currency := "§ 272.001 was amended in 2019 and 2023, after the opinion; the words of (a) on \
    notice and bids and the appraisal words of (b), (f) and (h), on which the implied \
    requirement rests, are in today's text."

def waitingPeriodWeekend : OpenQuestion where
  sections := [(.LG, "272.001"), (.GV, "311.014")]
  question := "When the 14th day after the second publication is a weekend or holiday, does \
    Gov't Code § 311.014(b) push the earliest day of sale later?"
  assumed := "No (`s272_001_a_timing`)."

def auctionTwentiethDay : OpenQuestion where
  sections := [(.LG, "253.008")]
  question := "In § 253.008(b), must only the first of the three weekly notices precede the 20th \
    day before the auction, and are the weeks calendar weeks?"
  assumed := "The first only, in consecutive Monday-to-Sunday weeks (`threeWeeks`)."

def valueAuctionWait : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Does notice \"in the manner described by Subsection (a)\" of a value-setting \
    auction under § 272.001(b) carry the 14-day wait after the second publication?"
  assumed := "Yes (`ValueAuction.proper`)."

def appraisalOrAuction : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "When a home-rule city has both an appraisal and a proper auction price and they \
    differ, which is the conclusive fair market value under § 272.001(b)?"
  assumed := "The auction price (`fairMarketValue`)."

def belowValueOverFloor : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "May land of a type in § 272.001(b) go for less than fair market value under \
    (g), (j) or (l), though (b) forbids it except to abutting fee owners?"
  assumed := "Yes (`s272_001_b_price`)."

def sisterAtFullValue : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Is a sale to another political subdivision at full fair market value, on the \
    terms of § 272.001(l)(1)-(3), excused from notice and bidding?"
  assumed := "No: (l) speaks of donations and sales for less (`s272_001_l`)."

def lakeLandToOthers : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Subsection (a) excepts \"the types of land and interests covered by\" (h). May a \
    city sell unleased lake land to someone other than a lessee without notice and bids?"
  assumed := "No: only the sale to the lessee is excused (`noticeExcepted`)."

def ofRecordScope : OpenQuestion where
  sections := [(.LG, "214.0012")]
  question := "In \"Any owner, lienholder, or mortgagee of record\", does \"of record\" qualify \
    the owner and lienholder too, or only the mortgagee?"
  assumed := "All three (`s214_0012_a_standing`)."

def lakePrice : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Under § 272.001(h), may the city sell to the lessee without notice for more than \
    the fair market value the certified appraiser determined?"
  assumed := "No: the price is that value (`s272_001_h_sale`)."

def lakeInstrument : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Does a conveyance under § 272.001(h) whose instrument omits the required \
    statement about Water Code § 11.142(a) lose the excuse from notice and bids?"
  assumed := "Yes (`s272_001_h_sale`)."

def sisterValueUnknown : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "§ 272.001(l) names no appraisal. How is it known that a sale to another political \
    subdivision is \"for less than fair market value\" when none was obtained?"
  assumed := "As a finding of fact (`Sister.forLessThanValue`); an appraisal or auction price, \
    when there is one, controls (`belowMarket`)."

def improvementsByWhom : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "In § 272.001(f), does \"by an entity other than the political subdivision\" also \
    limit improvements already constructed on the affected land?"
  assumed := "No, only those to be constructed (`s272_001_f_mayConsider`)."

def othersMayBuyStrips : OpenQuestion where
  sections := [(.LG, "272.001")]
  question := "Does § 272.001(c), \"may be sold to\" abutting owners, forbid selling a (b)(1) \
    strip or a (b)(2) street to anyone else at fair market value?"
  assumed := "No: `allowed` does not require the buyer to abut."

theorem groundwaterClauses_settled : Settled groundwaterClauses := sorry
theorem severalCopies_settled : Settled severalCopies := sorry

def calendarDaysRoll_statute : StatuteAnswer calendarDaysRoll where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Loc. Gov't Code §§ 1.002, 214.0012(a)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "The 30 days are a period, and Local Gov't Code § 1.002 applies chapter 311 to this code. \
    'Calendar days' only says that every day is counted, as opposed to business days. It does \
    not say the last day may fall on a closed day, so (b) extends it."
  changed := false

theorem ofRecordScope_settled : Settled ofRecordScope := sorry
theorem partialReversalFees_settled : Settled partialReversalFees := sorry
theorem leastDelayScope_settled : Settled leastDelayScope := sorry
theorem sameSubdivisionAgency_settled : Settled sameSubdivisionAgency := sorry
theorem oldTextPlans_settled : Settled oldTextPlans := sorry
theorem oldFilingDate_settled : Settled oldFilingDate := sorry

def firstOfTwoEvents_statute : StatuteAnswer firstOfTwoEvents where
  citation := "Tex. Loc. Gov't Code § 245.002(b)"
  code := .LG
  sect := "245.002"
  words := "requirements in effect at the time the original application for the first permit in that \
    series is filed shall be the sole basis for consideration of all subsequent permits \
    required for the completion of the project."
  holding := "Subsection (b) makes all permits for a project one series, expressly counting preliminary \
    plans, plats and development permits together, so the requirements in effect at the first \
    filing (one giving fair notice, where (a-1) applies) are the basis for later permits. A \
    later filing does not move the date, although under (d) the permit holder may take \
    advantage of later changes that enhance or protect the project."
  changed := false

theorem expiredApplication_settled : Settled expiredApplication := sorry
theorem enhanceScope_settled : Settled enhanceScope := sorry
theorem commencedOnTheDay_settled : Settled commencedOnTheDay := sorry
theorem waitingPeriodWeekend_settled : Settled waitingPeriodWeekend := sorry
theorem auctionTwentiethDay_settled : Settled auctionTwentiethDay := sorry
theorem valueAuctionWait_settled : Settled valueAuctionWait := sorry
theorem appraisalOrAuction_settled : Settled appraisalOrAuction := sorry
theorem belowValueOverFloor_settled : Settled belowValueOverFloor := sorry
theorem sisterAtFullValue_settled : Settled sisterAtFullValue := sorry
theorem sisterValueUnknown_settled : Settled sisterValueUnknown := sorry
theorem improvementsByWhom_settled : Settled improvementsByWhom := sorry
theorem lakeLandToOthers_settled : Settled lakeLandToOthers := sorry
theorem lakePrice_settled : Settled lakePrice := sorry
theorem lakeInstrument_settled : Settled lakeInstrument := sorry
theorem othersMayBuyStrips_settled : Settled othersMayBuyStrips := sorry

end CaseLaw

end TxLaw.Rules.LG.PlattingPermitsAndLandSales
