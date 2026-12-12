# In the matter of GPD Holdings LLC dba CoinFlip (Order No. 2026-001)

**This is a Texas Department of Banking consent order, not a court decision.**
The respondent agreed to it without admitting or denying the findings or any
violation. It is the agency's position on the facts it states.

- Agency: Banking Commissioner of Texas
- Signed: 24 February 2026
- Source: https://www.dob.texas.gov/sites/default/files/files/Laws-Regulations/orders/2026-001.pdf
- Blocks: `TxLaw.Rules.FI.MoneyServices`

## Facts as told (from the order's findings)

- CoinFlip operates virtual currency kiosks and a website where customers buy
  and sell virtual currency.
- On 19 July 2023 it had agreed to an earlier consent order (No. 2023-022:
  unlicensed money transmission through stablecoin transactions at kiosks,
  $31,600 penalty under former § 151.707).
- It applied for a chapter 152 license on 1 May 2024.
- An unlicensed affiliate, CF Preferred LLC, which merged with it on 25 October
  2024, sold stablecoin to Texas customers through an online "Order Desk" from
  13 February 2024 until October 2025, when the Department discovered the sales.

## What the Department concluded (results checked)

1. "The Department has concluded that Respondent conducted unlicensed money
   transmission by selling stablecoin" (finding c).
2. It was not licensed, not an authorized delegate, not excluded and had no
   exemption, so it violated § 152.101 (finding e).
3. A penalty of $40,839.75 under § 152.407 (paragraph 13). The claim checked is
   only that the amount is within the statutory maximum.

## Formalization notes

- Governing date: 13 February 2024, when the sales began. Chapter 152 was in
  force for the whole period.
- The order says "selling stablecoin". The file records what was received as a
  claim convertible into currency (the price) and what was sent back as
  stablecoin. The order does not say how buyers paid.
- The stablecoin is taken to be pegged, fully backed and redeemable
  (§ 152.003(19)). The order says so only by quoting the definition.
- Compensation (§ 152.101(b)) is assumed (a price spread); the order quotes the
  requirement and states no fee.
- `buyer` is a Texas address: the order speaks of "Texas customers".
- Penalty: the order does not say which ground of § 152.407(a) it used or count
  violations. The file takes the prior order as a pattern (a)(3) and counts one
  transaction plus the days from 13 February 2024 to 1 October 2025 (the exact
  day in October is not stated).
- No criminal claim: the order alleges nothing about knowledge.
- `boughtBitcoin` is a contrast from the Department's published position
  (memorandum 1037), not a finding in this order.
- Not modelled: the successor's liability after the merger; the license
  application; former chapter 151.

## Analysis

All claims hold. The result depends on the Department's reading that "money
transmission services" means a reciprocal promise to make money available later
or somewhere else (`qServices`): delivering stablecoin into a buyer's wallet is
taken to be that. Without it the text of § 152.003(22)(A)(iii) is circular.

Not legal advice.
