# Gaston v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 8 January 1969
- CourtListener cluster: 2404513
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (the batch's section, art.
  1.14, appears only in a footnote's cross-reference)

## Facts (from the opinion)

Assault with intent to rob; a jury gave 10 years. On 23 June 1967, in custody, a
magistrate gave Gaston the art. 15.17 warnings, and he then signed a written
confession before two witnesses. He conceded art. 38.22(a) was complied with,
and testified the officers made no promises, but said he thought confessing
would spare him the death penalty, and that he was held without bail. The trial
judge found the confession voluntary after a hearing without the jury and filed
written findings late. No evidence on voluntariness went to the jury, and no
instruction was requested.

## What the court decided

Affirmed. The confession was admissible; late findings did no harm; no
instruction on voluntariness was called for.

> "First, we note that no evidence raising the issue of voluntariness was offered before the jury"

## Formalization notes

- Governing date: the confession, 23 June 1967.
- `prompt := .expressQuestion`: the confession "was taken from" him in custody.
- `showsWarnings := true`: he conceded compliance with art. 38.22(a).
- No force, threat or promise (his own testimony on promises; none of force is
  claimed). His fear of the death penalty and the denial of bail have no field
  and were rejected by the court as unsupported.
- The §§ 6 and 7 functions read today's words and take no date.
- Late filing of findings and its harm are not modelled.

## Block change since the analysis above (December 2026)

From 1 January 1966 to 27 August 1967 the block now asks a written confession for
both the magistrate's warning and the taker's, as the 1965 art. 38.22 did.
Appellant conceded that article was complied with fully, so the taker's warnings
(silence, use against him at trial) are now entered. All claims hold.
