# Ferreira v. Butler

- Court: Supreme Court of Texas (Hecht, C.J.)
- Docket: 17-0901
- Decided: 12 April 2019
- CourtListener cluster: 4609921
- Block: `TxLaw.Rules.ES.WillFormalitiesAndProbateDeadline`

## Facts (from the opinion)

Patricia Hill died in 2006, leaving her estate to her husband, Norman
Ferreira. Norman never probated her will and died in 2015. Linda, the executor
of his estate, found the will and offered it as a muniment of title, nine
years after Patricia's death and a month after finding it. Patricia's children
contested under § 256.003(a). No proof was offered that Norman was not in
default.

## What the court decided

As pleaded (executor of Norman's estate) Linda stands in Norman's shoes, so
the default inquiry is Norman's, and there is no proof he was not in default:
she is barred in that capacity. The court overruled *Faris v. Faris*: an
applicant in her individual capacity is judged only on her own conduct. It
vacated the judgments and remanded so she could replead.

> "when an applicant seeks late-probate of a will in her
> individual capacity, only the applicant’s conduct is relevant"

Results checked:

1. The application, as executor of Norman's estate, may not be admitted
   (§ 256.003(a)).

Not checked: whether Linda, repleading individually, was not in default (left
to the trial court).

## Formalization notes

- Governing date: the application, 2015.
- Exact dates are not stated. Death is put on 31 December 2006 and filing on
  1 January 2015, the closest together they can be; any other dates in those
  years give the same result. `admitted` is set to the filing date (the will
  was never admitted).
- `notInDefaultShown := false` is the court's "undisputed" point that there is
  no proof Norman was not in default. **Whose default counts** (the estate's,
  for an executor; the applicant's own, individually) is the legal question of
  the case, and the block does not model capacity: the reader chooses it in
  that field. The claim therefore tests the four-year bar and its exceptions,
  not the holding on capacity.
- The claim is reported *stale*: § 256.003 was amended effective September 2015
  and 2017. The court quoted and applied the current wording of § 256.003(a),
  which the block models.
