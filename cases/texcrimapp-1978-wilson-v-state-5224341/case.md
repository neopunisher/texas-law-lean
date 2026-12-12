# Wilson v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 8 March 1978
- CourtListener cluster: 5224341
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

On 20 June 1974 Wilson pleaded guilty to unauthorized use of a motor vehicle (a
felony), was sentenced to four years the same day, gave no notice of appeal and
went to the Department of Corrections; the conviction became final. In 1975 the
trial judge, having learned that his appointed lawyer had never been licensed,
appointed new counsel and on 28 October 1975 granted a new trial. Wilson was
re-indicted, tried and assessed ten years. No art. 11.07 application had been
filed.

## What the court held

After a felony conviction is final only the Court of Criminal Appeals can set it
aside; the procedure of art. 11.07 is exclusive. The new trial and the dismissal
of the first indictment were void, and so was the second prosecution while the
first conviction stood. The proper course was habeas corpus under art. 11.07.

> "the trial court is without authority to grant a new trial in a felony case
> after a conviction becomes final as only the Court of Criminal Appeals has
> such authority"

Results checked:

1. The route for this judgment is art. 11.07.
2. The convicting court could not grant relief.
3. The Court of Criminal Appeals could.
4. Rejected: the trial court's view that it could grant the new trial.

## Formalization notes

- `appealOpen := false`: sentence on 20 June 1974, time for a new trial waived,
  no notice of appeal.
- `mayGrantRelief` is asked of the convicting court's grant of a new trial on its
  own motion or an oral request, which is relief from a final conviction.
- The report marks the claims stale because these functions take no day. The
  exclusivity words the court quoted are those of the 1967 amendment, and the
  result is the same under today's text.
