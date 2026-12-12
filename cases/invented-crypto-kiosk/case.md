# Invented example: a cryptocurrency kiosk

**Invented facts.** The legal position tested is the Texas Department of
Banking's published one, an agency position and not a holding. No kiosk statute
is in the corpus: two bills were filed in the 89th Legislature and neither was
enacted.

- Testimony of Commissioner Cooper, Senate Business and Commerce Committee,
  24 June 2026: https://www.dob.texas.gov/sites/default/files/files/news/Testimony/2026/06-24-26t.pdf
- Testimony of Deputy Commissioner Saucillo, House Committee on Homeland
  Security, Public Safety & Veterans' Affairs, 30 July 2026:
  https://www.dob.texas.gov/sites/default/files/files/news/Testimony/2026/07-30-26t.pdf
- Block: `TxLaw.Rules.FI.MoneyServices`

"The Department does not regulate two party transactions involving the exchange
of fiat currency for non-stablecoin virtual currency." (24 June 2026)

## Facts as told

A kiosk in a Texas convenience store takes cash from a customer standing at it
and charges a markup. Four versions: (a) it sends bitcoin from the operator's own
stock to the customer's wallet; (b) it forwards the cash to a separate exchange,
which buys the bitcoin; (c) it sends a fully backed, redeemable dollar
stablecoin; (d) version (a) run by a money transmission licensee.

## Results checked

(a) no license; (b) license; (c) license; (d) nothing unlicensed. None is
currency exchange.

## Plain-words duties

An operator of a Texas kiosk needs a money transmission license if the kiosk
sells a redeemable stablecoin or passes the customer's cash to a third party;
a plain sale of bitcoin from the operator's own stock does not, on the
Department's view. If licensed, the duties in
`cases/invented-crypto-exchanges/case.md` apply, including receipts and refunds.
Not checked: federal law (out of scope), city ordinances, consumer-fraud rules,
and police seizure of cash from kiosks.

## Formalization notes

- The customer is present in person in Texas (§ 152.003(16)(A)).
- (b) is recorded as `passesOn`: the money goes to a third party for the
  customer.

Not legal advice.
