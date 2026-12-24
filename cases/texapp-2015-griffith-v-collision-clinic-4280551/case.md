# Griffith v. Collision Clinic, L.L.C.

- Court: Court of Appeals of Texas, Houston (14th District), Nos. 14-14-00897-CV,
  14-14-00900-CV (the sample lists it under `tex`)
- Decided: 1 December 2015
- CourtListener cluster: 4280551
- Block: `TxLaw.Rules.LG.PublicPurchasingThresholds`

## Facts (from the opinion)

In 2014 Sugar Land replaced its police rotation tow contract with contracts with
five wrecker companies, chosen from applications. Vehicle owners or operators pay
for the tows; the contracts require no expenditure of municipal funds. A company
not chosen sued city officials for failing to follow chapter 252's bidding rules.

## What the court held

§ 252.021 did not apply, so the officials acted within their authority; suit
dismissed.

> "It is undisputed that the contracts do not require an expenditure of any money
> from municipal funds"

## Formalization notes

- Governing date: the new contracts, 2014. The day is not stated; 1 June 2014 is
  used, both as `#date` and as the purchase's `made` day, so the block applies the
  $50,000 line in force before S.B. 1173 (1 September 2025; $100,000 since). With
  no expenditure either figure gives the same answer. The checker still marks the
  claims stale: only the dollar figure is dated, and the rest of the block is
  today's text.
- `expenditure := 0` is the uncontroverted evidence, apart from the city paying to
  tow its own vehicles, which the court set aside as not required by the contracts.
- That the city used some bidding-like steps is shown as `method := .proposals`.

Not legal advice.
