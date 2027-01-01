import TxLaw.Rules.Core

/-!
# Property Code §§ 41.001–41.004 and Constitution art. XVI, § 51: the homestead

How large a homestead may be (§ 41.002) and when it is urban (§ 41.002(c)),
set against Constitution art. XVI, § 51; what may be enforced against it
(§ 41.001(a)–(b)), with what art. XVI, § 50(a)(5), (a)(8), (c), (e) and (f) add
about which liens are valid (`properlyFixed`); the six-month protection of sale
proceeds (§ 41.001(c));
temporary renting (§ 41.003); abandonment (§ 41.004). From the official text
(current through 2025). Area is in hundredths of an acre (`10_00` is 10 acres);
dates are `Day`s. The six months of § 41.001(c) are counted under Gov't Code
§ 311.014(c) (`plusMonths`), made part of the Property Code by § 1.002;
`s41001c` is that period as counted, and `s41001cOn` carries its last day past a
weekend or holiday under § 311.014(b).

Section 41.002(a)–(b) turn on *use* ("for the purposes of an urban home", "of a
rural home"), so use is an input (`s41002`); reading (c) as the whole test is a
marked choice (`statuteLimit`). Section 51 does not define "in a city, town or
village"; tying it to municipal limits is a named reading (`limitsReading`).

* § 51's ceiling is every clause that applies (`constCeiling_iff`); a village is
  in both clauses and gets the lower.
* Where use and § 51's location agree, every § 41.002 limit is within § 51's
  ceiling (`within_ceiling_when_locations_agree`).
* Only under two readings neither text settles — (c) as the whole test, and "in
  a city" meaning within municipal limits — does a family home inside city
  limits with two services get 200 acres against § 51's 10
  (`city_limits_home_rural_under_c_only_reading`); not shown to be a conflict.
* A lien that had attached before the property became homestead is enforced
  whatever it secures (`s41001a`'s `Timing`). Neither
  § 41.001(a) nor § 50 mentions such a lien; the rule followed is *Inwood North
  Homeowners' Ass'n v. Harris*, 736 S.W.2d 632 (Tex. 1987).
* The statute's figure is lower than § 51's ceiling for a single adult's rural
  homestead (100 against 200) and, under the limits reading, an urban ETJ home
  (10 against 200). Whether § 50(a) with § 51 protects the acreage § 41.002
  does not is not settled by the printed text
  (`single_rural_statute_below_const`, `etj_home_urban_by_statute_only`).

Not modelled: what counts as "used for the purposes of" a home; who is a
family; contiguity; designation under §§ 41.005, 41.021–41.024 (§ 41.005 is
read only for where "not otherwise entitled" attaches); art. XVI, § 50(a)(6),
(f)(2)(A)–(D) and (k)–(p), taken as given; whether § 50(e) reaches a reverse
mortgage that pays off an earlier debt (`.reverseMortgage` is not tested under
it, though a `.refinance` whose new loan is one is held to (e) as written); § 50's
earlier texts (today's is applied whatever the lien's date, a prior lien apart);
§ 53.254(d)–(g); reinvestment of proceeds; what amounts to abandonment; when a
lien attaches, when property becomes homestead, and whether a prior lien is
otherwise valid (the two days are given and compared); the order of events within
one day (a
contract executed on the day work begins, or a lien attaching on the day the
property becomes homestead, is not "before"); a prior lien on a burial lot
(`s41001aBurial` takes no timing input); Property Code ch. 209's limits on a property owners'
association's foreclosure. Not legal advice.
-/

namespace TxLaw.Rules.PR.HomesteadSize

/-! ## 1. Types -/

/-- Whose homestead it is. § 41.002(a)–(b); art. XVI, § 51 says "a single adult
person, or the head of a family". -/
inductive Claimant where
  | family
  | singleAdult
  deriving DecidableEq, Repr

/-- § 41.002(a)–(b): the use the land is put to. `urban` covers (a)'s "an urban
home or ... both an urban home and a place to exercise a calling or business". -/
inductive Use where
  | urban
  | rural
  deriving DecidableEq, Repr

/-- Where the property is and what serves it, at the time the designation is
made. § 41.002(c). -/
structure Place where
  /-- (c)(1): "within the limits of a municipality" -/
  inMunicipality : Bool := false
  /-- (c)(1): within "its extraterritorial jurisdiction" -/
  inETJ : Bool := false
  /-- (c)(1): within "a platted subdivision" -/
  inPlattedSubdivision : Bool := false
  /-- (c)(2): "served by police protection" -/
  police : Bool := false
  /-- (c)(2): "paid or volunteer fire protection" -/
  fire : Bool := false
  /-- (c)(2)(A), provided by or under contract to a municipality. -/
  electric : Bool := false
  /-- (c)(2)(B) -/
  naturalGas : Bool := false
  /-- (c)(2)(C) -/
  sewer : Bool := false
  /-- (c)(2)(D) -/
  stormSewer : Bool := false
  /-- (c)(2)(E) -/
  water : Bool := false
  deriving DecidableEq, Repr

/-- Where art. XVI, § 51 puts the homestead. The constitution does not define
these words; this field is taken as a fact, separate from `Place`. -/
inductive ConstLoc where
  | city | town | village
  /-- none of the three -/
  | outside
  deriving DecidableEq, Repr

/-- A homestead claim. -/
structure Home where
  /-- § 41.002(a)–(b) -/
  claimant : Claimant
  /-- § 41.002(a), (b)(2): a single adult "not otherwise entitled to a homestead".
  **A choice:** the qualifier modifies only "single, adult person", as (b)(2)
  and § 41.005(b), (c)(2) place it; it is ignored for a family. -/
  notOtherwiseEntitled : Bool := true
  /-- § 41.002(c) -/
  place : Place := {}
  /-- art. XVI, § 51 -/
  constLoc : ConstLoc := .outside
  deriving DecidableEq, Repr

/-- Art. XVI, § 50(a)(5)(D): where the owner and spouse executed a contract to
repair or renovate. -/
inductive SigningPlace where
  /-- "the office of a third-party lender making an extension of credit for the
  work and material" -/
  | thirdPartyLender
  /-- "an attorney at law" -/
  | attorney
  /-- "a title company" -/
  | titleCompany
  | elsewhere
  deriving DecidableEq, Repr

/-- A contract for work and material "used to repair or renovate existing
improvements": the § 53.254(a)–(c) facts and those art. XVI, § 50(a)(5)(A)–(D)
asks for. -/
structure RepairContract where
  /-- § 53.254(a), § 50(a)(5)(A): "contracted for in writing" -/
  written : Bool
  /-- § 50(a)(5)(B): the day the owner or the owner's spouse first executed it;
  also § 53.254(b)'s day unless `signedInFull` gives a later one -/
  executed : Day
  /-- § 53.254(b): the day material was first furnished or labor first performed -/
  workBegan : Day
  ownerMarried : Bool
  /-- § 53.254(c) -/
  bothSpousesSigned : Bool
  /-- § 53.254(a)-(c): the day the last of those who must sign it did, where
  later than `executed`; `none` if all signed that day -/
  signedInFull : Option Day := none
  /-- (A): "the consent of both spouses ... given in the same manner as is
  required in making a sale and conveyance of the homestead" -/
  consentAsForSale : Bool := false
  /-- (B): the day "the owner makes written application for any extension of
  credit for the work and material"; `none` if no application was made -/
  applied : Option Day := none
  /-- (B), (C): "necessary to complete immediate repairs to conditions on the
  homestead property that materially affect the health or safety" -/
  immediateRepairs : Bool := false
  /-- (B), (C): "the owner of the homestead acknowledges such in writing" -/
  acknowledgedInWriting : Bool := false
  /-- (C): the contract "expressly provides that the owner may rescind the
  contract without penalty or charge within three days" -/
  rescissionClause : Bool := false
  /-- (D) -/
  signedAt : SigningPlace := .elsewhere
  deriving DecidableEq, Repr

/-- What one advance of additional funds in a refinance is for. Art. XVI,
§ 50(e)(2). -/
inductive FundsUse where
  /-- "reasonable costs necessary to refinance such debt" -/
  | refinanceCosts
  /-- a purpose of (a)(2) -/
  | taxes
  /-- a purpose of (a)(3) -/
  | owelty
  /-- a purpose of (a)(5) -/
  | improvements
  | other
  deriving DecidableEq, Repr

/-- What the refinancing loan is. Art. XVI, § 50(e)(1), (f)(1). -/
inductive NewLoan where
  /-- neither of the next two -/
  | ordinary
  /-- "an extension of credit described by Subsection (a)(6)" (taken as given) -/
  | homeEquity
  /-- one "described by Subsection ... (a)(7)", a reverse mortgage (taken as given) -/
  | reverseMortgage
  deriving DecidableEq, Repr

/-- The facts art. XVI, § 50(e) and (f) ask about a refinance. The defaults are
a refinance of (a)(1)-(a)(5) debt that advances nothing more. -/
structure RefinanceTerms where
  /-- (e): the debt refinanced is "described by any subsection under Subsections
  (a)(1)-(a)(5)" -/
  oldDebtA1toA5 : Bool := true
  /-- (f): "any portion of" the debt refinanced is an (a)(6) extension of credit -/
  oldDebtHasA6 : Bool := false
  /-- (e): what each advance of additional funds is for; none if no more was lent -/
  additionalFunds : List FundsUse := []
  newLoan : NewLoan := .ordinary
  /-- (f)(2): "all of the following conditions are met", (A)-(D) (taken as given) -/
  meetsF2 : Bool := false
  deriving DecidableEq, Repr

/-- What an encumbrance secures. § 41.001(b); art. XVI, § 50(a). -/
inductive Encumbrance where
  /-- (b)(1) -/
  | purchaseMoney
  /-- (b)(2) -/
  | taxes
  /-- (b)(3), constructing new improvements (art. XVI, § 50(a)(5) asks only that
  they be "contracted for in writing"; repair or renovation of existing ones is
  `repair`), with the § 53.254 facts: a written contract between the owner and
  the person furnishing work or material (53.254(a)); the day it was executed
  (**A choice**, as for `repair`: the day of the last signature it needs,
  `CaseLaw.repairLaterSignature`) and the day material was first furnished or labor first performed
  (53.254(b)); signed by both spouses if the owner is married (53.254(c)). -/
  | improvements (written : Bool) (executed workBegan : Day)
      (ownerMarried bothSpousesSigned : Bool)
  /-- (b)(3) for work and material to "repair or renovate existing
  improvements", on art. XVI, § 50(a)(5)'s further conditions. -/
  | repair (r : RepairContract)
  /-- (b)(4): imposed "against the entirety of the property" by court order or
  written agreement of the parties. -/
  | owelty (againstEntirety byCourtOrder byWrittenAgreement : Bool)
  /-- (b)(5): "the refinance of a lien against a homestead"; `existingLien` is
  whether there is a lien being refinanced. `terms` are what art. XVI,
  § 50(e)-(f) ask. -/
  | refinance (existingLien : Bool) (terms : RefinanceTerms := {})
  /-- (b)(6): meets art. XVI, § 50(a)(6) (taken as given). -/
  | homeEquity (meetsConstitution : Bool)
  /-- (b)(7): meets art. XVI, § 50(k)–(p) (taken as given). -/
  | reverseMortgage (meetsConstitution : Bool)
  /-- Art. XVI, § 50(a)(8), not in § 41.001(b)'s list: "the conversion and
  refinance of a personal property lien secured by a manufactured home to a lien
  on real property"; whether there is such a lien being converted. -/
  | manufacturedHome (personalPropertyLien : Bool)
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- When a lien attached and when the property became the claimant's homestead
(both given). -/
structure Timing where
  lienAttached : Day
  becameHomestead : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 41.002(c)(1): "located within the limits of a municipality or its
extraterritorial jurisdiction or a platted subdivision" -/
def s41002c1 (p : Place) : Bool := p.inMunicipality || p.inETJ || p.inPlattedSubdivision

/-- How many of (c)(2)(A)–(E) serve the property. -/
def servicesCount (p : Place) : Nat :=
  [p.electric, p.naturalGas, p.sewer, p.stormSewer, p.water].countP id

/-- § 41.002(c)(2): "served by police protection, paid or volunteer fire
protection, and at least three of the following services provided by a
municipality or under contract to a municipality". **A choice:** "provided by a
municipality or under contract" is read with the five listed services only, as
its place in the sentence suggests; police and fire may come from anyone. -/
def s41002c2 (p : Place) : Bool := p.police && p.fire && 3 ≤ servicesCount p

/-- § 41.002(c): "A homestead is considered to be urban if" (c)(1) and (c)(2). -/
def s41002c (p : Place) : Bool := s41002c1 p && s41002c2 p

/-- § 41.002(a): urban homestead of "a family or a single, adult person, not
otherwise entitled to a homestead, shall consist of not more than 10 acres". -/
def s41002a (h : Home) : Option Nat :=
  match h.claimant with
  | .family => some 10_00
  | .singleAdult => if h.notOtherwiseEntitled then some 10_00 else none

/-- § 41.002(b)(1): rural, "for a family, not more than 200 acres". -/
def s41002b1 : Nat := 200_00

/-- § 41.002(b)(2): rural, "for a single, adult person, not otherwise entitled
to a homestead, not more than 100 acres". -/
def s41002b2 : Nat := 100_00

/-- § 41.002(a)–(b) by use: the most land allowed as the homestead, or `none`
for a single adult otherwise entitled to a homestead. -/
def s41002 (use : Use) (h : Home) : Option Nat :=
  match use with
  | .urban => s41002a h
  | .rural => match h.claimant with
    | .family => some s41002b1
    | .singleAdult => if h.notOtherwiseEntitled then some s41002b2 else none

/-- § 41.002 with the use read off (c). **A choice:** (c) says "if", not "only
if"; this reads it as the whole test, so a home failing (c) is used as a rural
home. See `city_limits_home_rural_under_c_only_reading`. -/
def statuteLimit (h : Home) : Option Nat :=
  s41002 (if s41002c h.place then .urban else .rural) h

/-- Art. XVI, § 51, first clause: "The homestead, not in a town or city".
**A choice:** a village is not named here, so it is read as "not in a town or
city" by the literal words. -/
def ruralClause : ConstLoc → Bool
  | .city | .town => false
  | .village | .outside => true

/-- Art. XVI, § 51, second clause: "the homestead in a city, town or village". -/
def cityClause : ConstLoc → Bool
  | .city | .town | .village => true
  | .outside => false

/-- § 51, first clause: "not more than two hundred acres", where it applies. -/
def ruralCeiling (l : ConstLoc) : Option Nat := if ruralClause l then some 200_00 else none

/-- § 51, second clause: "not more than 10 acres", where it applies. -/
def cityCeiling (l : ConstLoc) : Option Nat := if cityClause l then some 10_00 else none

/-- The constitutional ceiling: the least of the clause ceilings that apply.
Both are "not more than" figures, so a homestead in both must meet both.
(Reading the second clause as the specific one for villages gives the same
answer.) The last case is never reached: see `constCeiling_iff`. -/
def constCeiling (l : ConstLoc) : Nat :=
  match cityCeiling l, ruralCeiling l with
  | some x, some y => min x y
  | some x, none => x
  | none, some y => y
  | none, none => 0

/-- § 41.001(b)(3) with § 53.254(a)–(c): "a written contract"; "executed before
the material is furnished or the labor is performed"; "If the owner is married,
the contract must be signed by both spouses." -/
def s41001b3 (written : Bool) (executed workBegan : Day)
    (ownerMarried bothSpousesSigned : Bool) : Bool :=
  written && executed < workBegan && (!ownerMarried || bothSpousesSigned)

/-- § 41.001(b)(4) -/
def s41001b4 (againstEntirety byCourtOrder byWrittenAgreement : Bool) : Bool :=
  againstEntirety && (byCourtOrder || byWrittenAgreement)

/-- § 41.001(b): "Encumbrances may be properly fixed on homestead property for"
(1)–(7). **A choice** for `repair`: the contract is not "executed before" the work
(§ 53.254(b)) until the last signature it needs is on it
(`CaseLaw.repairLaterSignature`). -/
def s41001b : Encumbrance → Bool
  | .purchaseMoney | .taxes => true
  | .improvements w ex wb m s => s41001b3 w ex wb m s
  | .repair r => s41001b3 r.written (r.signedInFull.getD r.executed) r.workBegan
      r.ownerMarried r.bothSpousesSigned
  | .owelty ent co wa => s41001b4 ent co wa
  | .refinance l _ => l
  | .homeEquity ok | .reverseMortgage ok => ok
  | .manufacturedHome _ | .other => false

/-- Art. XVI, § 50(a)(5)(B)-(C): "unless the work and material are necessary to
complete immediate repairs ... and the owner of the homestead acknowledges such
in writing". -/
def s50a5Emergency (r : RepairContract) : Bool := r.immediateRepairs && r.acknowledgedInWriting

/-- (A): in writing, "with the consent of both spouses, in the case of a family
homestead", given as for a sale. Read as asked of a married owner. -/
def s50a5A (r : RepairContract) : Bool := r.written && (!r.ownerMarried || r.consentAsForSale)

/-- (B): the contract "is not executed by the owner or the owner's spouse before
the fifth day after the owner makes written application for any extension of
credit", emergencies apart. **A choice:** with no application there is no fifth
day to wait for (`CaseLaw.repairWithoutApplication`). -/
def s50a5B (r : RepairContract) : Bool :=
  s50a5Emergency r || r.applied.all (fun d => d.plus 5 ≤ r.executed)

/-- (C): the three-day right to rescind is in the contract, emergencies apart. -/
def s50a5C (r : RepairContract) : Bool := s50a5Emergency r || r.rescissionClause

/-- (D): executed "only at the office of a third-party lender ..., an attorney at
law, or a title company". No emergency exception. -/
def s50a5D (r : RepairContract) : Bool := r.signedAt != .elsewhere

/-- Art. XVI, § 50(a)(5) for repair or renovation: (A), (B), (C) "and" (D). -/
def s50a5 (r : RepairContract) : Bool := s50a5A r && s50a5B r && s50a5C r && s50a5D r

/-- Art. XVI, § 50(e): a refinance of (a)(1)-(a)(5) debt "that includes the
advance of additional funds may not be secured by a valid lien ... unless" (1) it
is an (a)(6) extension of credit, or (2) "all the additional funds" are for
refinancing costs or a purpose of (a)(2), (a)(3) or (a)(5). -/
def s50e (t : RefinanceTerms) : Bool :=
  !t.oldDebtA1toA5 || t.newLoan == .homeEquity || t.additionalFunds.all (· != .other)

/-- Art. XVI, § 50(f): a refinance of debt any portion of which is an (a)(6)
extension "may not be secured by a valid lien ... unless either" (1) the new loan
is described by (a)(6) or (a)(7), or (2) the conditions of (f)(2) are met. -/
def s50f (t : RefinanceTerms) : Bool :=
  !t.oldDebtHasA6 || t.newLoan != .ordinary || t.meetsF2

/-- Whether an encumbrance is one "properly fixed on homestead property":
§ 41.001(b), held to art. XVI, § 50(c): no lien on the homestead "shall ever be
valid unless it secures a debt described by this section". So a repair contract
must also meet § 50(a)(5)(A)-(D), and a refinance § 50(e) and (f). **A choice:**
a § 50(a)(8) manufactured-home conversion is enforced although § 41.001(b) does
not list it (`CaseLaw.manufacturedHomeConversion`). -/
def properlyFixed : Encumbrance → Bool
  | .repair r => s41001b (.repair r) && s50a5 r
  | .refinance l t => s41001b (.refinance l t) && s50e t && s50f t
  | .manufacturedHome l => l
  | e => s41001b e

/-- The lien had attached before the property became the claimant's homestead:
"the property has not become a homestead at the execution of the mortgage,
deed of trust or other lien" (`CaseLaw.priorEncumbrance_ruling`). A lien
arising at the same time as the homestead right is not "before". -/
def Timing.attachedBeforeHomestead (t : Timing) : Bool := t.lienAttached < t.becameHomestead

/-- § 41.001(a): a homestead is "exempt from seizure for the claims of
creditors except for encumbrances properly fixed on homestead property".
`true`: the claim may be enforced against the homestead. `none` is an unsecured
claim, which never may, however old. `timing`, where shown, says when the lien
attached and when the property became homestead. The words speak of
encumbrances fixed "on homestead property" and say nothing of one fixed earlier;
following `CaseLaw.priorEncumbrance_ruling`, the exemption does not reach a
lien that attached before, whether or not (b) lists what it secures. Which liens
are properly fixed is `properlyFixed`. -/
def s41001a (e : Option Encumbrance) (timing : Option Timing := none) : Bool :=
  match e with
  | none => false
  | some e => timing.any (·.attachedBeforeHomestead) || properlyFixed e

/-- § 41.001(a): burial lots are exempt on the same terms. The exception
reaches "encumbrances properly fixed on homestead property". **A choice** for a
lot that is not homestead property: no encumbrance on it is within the
exception, so it is exempt from every creditor's claim. -/
def s41001aBurial (lotIsHomesteadProperty : Bool) (e : Option Encumbrance) : Bool :=
  lotIsHomesteadProperty && s41001a e

/-- § 41.001(c): proceeds "are not subject to seizure for a creditor's claim for
six months after the date of sale". Gov't Code § 311.014(c): a period of months
counted from a day "ends on the same numerical day in the concluding month ...,
unless there are not that many days in the concluding month, in which case the
period ends on the last day of that month" (`plusMonths`). **A choice:**
protected from the date of sale through the last day of the period, inclusive.
This is the period before § 311.014(b); `s41001cOn` applies it. -/
def s41001c (sale t : Day) : Bool := sale ≤ t && t ≤ plusMonths sale 6

/-- § 41.001(c) with Gov't Code § 311.014(b): "If the last day of any period is a
Saturday, Sunday, or legal holiday, the period is extended to include the next
day that is not". **A choice:** "any period" includes a period of protection,
not only one in which something must be done
(`CaseLaw.proceedsPeriodWeekend`). -/
def s41001cOn (holiday : Holidays) (sale t : Day) : Bool :=
  sale ≤ t && t ≤ (plusMonths sale 6).rollPast (fun d => isWeekend d || holiday d)

/-- § 41.003: temporary renting "does not change its homestead character if the
homestead claimant has not acquired another homestead". `some true`: character
kept; `none`: the section says nothing. -/
def s41003 (acquiredAnother : Bool) : Option Bool := if acquiredAnother then none else some true

/-- Art. XVI, § 51: "any temporary renting of the homestead shall not change the
character of the same, when no other homestead has been acquired". -/
def s51Renting (acquiredAnother : Bool) : Option Bool :=
  if !acquiredAnother then some true else none

/-- § 41.004: "If a homestead claimant is married, a homestead cannot be
abandoned without the consent of the claimant's spouse." `true` means this
section does not bar the abandonment; it grants nothing. -/
def notBarredBy41004 (married spouseConsents : Bool) : Bool := !married || spouseConsents

/-- **A reading, not in the text:** § 51's "in a city, town or village" taken
to mean "within the limits of a municipality", (c)(1)'s first alternative.
Section 51 does not define its words. -/
def limitsReading (h : Home) : Bool := h.place.inMunicipality == cityClause h.constLoc

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "41.001"), (.PR, "41.002"), (.PR, "41.003"), (.PR, "41.004"), (.PR, "41.005"),
   (.PR, "53.254"), (.PR, "1.002"), (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014"),
   (.CN, "16.50"), (.CN, "16.51")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Size: statute against constitution -/

/-- **§ 51's ceiling is every clause that applies.** A homestead is within
`constCeiling` exactly when it is within 200 acres if the first clause applies
and within 10 acres if the second does. (So no place escapes both clauses.) -/
theorem constCeiling_iff (l : ConstLoc) (n : Nat) :
    n ≤ constCeiling l ↔ (ruralClause l = true → n ≤ 200_00) ∧ (cityClause l = true → n ≤ 10_00) := by
  cases l <;> simp [constCeiling, ruralCeiling, cityCeiling, ruralClause, cityClause] <;> omega

/-- The 10-acre ceiling governs exactly where the city clause applies. -/
theorem constCeiling_ten_iff_city (l : ConstLoc) : constCeiling l = 10_00 ↔ cityClause l = true := by
  cases l <;> decide

/-- A village is in both of § 51's clauses; the 10-acre one binds. -/
example : ruralCeiling .village = some 200_00 ∧ cityCeiling .village = some 10_00 ∧
    constCeiling .village = 10_00 := by decide

/-- **Agreement.** When the use § 41.002 turns on matches § 51's location (urban
use exactly when in a city, town or village), every limit § 41.002 sets is
within § 51's ceiling. -/
theorem within_ceiling_when_locations_agree (h : Home) (use : Use) (n : Nat)
    (hloc : (use == .urban) = cityClause h.constLoc) (hn : s41002 use h = some n) :
    n ≤ constCeiling h.constLoc := by
  rcases h with ⟨c, e, p, l⟩
  cases use <;> cases l <;> cases c <;> cases e <;>
    simp_all [s41002, s41002a, s41002b1, s41002b2, cityClause] <;> subst hn <;> decide

/-- Inside a city's limits with police, fire, water and sewer: two services. -/
def twoServices : Place :=
  { inMunicipality := true, police := true, fire := true, water := true, sewer := true }

/-- The same with municipal electric service: three. -/
def threeServices : Place := { twoServices with electric := true }

/-- **Conditional, not a demonstrated conflict.** A family home inside a city's
limits with two municipal services fails § 41.002(c) and, under the limits
reading, is "in a city" (ceiling 10 acres). *If* failing (c) means the land is
used as a rural home — the 'if'-as-'only if' reading the statement makes
explicit — (b)(1) allows 200 acres. Neither text settles either reading; with
urban use instead, `within_ceiling_when_locations_agree` applies. -/
theorem city_limits_home_rural_under_c_only_reading :
    ∃ h : Home, limitsReading h = true ∧ s41002c h.place = false ∧
      constCeiling h.constLoc = 10_00 ∧
      ∀ use : Use, (s41002c h.place = false → use = .rural) → s41002 use h = some 200_00 :=
  ⟨{ claimant := .family, constLoc := .city, place := twoServices },
   by decide, by decide, by decide, fun use hu => by rw [hu (by decide)]; decide⟩

/-- A home in a city's ETJ, outside its limits, with full services meets
§ 41.002(c), so (taking (c)'s "if" forward) it is used as an urban home: 10
acres. Under the limits reading it is "not in a town or city" under § 51:
ceiling 200. The statute's figure is lower than § 51's ceiling; whether § 50(a)
with § 51 protects the excess acreage that § 41.002 does not is not settled by
the printed text. -/
theorem etj_home_urban_by_statute_only :
    ∃ h : Home, limitsReading h = true ∧ h.place.inETJ = true ∧ s41002c h.place = true ∧
      constCeiling h.constLoc = 200_00 ∧
      ∀ use : Use, (s41002c h.place = true → use = .urban) → s41002 use h = some 10_00 :=
  ⟨{ claimant := .family, place := { threeServices with inMunicipality := false, inETJ := true } },
   by decide, by decide, by decide, by decide, fun use hu => by rw [hu (by decide)]; decide⟩

/-- A single adult's rural homestead, "not in a town or city": 100 acres under
§ 41.002(b)(2), 200 under § 51, which draws no line between a family and a
single adult. The statute's figure is lower than § 51's ceiling; whether § 50(a)
("The homestead ... of a single adult person") with § 51 protects the excess
acreage that § 41.002 does not is not settled by the printed text. -/
theorem single_rural_statute_below_const (h : Home) (use : Use)
    (hc : h.claimant = .singleAdult) (he : h.notOtherwiseEntitled = true) (hu : use = .rural)
    (hr : ruralClause h.constLoc = true) (hcity : cityClause h.constLoc = false) :
    s41002 use h = some 100_00 ∧ constCeiling h.constLoc = 200_00 := by
  subst hu
  rcases h with ⟨c, e, p, l⟩
  simp only at hc he hr hcity
  subst hc he
  cases l <;> simp_all [ruralClause, cityClause, s41002, s41002b2] <;> decide

/-- 150 acres, rural, single adult: within § 51's ceiling, over § 41.002(b)(2)'s. -/
example : ∃ h : Home, h.claimant = .singleAdult ∧ ruralClause h.constLoc = true ∧
    150_00 ≤ constCeiling h.constLoc ∧ ∀ n, s41002 .rural h = some n → n < 150_00 :=
  ⟨{ claimant := .singleAdult }, by decide, by decide, by decide,
   fun n hn => by simp [s41002, s41002b2] at hn; omega⟩

/-- More services never turn an urban home rural: (c) is monotone in each fact. -/
theorem urban_monotone (p q : Place)
    (h1 : p.inMunicipality → q.inMunicipality) (h2 : p.inETJ → q.inETJ)
    (h3 : p.inPlattedSubdivision → q.inPlattedSubdivision)
    (h4 : p.police → q.police) (h5 : p.fire → q.fire)
    (h6 : p.electric → q.electric) (h7 : p.naturalGas → q.naturalGas)
    (h8 : p.sewer → q.sewer) (h9 : p.stormSewer → q.stormSewer) (h10 : p.water → q.water)
    (hp : s41002c p = true) : s41002c q = true := by
  have k : ∀ x y : Bool, (x = true → y = true) →
      (if x = true then 1 else 0) ≤ (if y = true then (1 : Nat) else 0) := by decide
  have := k _ _ h6; have := k _ _ h7; have := k _ _ h8; have := k _ _ h9; have := k _ _ h10
  simp only [s41002c, s41002c1, s41002c2, servicesCount, List.countP_cons, List.countP_nil, id,
    Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hp ⊢
  obtain ⟨hc1, ⟨hpol, hfire⟩, hn⟩ := hp
  refine ⟨?_, ⟨h4 hpol, h5 hfire⟩, by omega⟩
  rcases hc1 with (h | h) | h
  · exact Or.inl (Or.inl (h1 h))
  · exact Or.inl (Or.inr (h2 h))
  · exact Or.inr (h3 h)

/-- Under the (c)-only reading, one municipal service decides between 10 and
200 acres for a family. -/
theorem third_service_flips :
    statuteLimit { claimant := .family, place := twoServices } = some 200_00 ∧
    statuteLimit { claimant := .family, place := threeServices } = some 10_00 := by decide

/-! ### What may be enforced, § 41.001(a)–(b) -/

/-- (b)(3) with § 53.254(c): a married owner's improvement contract not signed
by both spouses is not an encumbrance properly fixed under § 41.001(b)(3),
however else it complies, so § 41.001(a) does not let it reach property that is
already homestead. -/
theorem improvements_need_both_spouses (w : Bool) (executed workBegan : Day) :
    s41001a (some (.improvements w executed workBegan true false)) = false := by
  simp [s41001a, properlyFixed, s41001b, s41001b3]

/-- § 50(a)(5)(D): a repair or renovation contract executed anywhere but a
lender's, attorney's or title company's office fixes no lien, emergency or not. -/
theorem repair_signed_elsewhere (r : RepairContract) (h : r.signedAt = .elsewhere) :
    s41001a (some (.repair r)) = false := by
  simp [s41001a, properlyFixed, s50a5, s50a5D, h]

/-- A roof repair, not an emergency, signed by both spouses at the kitchen table
with no rescission clause: the § 53.254 facts are all there, and no lien. The
same contract meeting (A), (C) and (D) is enforced; signed on the fourth day after
a credit application it is not, on the fifth it is. -/
example :
    let kitchen : RepairContract :=
      { written := true, executed := date 2026 3 1, workBegan := date 2026 3 2,
        ownerMarried := true, bothSpousesSigned := true }
    let office : RepairContract :=
      { kitchen with consentAsForSale := true, rescissionClause := true, signedAt := .titleCompany }
    s41001b (.repair kitchen) = true ∧ s41001a (some (.repair kitchen)) = false ∧
    s41001a (some (.repair office)) = true ∧
    s41001a (some (.repair { office with applied := some (date 2026 2 25) })) = false ∧
    s41001a (some (.repair { office with applied := some (date 2026 2 24) })) = true := by
  decide

/-- One spouse signs before the work begins and the other after it: no lien,
though both have signed. -/
example :
    let r : RepairContract :=
      { written := true, executed := date 2026 3 1, workBegan := date 2026 3 2,
        ownerMarried := true, bothSpousesSigned := true, consentAsForSale := true,
        rescissionClause := true, signedAt := .titleCompany }
    s41001a (some (.repair r)) = true ∧
    s41001a (some (.repair { r with signedInFull := some (date 2026 3 10) })) = false := by
  decide

/-- The written emergency acknowledgment excuses (B) and (C); the facts of an
emergency without it do not. -/
example :
    let r : RepairContract :=
      { written := true, executed := date 2026 3 1, workBegan := date 2026 3 2,
        ownerMarried := false, bothSpousesSigned := false, signedAt := .attorney,
        applied := some (date 2026 3 1), immediateRepairs := true }
    s41001a (some (.repair r)) = false ∧
    s41001a (some (.repair { r with acknowledgedInWriting := true })) = true := by
  decide

/-- § 50(e): a purchase-money refinance with extra cash for something else is not
secured by a valid lien; with the extra only for costs and taxes, or made as an
(a)(6) loan, it is. -/
example :
    s41001a (some (.refinance true)) = true ∧
    s41001a (some (.refinance true { additionalFunds := [.other] })) = false ∧
    s41001a (some (.refinance true { additionalFunds := [.refinanceCosts, .taxes] })) = true ∧
    s41001a (some (.refinance true { additionalFunds := [.refinanceCosts, .other] })) = false ∧
    s41001a (some (.refinance true { additionalFunds := [.other], newLoan := .homeEquity })) = true := by
  decide

/-- § 50(f): a home-equity loan refinanced as an ordinary loan needs (f)(2). -/
example :
    let t : RefinanceTerms := { oldDebtA1toA5 := false, oldDebtHasA6 := true }
    s41001a (some (.refinance true t)) = false ∧
    s41001a (some (.refinance true { t with meetsF2 := true })) = true ∧
    s41001a (some (.refinance true { t with newLoan := .homeEquity })) = true ∧
    s41001a (some (.refinance true { t with newLoan := .reverseMortgage })) = true := by
  decide

/-- § 50(a)(8): enforced, though § 41.001(b) does not list it. -/
example : s41001b (.manufacturedHome true) = false ∧
    s41001a (some (.manufacturedHome true)) = true ∧
    s41001a (some (.manufacturedHome false)) = false := by decide

/-- § 53.254(b): "executed before the material is furnished or the labor is
performed". A contract signed the day before work begins fixes the lien; one
signed the day work begins, or later, does not. -/
example :
    s41001a (some (.improvements true (date 2026 3 1) (date 2026 3 2) false false)) = true ∧
    s41001a (some (.improvements true (date 2026 3 2) (date 2026 3 2) false false)) = false ∧
    s41001a (some (.improvements true (date 2026 3 3) (date 2026 3 2) false false)) = false := by
  decide

/-- A lien that attached before the property was homestead reaches it whatever
it secures. -/
theorem prior_lien_reaches (e : Encumbrance) (t : Timing)
    (h : t.lienAttached < t.becameHomestead) : s41001a (some e) (some t) = true := by
  simp [s41001a, Timing.attachedBeforeHomestead, h]

/-- An unsecured claim never reaches the homestead, however old the debt. -/
theorem unsecured_never_reaches (t : Option Timing) : s41001a none t = false := rfl

/-- A lien outside (b)'s list: the time it attached decides. Attached the day
before the property became homestead, it reaches it; the same day or later, or
with no timing shown, it does not. -/
example : s41001a (some .other) = false ∧
    s41001a (some .other) (some ⟨date 1980 12 31, date 1981 1 1⟩) = true ∧
    s41001a (some .other) (some ⟨date 1981 1 1, date 1981 1 1⟩) = false ∧
    s41001a (some .other) (some ⟨date 1981 1 2, date 1981 1 1⟩) = false := by decide

/-- A purchase-money claim reaches a burial lot that is homestead property and,
under the choice in `s41001aBurial`, not one that is not. -/
example : s41001aBurial true (some .purchaseMoney) = true ∧
    s41001aBurial false (some .purchaseMoney) = false := by decide

/-! ### Sale proceeds, § 41.001(c) with Gov't Code § 311.014(c)

`plusMonths` works on a day's year, month and day. The two statements about
every sale date (`plusMonths_valid`, `period_ends_after_sale`) are made on that
arithmetic, Core's `Date.plusMonths`; Core's `plusMonths_eq` ties the two
together. -/

/-- Six months on without § 311.014(c)'s last-day rule: the same day number,
whether or not the month has it. Not a private copy of `Date.plusMonths` but
the reading § 311.014(c) displaces. -/
def plusMonthsNaive (t : Date) (k : Nat) : Date :=
  { t.plusMonths k with day := t.day }

/-- The period § 311.014(c) computes always ends on a real date, in no earlier year. -/
theorem plusMonths_valid (t : Date) (k : Nat) (ht : t.valid = true) :
    (t.plusMonths k).valid = true ∧ t.year ≤ (t.plusMonths k).year := by
  refine ⟨Date.plusMonths_valid k ((Date.valid_iff t).mp ht).2.2.1, ?_⟩
  simp only [Date.plusMonths, Date.monthIndex]; omega

/-- The protection always outlasts the day of sale. -/
theorem period_ends_after_sale (t : Date) (ht : t.valid = true) : t < t.plusMonths 6 := by
  rw [Date.valid_iff] at ht
  rw [Date.lt_def]
  simp only [Date.plusMonths, Date.monthIndex]
  omega

/-- **§ 41.001(c) alone does not say when six months after August 31 ends**:
the same day six months later, "February 31", is not a date. § 311.014(c)
resolves it (the last day of February), so this is a rule of construction at
work, not a gap. -/
theorem naive_six_months_is_not_a_date :
    (plusMonthsNaive ⟨2025, 8, 31⟩ 6).valid = false ∧
    Date.plusMonths ⟨2025, 8, 31⟩ 6 = ⟨2026, 2, 28⟩ ∧
    plusMonths (date 2025 8 31) 6 = date 2026 2 28 := by decide

-- Across a year end: sold November 15, 2025, protected through May 15, 2026 but not May 16.
example : s41001c (date 2025 11 15) (date 2026 5 15) = true ∧
    s41001c (date 2025 11 15) (date 2026 5 16) = false := by decide
-- Sold August 31, 2025: the six months end February 28, 2026, and cover the day of sale.
example : s41001c (date 2025 8 31) (date 2025 8 31) = true ∧
    s41001c (date 2025 8 31) (date 2026 2 28) = true ∧
    s41001c (date 2025 8 31) (date 2026 3 1) = false := by decide
-- February 28, 2026 is a Saturday, so under § 311.014(b) the protection runs through
-- Monday, March 2, and through Tuesday the 3rd if the Monday is a legal holiday.
example : s41001cOn noHolidays (date 2025 8 31) (date 2026 3 1) = true ∧
    s41001cOn noHolidays (date 2025 8 31) (date 2026 3 2) = true ∧
    s41001cOn noHolidays (date 2025 8 31) (date 2026 3 3) = false ∧
    s41001cOn (· == date 2026 3 2) (date 2025 8 31) (date 2026 3 3) = true := by decide

/-- § 311.014(b) only lengthens the protection. -/
theorem s41001c_le_on (holiday : Holidays) (sale t : Day) (h : s41001c sale t = true) :
    s41001cOn holiday sale t = true := by
  simp only [s41001c, s41001cOn, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1, Nat.le_trans h.2 (LawCore.Day.le_rollPast _ _ _)⟩

/-! ### Renting and abandonment, § 41.003, § 41.004 -/

/-- § 41.003 and § 51 give the same answer on temporary renting, and both are
silent once another homestead has been acquired. Not modelled: § 41.003 asks
whether "the homestead claimant" has acquired another homestead, § 51 whether
one "has been acquired" (passive, no actor named), and § 51 says "any temporary
renting"; the input here is one Bool for both. -/
theorem renting_statute_matches_constitution (acq : Bool) : s41003 acq = s51Renting acq := by
  cases acq <;> decide

/-- § 41.004: a married claimant cannot abandon without the spouse's consent;
the section does not restrict an unmarried one. -/
example : notBarredBy41004 true false = false ∧ notBarredBy41004 false false = true := by decide

namespace CaseLaw

/-- `Home.notOtherwiseEntitled` and `s41002a` (ignored for a family). -/
def notOtherwiseEntitledScope : OpenQuestion where
  sections := [(.PR, "41.002"), (.PR, "41.005")]
  question := "In § 41.002(a), does 'not otherwise entitled to a homestead' qualify only \
    'a single, adult person', or also 'a family'?"
  assumed := "Only a single adult, as (b)(2) and § 41.005(b), (c)(2) place it \
    (`s41002a` gives a family 10 acres regardless)."

/-- `s41002c2`, `s41002c`, `statuteLimit` and the theorems built on them. -/
def municipalProvisionScope : OpenQuestion where
  sections := [(.PR, "41.002")]
  question := "In § 41.002(c)(2), does 'provided by a municipality or under contract to a \
    municipality' qualify only the services listed in (A)-(E), or also police and fire protection?"
  assumed := "Only (A)-(E); police and fire protection may come from any provider (`s41002c2`)."

/-- `statuteLimit`, `third_service_flips`. -/
def urbanTestExclusive : OpenQuestion where
  sections := [(.PR, "41.002")]
  question := "Is § 41.002(c) ('considered to be urban if') the whole test, so that a homestead \
    failing (c)(1) or (c)(2) is used for the purposes of a rural home under (b)?"
  assumed := "Yes: `statuteLimit` reads (c) as 'if and only if', taking rural use whenever (c) fails."

/-- `s41001aBurial`. -/
def burialLotNotHomestead : OpenQuestion where
  sections := [(.PR, "41.001")]
  question := "Under § 41.001(a), can any creditor reach a burial lot that is not homestead \
    property, given that the exception names only 'encumbrances properly fixed on homestead property'?"
  assumed := "No: such a lot is exempt from every creditor's claim (`s41001aBurial false _ = false`)."

/-- `s41001c`. -/
def proceedsPeriodBounds : OpenQuestion where
  sections := [(.PR, "41.001"), (.GV, "311.014")]
  question := "Does § 41.001(c)'s protection 'for six months after the date of sale' cover the \
    date of sale itself and the last day of the six-month period computed under § 311.014(c)?"
  assumed := "Both, inclusive: protected from the date of sale through the period's last day (`s41001c`)."

/-- `s41001cOn`. -/
def proceedsPeriodWeekend : OpenQuestion where
  sections := [(.PR, "41.001"), (.PR, "1.002"), (.GV, "311.014")]
  question := "When the last of the six months of § 41.001(c) is a Saturday, Sunday or legal \
    holiday, does Gov't Code § 311.014(b) extend the protection of sale proceeds to the next day \
    that is not?"
  assumed := "Yes: (b) speaks of 'any period' (`s41001cOn`; `s41001c` is the period before it)."

/-- `s50a5B`. -/
def repairWithoutApplication : OpenQuestion where
  sections := [(.CN, "16.50")]
  question := "Under art. XVI, § 50(a)(5)(B), may a contract to repair or renovate a homestead \
    be executed at once when the owner makes no written application for an extension of credit?"
  assumed := "Yes: with no application there is no fifth day to wait for (`s50a5B`)."

/-- `s41001b (.repair _)`, and the day a caller gives as `executed` in
`.improvements`. -/
def repairLaterSignature : OpenQuestion where
  sections := [(.PR, "53.254")]
  question := "Under § 53.254(b)-(c), is a married owner's improvement or repair contract 'executed before the \
    material is furnished or the labor is performed' when one spouse signs before that day and the \
    other after it?"
  assumed := "No: it is executed when the last required signature is on it (`s41001b`; for \
    `.improvements`, the caller gives that day)."

/-- `properlyFixed (.manufacturedHome _)`. -/
def manufacturedHomeConversion : OpenQuestion where
  sections := [(.PR, "41.001"), (.CN, "16.50")]
  question := "May a lien for the conversion and refinance of a manufactured home under art. XVI, \
    § 50(a)(8) be enforced against a homestead although Property Code § 41.001(b) does not list it?"
  assumed := "Yes: § 50(a)(8) excepts it from the protection from forced sale (`properlyFixed`)."

/-- `s41001a`'s `timing` (`Timing.attachedBeforeHomestead`). -/
def priorEncumbrance : OpenQuestion where
  sections := [(.PR, "41.001"), (.CN, "16.50")]
  question := "Does the homestead exemption of § 41.001(a), which excepts 'encumbrances \
    properly fixed on homestead property', reach a lien that had attached before the property \
    became homestead?"
  assumed := "No: such a lien may be enforced whether or not § 41.001(b) lists what it secures \
    (`s41001a` with a `Timing` whose lien attached first)."

def priorEncumbrance_ruling : Ruling priorEncumbrance where
  citation := "Inwood North Homeowners' Ass'n v. Harris, 736 S.W.2d 632, 635 (Tex. 1987)"
  opinion := 1621057
  court := .highest
  words := "when the property has not become a homestead at the execution of the mortgage, \
    deed of trust or other lien, the homestead protections have no application even if the \
    property later becomes a homestead"
  holding := "A lien that attached before the property became homestead is not defeated by the \
    homestead claim; the assessment lien of a declaration recorded before the owners took title \
    could be foreclosed."
  changed := true
  currency := "The dissent quotes § 41.001(a) (Supp. 1987) with the same exception, 'except for \
    encumbrances properly fixed on homestead property', and today's Const. art. XVI, § 50(c) \
    still speaks of a lien 'on the homestead'. § 41.001 was amended in 1993, 1995, 1997 and 2001; \
    those amending texts were not compared. Property Code § 209.009 (added 2001) separately bars \
    some association foreclosures."

theorem notOtherwiseEntitledScope_settled : Settled notOtherwiseEntitledScope := sorry
theorem municipalProvisionScope_settled : Settled municipalProvisionScope := sorry
theorem urbanTestExclusive_settled : Settled urbanTestExclusive := sorry
theorem burialLotNotHomestead_settled : Settled burialLotNotHomestead := sorry
theorem proceedsPeriodBounds_settled : Settled proceedsPeriodBounds := sorry

def proceedsPeriodWeekend_statute : StatuteAnswer proceedsPeriodWeekend where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Prop. Code §§ 1.002, 41.001(c)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day"
  holding := "Prop. Code § 1.002 applies ch. 311 to the code, and the six months of § 41.001(c) is a \
    period with a last day. (b) says 'any period' and nothing in § 41.001 displaces it, so the \
    protection runs through the next day that is not a weekend or holiday."
  changed := false

theorem repairWithoutApplication_settled : Settled repairWithoutApplication := sorry
theorem repairLaterSignature_settled : Settled repairLaterSignature := sorry

def manufacturedHomeConversion_statute : StatuteAnswer manufacturedHomeConversion where
  citation := "Tex. Const. art. XVI, § 50(a)(8)"
  code := .CN
  sect := "16.50"
  words := "the conversion and refinance of a personal property lien secured by a manufactured home to \
    a lien on real property"
  holding := "§ 50(a) protects the homestead from forced sale for all debts 'except for' the listed \
    ones, including this one. Prop. Code § 41.001(a) excepts encumbrances 'properly fixed', \
    and (b) says they 'may' be fixed for the listed purposes, not only for those, so it does \
    not bar the constitutional lien."
  changed := false

end CaseLaw

end TxLaw.Rules.PR.HomesteadSize
