# In re Simon Property Group

- Court: Supreme Court of Texas (original proceeding, mandamus); Justice
  Hawkins. Concurrences by Justice Lehrmann and by Justice Bland (joined by
  Justices Lehrmann and Busby), neither joining Part III.A.2
- Docket: 26-0023
- Date: 4 December 2026
- Opinions: `data/raw/scotx/2026-12-04/txt/260023.txt`, `260023c1.txt`,
  `260023c2.txt`

## Facts

On 6 May 2023 a gunman left his running car at the Allen Premium Outlets and
opened fire, killing eight and wounding seven in under five minutes. Relators
own and operate the Outlets; they had an unarmed guard (who was killed),
security managers and remote video monitoring from Indianapolis. The petition
pleads shootings at malls in other states and other shootings in El Paso,
Midland and Uvalde;
3,066 police calls from 2020 to 2023; a "shooting" call to the fire department
about a week before; unspecified crimes including violence and burglaries; and
active-shooter drills. Claims: negligence, gross negligence, premises
liability, negligent hiring, training and supervision, and negligent
undertaking. The trial court denied the Rule 91a motion and the court of appeals
denied mandamus.

## What the Court held

> "General awareness that horrific violence can occur anywhere does not amount
> to legal foreseeability that it will occur here."

Fair notice is not enough against Rule 91a. The shooting was not foreseeable,
and (III.A.2, six Justices) the risk was not unreasonable either. The
undertaking theory pleads no increased risk or reliance. Exemplary damages fall
with the claims (note 6). No adequate remedy by appeal; mandamus conditionally
granted.

Results checked: in `Case.lean`.

## Formalization notes

- Governing date: the shooting, 6 May 2023.
- Each pleaded incident is a `Prior`. For the calls and the unspecified crimes,
  "similar" follows the Court; for shootings elsewhere it is conceded to the
  plaintiffs, since the Court rejects them for where they happened. The
  petition's drills are not a prior incident and are left
  out. Recency, frequency and publicity are conceded to the plaintiffs because
  the result does not turn on them.
- "Not foreseeable" is computed: no listed item is at once an actual crime, on
  or near the property and similar.
- "Not unreasonable" is **not** computed. The weighing under *UDR* is one input,
  `riskOutweighsBurden := false`; the claim that there is no duty even if the
  shooting were foreseeable only shows that the input is necessary to the duty.
  The concurrences say deciding it at the Rule 91a stage is premature.
- Undertaking: that the petition's "increased the risk" and "reliance" are
  recitations is the Court's reading, entered as `Support.conclusion`; Rule 91a
  then does not credit them.
- Breach, causation and damages are taken as pleaded.
- That review now is worth its cost is the Court's judgment.
- Not modelled: the gravamen question the Court leaves open (note 5), and the
  concurrences' concern that the foreseeability test fits mass shootings badly.

## Doubts about the opinion

- It quotes *UDR* for the rule that property owners have no legal duty to
  protect against third parties' crimes without *UDR*'s opening "Generally"
  (the next paragraph does call it the "general no-duty rule" and states the
  exception).
- Bland's concurrence calls the respondent in 267 S.W.3d 9 "Garcia"; it is
  Gutierrez.
- It refers to "prior calls to Relators about the possibility of shootings";
  the pleading as recited describes calls to the Allen police and fire
  departments.

Not legal advice.
