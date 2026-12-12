# Giesberg v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 30 September 1998 (984 S.W.2d 245)
- CourtListener cluster: 2387432
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Giesberg was convicted of murdering his sister's husband on 12 July 1990. He
offered evidence that he was drinking with friends at a bar that evening and
requested a jury instruction on alibi. The trial court refused it.

## What the court decided

Affirmed. He was not entitled to a separate alibi instruction: alibi only
negates an element, the Legislature has not made it a defense, and the
instruction would comment on the weight of the evidence (art. 36.14).

> "This Court concludes appellant was not entitled to an instruction on his defensive issue of alibi."

## Formalization notes

- `subject := .defensiveIssue`: the opinion calls it "the defensive issue of
  alibi", and no other `Subject` fits.
- `requested := true`, `raisedByEvidence := true`: the question granted was
  refusal of the instruction after the evidence raised it.
- The court's two reasons (not a statutory defense; a comment on the evidence)
  are not put into any fact field.
- Trial date: not stated.
- The checker reports this failing claim as *stale* (`isError` takes no date;
  art. 37.07 was amended after the offense), so it is not in the failure count
  of `report.json`. Those amendments concern punishment. The art. 36.14 words
  the court applied are the current ones, so the failure is real.

Not legal advice.

## Analysis

**The claim fails: a finding against the block.** `isError` makes every
requested defensive issue that the evidence raises error to leave out. Giesberg
holds that a defensive theory which only negates an element (alibi; also good
faith purchase, *Sanders*) gets no instruction even when requested and raised,
and that giving one would break art. 36.14's words "not expressing any opinion
as to the weight of the evidence". The block has no way to say this: `Subject`
does not separate statutory defenses from negating theories, and `isError` does
not consult `s3614_forbidden`.

## Update: block revised

`Subject` now has `negatingTheory` (alibi), which is not error to leave out. The formalization uses it, so the analysis above of a failing claim no longer applies.
