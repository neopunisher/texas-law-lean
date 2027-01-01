/-!
# Entities the law names but does not define: stubs with witnesses

Texas law constantly names things outside itself: "the federal government",
"the State of Louisiana", "any neighboring state", "the senate". This project
does not formalize Louisiana. Writing `sorry` for it would make the gap
invisible, so this module declares each such thing as a **stub**: a name, a
kind, the words the law prints for it, and a **witness**, the Wikipedia
article that says it exists and what it is.

A stub works like `sorry` in one way and not in another:

* **Like `sorry`:** the kernel takes the stub on trust. Nothing here proves
  that Louisiana exists or that the Texas Senate has 31 members.
* **Unlike `sorry`:** a stub asserts no proposition. It is data, so nothing
  false becomes provable, `#print axioms` never shows `sorryAx`, and every use of it is
  a visible reference to a named stub with a URL. `tools/entities.py check`
  asks Wikipedia whether each witness is one existing article (not missing,
  not a disambiguation page) and records the article it resolved to in
  `results/entities/witnesses.csv`.

What *is* proved here is structure over the stubs: the land borders of the
states, so "any neighboring state" has an exact meaning (`neighbors`), and
facts about that map that can be checked against an atlas
(`texas_neighbors`, `most_neighbors`, `borders_count`).

`tools/entities.py refs` lists every place the corpus names one of these
entities (`results/entities/refs.csv`): that is the reference tracking.
`TxLaw/Entities/Meanings.lean` says, with citations, what Texas law makes of
each stub. For what Texas law creates that is a definition; for what is outside
it (the United States, other states, Mexico) it is only a classification, and
the witness is still all that attests the rest.
-/

namespace TxLaw.Entities

/-- Where an outside thing is attested. The kernel cannot check it. -/
structure Witness where
  url : String
  deriving Repr, DecidableEq

/-- An English Wikipedia article, by its title as it appears in the URL. -/
def wiki (title : String) : Witness := ⟨"https://en.wikipedia.org/wiki/" ++ title⟩

inductive Kind where
  | federal | usState | district | country | foreignState
  | legislature | chamber | office | court | county | city
  deriving Repr, DecidableEq

/-- A thing the law names that this project does not formalize. -/
structure Stub where
  /-- Short and stable, e.g. `"LA"`, `"federal"`, `"tx-senate"`. -/
  id : String
  name : String
  kind : Kind
  witness : Witness
  /-- How the law prints it: what `tools/entities.py refs` searches for.
  Left empty where the name alone would match too much ("Washington"). -/
  aliases : List String := []
  deriving Repr

/-! ## The United States and its government -/

def federal : Stub :=
  { id := "federal", name := "Federal government of the United States", kind := .federal,
    witness := wiki "Federal_government_of_the_United_States",
    aliases := ["federal government", "government of the United States",
                "United States government", "federal agency", "federal law"] }

def congress : Stub :=
  { id := "us-congress", name := "United States Congress", kind := .legislature,
    witness := wiki "United_States_Congress",
    aliases := ["United States Congress", "Congress of the United States"] }

/-! ## The states -/

/-- The fifty states and the District of Columbia, by postal code. -/
inductive USState where
  | AL | AK | AZ | AR | CA | CO | CT | DE | FL | GA | HI | ID | IL | IN | IA | KS | KY
  | LA | ME | MD | MA | MI | MN | MS | MO | MT | NE | NV | NH | NJ | NM | NY | NC
  | ND | OH | OK | OR | PA | RI | SC | SD | TN | TX | UT | VT | VA | WA | WV | WI
  | WY | DC
  deriving Repr, DecidableEq

namespace USState

def all : List USState :=
  [AL, AK, AZ, AR, CA, CO, CT, DE, FL, GA, HI, ID, IL, IN, IA, KS, KY,
   LA, ME, MD, MA, MI, MN, MS, MO, MT, NE, NV, NH, NJ, NM, NY, NC,
   ND, OH, OK, OR, PA, RI, SC, SD, TN, TX, UT, VT, VA, WA, WV, WI, WY, DC]

