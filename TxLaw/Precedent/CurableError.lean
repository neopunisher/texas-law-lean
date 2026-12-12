import TxLaw.Authority

/-!
# Curable and incurable statements before a jury

* *Dennis v. Hulse*, 362 S.W.2d 308 (Tex. 1962): after a mention of insurance
  the court may declare a mistrial or instruct the jury to disregard it; the
  mention is not incurable as such.
* *Living Centers of Texas, Inc. v. Penalver*, 256 S.W.3d 678 (Tex. 2008):
  argument is incurable when no instruction or retraction could remove its
  effect.
* *In re Rudolph Automotive, LLC*, 674 S.W.3d 289, 310-12 (Tex. 2023): jurors are
  presumed to follow curative instructions absent a compelling rebuttal (its
  node is in `TxLaw.Precedent.NewTrial`).

Whether a statement is extreme is the court's judgment, an input.
-/

namespace TxLaw.Precedent.CurableError

open TxLaw.Authority

def dennis : Node :=
  { key := "362_SW2d_308", kind := .precedent
    cite := "Dennis v. Hulse, 362 S.W.2d 308, 309 (Tex. 1962)"
    supplies := "A mention of insurance is not incurable as such: the court may instruct the jury to disregard it."
    source := "data/raw/scotx/precedents/362_SW2d_308.txt"
    words := "the court may either order a mistrial or instruct the jury not to consider the improper statement" }

def penalver : Node :=
  { key := "256_SW3d_678", kind := .precedent
    cite := "Living Ctrs. of Tex., Inc. v. Penalver, 256 S.W.3d 678, 680-82 (Tex. 2008) (per curiam)"
    supplies := "Argument is incurable only if its nature, degree and extent are such that no instruction or retraction could remove its effects."
    source := "data/raw/scotx/precedents/256_SW3d_678.txt"
    words := "argument by its nature, degree, and extent constituted such error that an instruction from the court or retraction of the argument could not remove its effects."
    alsoRelies := ["Tex. Emps.' Ins. Ass'n v. Haywood, 266 S.W.2d 856 (Tex. 1954)",
      "Standard Fire Ins. Co. v. Reese, 584 S.W.2d 835 (Tex. 1979)"] }

/-- An improper statement made in front of the jury. -/
structure Statement where
  /-- It mentions liability insurance. -/
  mentionsInsurance : Bool := false
  /-- Highly prejudicial and extreme, striking at the heart of the jury system:
  calling a party a Nazi, a racist or a terrorist. -/
  extreme : Bool := false
  /-- A compelling showing that this jury would not follow an instruction. -/
  compellingRebuttal : Bool := false

/-- Whether an instruction to disregard can cure it. -/
def curable (s : Statement) : Bool := !s.extreme && !s.compellingRebuttal

/-- Whether only a mistrial would do. -/
def mistrialRequired (s : Statement) : Bool := !curable s

/-- The subject of insurance makes no difference to whether an instruction
cures. -/
theorem insurance_is_not_special (a b e r : Bool) :
    curable ⟨a, e, r⟩ = curable ⟨b, e, r⟩ := rfl

/-- A finding that a statement forced a mistrial: a legal error when an
instruction would have cured it. -/
def forcedMistrialIsError (s : Statement) : Bool := curable s

end TxLaw.Precedent.CurableError
