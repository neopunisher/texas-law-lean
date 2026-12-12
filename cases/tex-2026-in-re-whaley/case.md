# In re Whaley

- Court: Supreme Court of Texas (original proceeding, mandamus; per curiam)
- Docket: 26-0025
- Date: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/260025pc.txt`

## Facts

On 2 August 2022 Dr. Whaley replaced Lilia Zuniga's right hip, fractured her
femur (repaired and disclosed), and missed a fracture of the greater
trochanter. He did not review that day's x-ray himself, missed the fracture on
later films, and found it on a CT scan in January 2023. She declined further
surgery and sued for negligence. Her expert testified that a prudent surgeon
would have recommended surgery on 10 August. Two defense surgeons testified that
Dr. Whaley met the standard of care and that not operating was proper; one said
there is no consensus and that the fracture had healed. Dr. Whaley accepted
responsibility as "captain of the ship" and said he would have discussed surgery
had he seen the fracture, while also testifying there is no consensus. The jury
answered 10-2 that his negligence, if any, did not proximately cause injury. The
trial court granted a new trial: the verdict ignored undisputed facts and was
against the great weight of the evidence. The court of appeals denied mandamus.

## What the Court held

Mandamus conditionally granted: withdraw the new-trial order and render judgment
on the verdict. The evidence the trial court called undisputed was hotly
disputed, so it substituted its view for the jury's. The testimony it relied on
was mischaracterized: a general acceptance of responsibility, an offer of
surgery as an option and a note that the fracture had not healed are not
admissions of breach or cause. Facial validity of the order was assumed.

## Formalization notes

- Precedent module: `NewTrial` (Columbia, Rudolph, Golden Eagle, Bustamante),
  with `Mandamus`.
- The computation: an element is "undisputed" only if nothing probative
  controverts it; a "no" answer is rational unless every element is undisputed;
  the order's reason, which rests on the evidence being undisputed, has record
  support only if it is.
- Pure judgment, not computed: whether each statement of Dr. Whaley or the
  experts was an admission. The Court's characterization enters as
  `controverting := true` on breach and causation, which the defense experts
  supply in any event.
- Great-weight review is wider than "undisputed or not": a verdict can be
  against the great weight of disputed evidence. The model is adequate here
  because the order's stated reasons rest on the evidence being undisputed and
  conclusive; it should not be read as a test for factual sufficiency generally.
- Foreseeability and duty are entered as undisputed; the opinion does not
  discuss a dispute about them.

## Doubts

- Footnote 3 gives the fragment's displacement as 2.5 centimeters on the
  2 August 2022 x-ray, 12.7 millimeters in January 2023 and 13 millimeters in
  June 2023, a fall that sits oddly with testimony that the fragment "had
  moved". The opinion does not explain it.
- The jury was asked only about proximate cause of injury by negligence; the
  opinion also calls it "the negligence question".