def name : USState → String
  | AL => "Alabama" | AK => "Alaska" | AZ => "Arizona" | AR => "Arkansas"
  | CA => "California" | CO => "Colorado" | CT => "Connecticut" | DE => "Delaware"
  | FL => "Florida" | GA => "Georgia" | HI => "Hawaii" | ID => "Idaho"
  | IL => "Illinois" | IN => "Indiana" | IA => "Iowa" | KS => "Kansas"
  | KY => "Kentucky" | LA => "Louisiana" | ME => "Maine" | MD => "Maryland"
  | MA => "Massachusetts" | MI => "Michigan" | MN => "Minnesota" | MS => "Mississippi"
  | MO => "Missouri" | MT => "Montana" | NE => "Nebraska" | NV => "Nevada"
  | NH => "New Hampshire" | NJ => "New Jersey" | NM => "New Mexico" | NY => "New York"
  | NC => "North Carolina" | ND => "North Dakota" | OH => "Ohio" | OK => "Oklahoma"
  | OR => "Oregon" | PA => "Pennsylvania" | RI => "Rhode Island" | SC => "South Carolina"
  | SD => "South Dakota" | TN => "Tennessee" | TX => "Texas" | UT => "Utah"
  | VT => "Vermont" | VA => "Virginia" | WA => "Washington" | WV => "West Virginia"
  | WI => "Wisconsin" | WY => "Wyoming" | DC => "District of Columbia"

/-- The article title, where the plain name would land on another article
(the country of Georgia, the city of New York, George Washington). -/
def wikiTitle : USState → String
  | GA => "Georgia_(U.S._state)"
  | NY => "New_York_(state)"
  | WA => "Washington_(state)"
  | DC => "Washington,_D.C."
  | s => s.name.replace " " "_"

/-- Names that, alone, mean the state too rarely to search for. -/
def ambiguous : USState → Bool
  | GA | NY | WA | TX => true
  | _ => false

def stub (s : USState) : Stub :=
  { id := reprStr s |>.replace "TxLaw.Entities.USState." "",
    name := s.name, kind := if s == DC then .district else .usState,
    witness := wiki s.wikiTitle,
    aliases := if s.ambiguous then ["State of " ++ s.name]
               else [s.name, "State of " ++ s.name] }

end USState

open USState in
/-- Land borders between states (and the District), each pair once, as on a
map: 109 pairs. Sea borders (Alaska–Washington, California–Hawaii) are not
land borders and are left out. Checked against an independent list
(`ubikuity/List-of-neighboring-states-for-each-US-state`): the 109 agree, and
that list's only other two pairs are those sea borders. -/
def borders : List (USState × USState) :=
  [(AL, FL), (AL, GA), (AL, MS), (AL, TN),
   (AZ, CA), (AZ, CO), (AZ, NM), (AZ, NV), (AZ, UT),
   (AR, LA), (AR, MS), (AR, MO), (AR, OK), (AR, TN), (AR, TX),
   (CA, NV), (CA, OR),
   (CO, KS), (CO, NE), (CO, NM), (CO, OK), (CO, UT), (CO, WY),
   (CT, MA), (CT, NY), (CT, RI),
   (DE, MD), (DE, NJ), (DE, PA),
   (DC, MD), (DC, VA),
   (FL, GA),
   (GA, NC), (GA, SC), (GA, TN),
   (ID, MT), (ID, NV), (ID, OR), (ID, UT), (ID, WA), (ID, WY),
   (IL, IN), (IL, IA), (IL, KY), (IL, MO), (IL, WI),
   (IN, KY), (IN, MI), (IN, OH),
   (IA, MN), (IA, MO), (IA, NE), (IA, SD), (IA, WI),
   (KS, MO), (KS, NE), (KS, OK),
   (KY, MO), (KY, OH), (KY, TN), (KY, VA), (KY, WV),
   (LA, MS), (LA, TX),
   (ME, NH),
   (MD, PA), (MD, VA), (MD, WV),
   (MA, NH), (MA, NY), (MA, RI), (MA, VT),
   (MI, OH), (MI, WI),
   (MN, ND), (MN, SD), (MN, WI),
   (MS, TN),
   (MO, NE), (MO, OK), (MO, TN),
   (MT, ND), (MT, SD), (MT, WY),
   (NE, SD), (NE, WY),
   (NV, OR), (NV, UT),
   (NH, VT),
   (NJ, NY), (NJ, PA),
   (NM, OK), (NM, TX), (NM, UT),
   (NY, PA), (NY, VT),
   (NC, SC), (NC, TN), (NC, VA),
   (ND, SD),
   (OH, PA), (OH, WV),
   (OK, TX),
   (OR, WA),
   (PA, WV),
   (SD, WY),
   (TN, VA),
   (UT, WY),
   (VA, WV)]

open USState in
/-- The two pairs that meet only at the Four Corners point. They are in
`borders`; a statute that means "shares a boundary line" would exclude them,
and this list says which they are. -/
def cornerOnly : List (USState × USState) := [(AZ, CO), (NM, UT)]

/-- The states (and the District) whose land touches `s`. "Any neighboring
state" of Texas means a member of `neighbors .TX`. -/
def neighbors (s : USState) : List USState :=
  borders.filterMap fun (a, b) => if a == s then some b else if b == s then some a else none

def Neighboring (a b : USState) : Prop := b ∈ neighbors a

