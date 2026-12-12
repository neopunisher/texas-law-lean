# Cornet v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1067-10
- Decided: 25 January 2012
- CourtListener cluster: 2947188
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Appellant was charged with three counts of aggravated sexual assault of his
eight-year-old step-daughter: digital penetration of her genitals (Count I),
digital penetration of her anus (Count II, directed acquittal), and oral
contact with her anus (Count III). His written statement said that he examined
her with his fingers to see whether there was physical evidence of sexual
contact or injury, and suggested that wet fingers may have been taken for
licking. He is not a medical professional. The trial court refused a
medical-care instruction on the view that the defense is for licensed
professionals. A forensic interview took place in June 2006.

## What the court held

Reversed the court of appeals on Count I and remanded for a harm analysis. The
defense does not depend on the actor's occupation (Part II.A.i, the opinion of
the Court). A "mere" inspection may raise it (Part II.A.ii, a plurality of
four), it is a confession-and-avoidance defense, and the evidence here
essentially admitted penetration.

> "it is the nature of the “conduct,” not the occupation of the actor, that
> characterizes the availability of the defense."

Results checked:

1. On the appellant's evidence, the defense answers the Count I charge although
   he is a layperson.
2. The actor's being a health care provider would change nothing.
3. Without the defense the conduct is first-degree aggravated sexual assault.
4. Rejected (trial court): a layperson cannot have the defense.

## Formalization notes

- Governing date: the date of the examination is not given; it came before the
  June 2006 interview, so 1 January 2006 is used.
- `medicalCare := true` and `genitalContactDuringCare := false` are the
  appellant's evidence taken as true, as the right to an instruction requires.
  He denied licking; the jury's verdict on Count III was not the measure of
  whether the evidence raised the defense on Count I.
- That a mere inspection is "medical care" is written into the field's docstring
  (from this case), so this case does not test that point. What it tests is that
  the block's defense does not turn on `role` and reaches § 22.021 through
  § 22.021(d).
- The block's header says *Cornet* holds that the defense reaches a mere
  inspection. In the opinion that part (II.A.ii) is joined by four judges, not
  a majority: only Part II.A.i is for the Court. A citation point, not an error
  in what the block computes.
- `kin := .step` (step-daughter). `monthsActorOlder := 240` records an adult
  step-father; neither is read by the § 22.021 claims.
- Confession and avoidance and the harm remand are not modelled.
