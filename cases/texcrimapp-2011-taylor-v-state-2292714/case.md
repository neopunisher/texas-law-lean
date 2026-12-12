# Taylor v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 9 March 2011
- CourtListener cluster: 2292714
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Taylor was convicted of three aggravated sexual assaults (seventy years and a
$10,000 fine each). The earliest date in the indictments was "on or about
September 01, 2002", when he was seventeen. Testimony described abuse that
began years before his seventeenth birthday (25 March 2002) and went on after
it. The charges had no instruction under Penal Code § 8.07(b) limiting the jury
to acts after that birthday. Defense counsel said she had no objections.

## What the court held

The court of appeals held the omission caused egregious harm. The Court of
Criminal Appeals agreed there was error and disagreed about harm, reversed and
remanded.

> "Section 8.07(b) is the law applicable to this case and therefore subject to
> sua sponte submission."

Results checked:

1. Leaving the § 8.07(b) instruction out was error although nobody asked.
2. The State's position that no request means no error is rejected.
3. With no objection, "some harm" is not enough; only egregious harm reverses.
4. Harm was for the court to weigh on the whole record.

## Formalization notes

- `subject := .ageLimit` names what the missing instruction is about (§ 8.07(b)).
  Whether that subject must be given unasked is the block's answer
  (`mustGiveUnasked`). The block's docstring cites *Taylor* for that list, so
  claims 1 and 2 test that the block records this holding; they are not an
  independent check on it.
- `raisedByEvidence := true`: there was testimony about acts before age 17.
- `complaint := none`: counsel said she had no objections.
- The trial date is not given (it was in or after 2006); 1 January 2006 stands
  in. `preserved` of no complaint is false on any date.
- Harm: the block does not weigh the *Almanza* factors. Claim 4 says only that
  nothing on the face of the record settles it. The finding of no egregious harm
  is not claimed.
- Governing date: 1 September 2002, the earliest offense date alleged.

Not legal advice.
