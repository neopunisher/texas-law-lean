# Lane v. State

- Court: Court of Criminal Appeals of Texas (on State's petition for discretionary review)
- Decided: 25 January 1989
- CourtListener cluster: 2461507
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On 6 April 1985 Officer Manning was posing as a stranded motorist. Lane
demanded $12, reached for her purse, then grabbed the wallet she had taken out,
and her fingers, and twisted it back and forth until he jerked it away and ran.
Manning testified to physical pain in her wrist and had a bruise there. She was
not struck or pushed down. The indictment alleged robbery by intentionally or
knowingly causing bodily injury by twisting her wrist.

## What the court held

The Fort Worth Court of Appeals held the evidence insufficient: pulling and
twisting a wallet was not the "violence" the statute meant and the injury was
not intentionally or knowingly inflicted. The Court of Criminal Appeals
reversed. The pain was bodily injury, the degree of injury and type of force do
not matter, and the jury could infer knowledge:

> "the degree of injury sustained by a victim and the “type of violence” utilized by an accused appear to be of no moment"

Results checked:

1. Robbery under § 29.02(a)(1), second degree.
2. The court of appeals' result (not robbery) is rejected.

## Formalization notes

- Governing date: the offense, 6 April 1985.
- `harm := { physicalPain := true }`, from Manning's testimony.
- `harmMental := .knowing` is the jury's finding under the charge, which the
  court held the evidence supported. The block does not compute how a mental
  state may be inferred; what the claims test is that pain from a struggle over
  a wallet, with no blow, is enough for the injury element and that nothing
  more in the way of "violence" is asked.
- `threatened := false`: only the bodily-injury theory was charged.
- The officer was a decoy. She did not agree to the taking, so
  `ownerConsented := false`.
- The remand on the other points of error and the punishment enhancement are
  not modelled.
