# Doty v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 3
- Docket: 56429
- Decided: 27 June 1979 (585 S.W.2d 726)
- CourtListener cluster: 2391338
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§ 15.01)

## Facts (from the opinion)

Doty was convicted of attempted capital murder (28 years). The indictment
alleged that he was employing Bobby L. Curtis to shoot Linda Faye Doty by
offering $1,500 "paid and promised to be paid". Curtis was an undercover
officer. The officer testified that Doty gave him no money and no gun. The
State pointed to a photograph of the victim and addresses Doty provided.

## What the court decided

The indictment was sufficient: a contract of employment with consideration paid
is more than preparation, while a mere promise to pay in the future is not. The
evidence was not sufficient, because the act alleged was payment and no payment
was shown; the prosecution was ordered dismissed.

> "Once the employment "contract" is made and consideration passes, there is more than mere preparation."

## Formalization notes

- Governing date: the opinion does not give the offense date. 1 January 1976 is
  a stand-in; the results are the same for any day from 1 September 1975 (when
  the block starts grading attempts) to the opinion. If the offense was earlier,
  the block does not cover it.
- `alleged` uses `.hiredAndPaidKiller`; `proved` uses
  `.promisedFuturePaymentOnly`. Both patterns were written from this opinion and
  *Hobbs*, so this is a regression check.
- The court did **not** hold that handing over a photograph and addresses is
  mere preparation. It held the State to the act it had alleged (variance),
  which no block models. `proved` therefore contains only what remained of the
  allegation, the promise.
- The killer being an officer does not matter: completion was apparently
  possible to Doty.
- Not modelled: the sufficiency of an indictment as pleading; the claim on the
  allegation checks only that the alleged act is an attempt.
