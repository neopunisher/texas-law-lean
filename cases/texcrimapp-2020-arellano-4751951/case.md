# State v. Arellano

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0287-19
- Decided: 6 May 2020
- CourtListener cluster: 4751951
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

Arellano was arrested for driving while intoxicated. The arresting officer
submitted a sworn probable-cause affidavit to the on-duty magistrate for a
search warrant to draw blood. The magistrate signed the warrant in cursive;
the name appeared nowhere else on it, printed or typed, so art. 18.04(5)
(the name "in clearly legible handwriting or in typewritten form") was not met.
The blood was drawn under the warrant. The trial court suppressed it.

## What the court decided

The Thirteenth Court of Appeals held that the good-faith exception of art.
38.23(b) could not apply because the warrant was facially invalid. The Court of
Criminal Appeals vacated and remanded:

> "The court of appeals erred in holding that reliance on the statutory good-faith exception was automatically precluded based on an illegible magistrate’s signature"

It did not decide whether the exception is met on the whole record, or whether
the blood is admissible.

Results checked:

1. The illegible signature does not by itself defeat art. 38.23(b).
2. Rejected: the exception is automatically unavailable.

## Formalization notes

- `formalDefect := true` is the illegible signature (a defect of form, assumed
  by the court to violate art. 18.04(5)). It makes `validWarrant` false and is
  not among the things `s3823b` asks.
- The other elements of (b) (neutral magistrate, sworn affidavit, facts and a
  link to the target, no knowledge of a defect, no misled magistrate, scope)
  are left true. The sworn affidavit and the on-duty magistrate are in the
  opinion; probable cause and the officer's good faith were left to the court of
  appeals on remand. The claim is therefore only that the signature defect does
  not defeat (b) when those hold.
- The day of the blood draw is not given; 1 January 2017 stands in (art.
  38.23(b) has applied since 1987).
- Not modelled: art. 18.04(5) itself. The footnote's grade (Class A, one prior)
  is a recital and is not claimed.
