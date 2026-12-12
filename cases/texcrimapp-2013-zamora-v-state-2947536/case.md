# Zamora v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1395-12
- Decided: 23 October 2013
- CourtListener cluster: 2947536
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14),
  `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19),
  `TxLaw.Rules.PE.CulpabilityAndParties` (§ 7.02(b))

## Facts (from the opinion)

Zamora, a drug distributor, hired men to kill a rival, Salinas; in 2005 they
shot Perez by mistake. The charge let the jury convict him of capital murder
for his own conduct, as a direct party, or as a co-conspirator in a kidnapping
(§ 7.02(b)). The accomplice-witness instructions covered only the direct-party
theory. For the witness Rosales, Zamora asked for an instruction on that theory
only. The court of appeals held that he forfeited any complaint about the
co-conspirator theory.

## What the court decided

> "the definition of an accomplice is broad enough to encompass one who is
> liable as a co-conspirator party to an offense."

An accomplice-witness instruction is law applicable to the case, so *Almanza*
applies whether or not it was requested: first whether there was error, then
harm. Reversed and remanded. The court expressly did not decide whether the
evidence raised the co-conspirator theory as to Rosales.

Results checked:

1. A witness liable only as a co-conspirator party can be an accomplice.
2. The instruction is owed without a request when the evidence raises it.
3. Failure to request it does not forfeit the complaint.

## Analysis: claim 2 fails (the block, not the court)

`accompliceStatus` answers `notAccomplice` for a witness who was not charged
and did not share the intent or culpable mental state, whatever else he did.
A conspirator liable under § 7.02(b) is guilty of the second felony "though
having no intent to commit it". So the block cannot say what Zamora holds: an
accomplice is one who could be charged with the offense or a lesser included
one, and that includes a § 7.02(b) conspirator. The court relied on *Paredes v.
State*, 129 S.W.3d at 538-39, and quoted *De La Rosa v. State*, 919 S.W.2d 791,
794, to the same effect.

The statutes:

- Art. 38.14: "A conviction cannot be had upon the testimony of an accomplice
  unless corroborated by other evidence tending to connect the defendant with
  the offense committed". It does not define "accomplice".
- Penal Code § 7.02(b): "all conspirators are guilty of the felony actually
  committed, though having no intent to commit it, if the offense was committed
  in furtherance of the unlawful purpose and was one that should have been
  anticipated".

The block's own docstring ("An accomplice is one who could be charged with the
offense or a lesser included one") agrees with the court; the function leaves
out the § 7.02(b) route. `Witness` has no field for it. The claim is left
failing.

## Formalization notes

- Governing date: the shooting, 2005. No day is given; 1 September 2005 is a
  placeholder. Nothing checked turns on the day.
- `coconspirator` is the witness the holding describes, not a finding about
  Rosales, whose status the court left open.
- `affirmativeAct := true`: he joined the conspiracy before the offense.
  `sharedIntent := false`: he did not intend the killing, which is what
  separates this route from the direct-party one.
- `raisedByEvidence := true` is the premise of the holding ("when the evidence
  raises" it). The court did not find that it was raised here.
- Harm was left to the court of appeals.

## Block change since the analysis above (December 2026)

`Witness` now has `liableAsConspirator` (Penal Code § 7.02(b)), true for the
witness the holding describes. Claim 2 holds.