instance (a b : USState) : Decidable (Neighboring a b) :=
  inferInstanceAs (Decidable (b ∈ neighbors a))

/-! ### Checks on the map -/

/-- No pair is listed twice, in either order, and no state borders itself. -/
def bordersWellFormed : Bool :=
  borders.all (fun (a, b) => a != b) &&
  (borders.map fun (a, b) => if USState.all.idxOf a ≤ USState.all.idxOf b then (a, b) else (b, a)).Nodup

#guard bordersWellFormed

/-- Texas borders exactly New Mexico, Oklahoma, Arkansas and Louisiana. -/
theorem texas_neighbors (s : USState) :
    Neighboring .TX s ↔ s ∈ [USState.NM, .OK, .AR, .LA] := by
  cases s <;> decide

/-- Bordering is symmetric. -/
theorem neighboring_symm (a b : USState) : Neighboring a b ↔ Neighboring b a := by
  cases a <;> cases b <;> decide

/-- 109 land-border pairs. -/
theorem borders_count : borders.length = 109 := by decide

/-- Missouri and Tennessee each border eight states, and none borders more. -/
theorem most_neighbors :
    (neighbors .MO).length = 8 ∧ (neighbors .TN).length = 8 ∧
    USState.all.all (fun s => (neighbors s).length ≤ 8) := by decide

/-- Alaska and Hawaii border no state. Maine borders one. -/
theorem island_states :
    neighbors .AK = [] ∧ neighbors .HI = [] ∧ neighbors .ME = [.NH] := by decide

/-! ## Mexico -/

def mexico : Stub :=
  { id := "MX", name := "Mexico", kind := .country, witness := wiki "Mexico",
    aliases := ["Mexico", "United Mexican States"] }

/-- The four Mexican states on Texas's border, west to east. Texas law often
says "state" for a U.S. state only; where it reaches these, the stub says so. -/
def texasMexicanBorder : List Stub :=
  [{ id := "MX-CHH", name := "Chihuahua", kind := .foreignState, witness := wiki "Chihuahua_(state)",
     aliases := ["State of Chihuahua"] },
   { id := "MX-COA", name := "Coahuila", kind := .foreignState, witness := wiki "Coahuila",
     aliases := ["Coahuila"] },
   { id := "MX-NLE", name := "Nuevo León", kind := .foreignState, witness := wiki "Nuevo_León",
     aliases := ["Nuevo León", "Nuevo Leon"] },
   { id := "MX-TAM", name := "Tamaulipas", kind := .foreignState, witness := wiki "Tamaulipas",
     aliases := ["Tamaulipas"] }]

/-! ## Texas's own government and the local governments here -/

def texasBodies : List Stub :=
  [{ id := "tx-legislature", name := "Texas Legislature", kind := .legislature,
     witness := wiki "Texas_Legislature", aliases := ["legislature of this state", "Texas Legislature"] },
   { id := "tx-senate", name := "Texas Senate", kind := .chamber, witness := wiki "Texas_Senate",
     aliases := ["Texas Senate", "the senate"] },
   { id := "tx-house", name := "Texas House of Representatives", kind := .chamber,
     witness := wiki "Texas_House_of_Representatives",
     aliases := ["Texas House of Representatives", "house of representatives"] },
   { id := "tx-governor", name := "Governor of Texas", kind := .office, witness := wiki "Governor_of_Texas",
     aliases := ["the governor"] },
   { id := "tx-supreme", name := "Supreme Court of Texas", kind := .court,
     witness := wiki "Supreme_Court_of_Texas", aliases := ["supreme court", "Supreme Court of Texas"] },
   { id := "tx-cca", name := "Texas Court of Criminal Appeals", kind := .court,
     witness := wiki "Texas_Court_of_Criminal_Appeals", aliases := ["court of criminal appeals"] },
   { id := "harris", name := "Harris County, Texas", kind := .county, witness := wiki "Harris_County,_Texas",
     aliases := ["Harris County"] },
   { id := "houston", name := "Houston", kind := .city, witness := wiki "Houston",
     aliases := ["City of Houston"] }]

/-- Every stub. -/
def stubs : List Stub :=
  [federal, congress] ++ USState.all.map USState.stub ++ [mexico] ++ texasMexicanBorder ++ texasBodies

-- Ids are unique and every witness is an English Wikipedia article.
#guard (stubs.map (·.id)).Nodup
#guard stubs.all fun s => s.witness.url.startsWith "https://en.wikipedia.org/wiki/"

/-- What a reference to "any neighboring state" of Texas resolves to. -/
def neighborStubsOfTexas : List Stub := (neighbors .TX).map USState.stub

#guard neighborStubsOfTexas.map (·.name) == ["Arkansas", "Louisiana", "New Mexico", "Oklahoma"]

end TxLaw.Entities
