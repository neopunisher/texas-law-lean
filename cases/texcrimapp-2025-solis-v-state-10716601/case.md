# Solis v. State

- Court: Court of Criminal Appeals of Texas
- Docket: AP-77,109 (direct appeal from cause no. 164780601010, 230th District Court, Harris County)
- Decided: 30 October 2025
- CourtListener cluster: 10716601
- Blocks: `TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges`, `TxLaw.Rules.PE.CapitalMurder`

## Facts (from the opinion)

On 27 September 2019 Deputy Sandeep Dhaliwal, a certified peace officer on
patrol duty in his Harris County Sheriff's Office uniform, stopped the car
Solis was driving. Solis, who had an outstanding warrant, got out with a
loaded handgun while the deputy's back was turned and shot him in the head.
At trial (October 2022) Solis admitted that he shot and killed the deputy,
knowing he was a peace officer then acting in the line of duty, and claimed it
was an accident. He was forty-seven at the time of the offense. He was
convicted of capital murder under Penal Code § 19.03(a)(1) and sentenced to
death. The defense had not used all of its peremptory challenges.

## What the court decided

Affirmed. The evidence was legally sufficient for capital murder (point three):

> "the cumulative force of the evidence was more than sufficient for the jury
> to reasonably find every element of the charged offense beyond a reasonable
> doubt"

On the challenge for cause (point two) the court held the point inadequately
briefed and without basis, and added that no harm could be shown:

> "he did not use all of his fifteen statutorily allotted peremptory
> challenges."

Results checked:

1. Each side in this capital case had fifteen peremptory challenges
   (art. 35.15(a)).
2. The killing is capital murder.
3. Death was an available penalty (the death sentence was affirmed).

## Formalization notes

- Governing dates: the offense, 27 September 2019 (§ 19.03, § 12.31); the
  trial, October 2022 (art. 35.15), day of month not stated.
- `defendants := 1`: Solis was tried alone. `deathSought := true`: the State
  sought and obtained death. Alternates are not mentioned in the opinion, so
  the claim is about the art. 35.15(a) number (`base`), before any
  art. 35.15(d) extra.
- `intentionally := true` is the jury's finding, which the court held the
  evidence supports; the accident defense was rejected by the jury. It is a
  finding of fact the block takes as given.
- The deputy's age is not stated; 40 is a placeholder (only an age under 15
  would matter).
- The future-dangerousness and mitigation special issues are not formalized
  here; claim 3 asks only whether death was available.
