# Carranza v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 0931-95
- Decided: November 25, 1998 (980 S.W.2d 653)
- CourtListener cluster: 1620080
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Carranza pleaded guilty to involuntary manslaughter (former Penal Code §
19.05); a jury assessed ten years and a $10,000 fine. The court admonished him
on the range of punishment but said nothing, orally or in writing, about
deportation. He was born in Mexico, came in 1990, and had a green card that had
expired; he was not a citizen. The State argued that as an illegal alien he was
deportable anyway and so unharmed.

## What the court held

Affirmed the reversal. The omission was not substantial compliance. Where an
admonishment is wholly omitted, the defendant need show no more than what art.
26.13(c) requires. Although an alien with an expired permit may be deportable
regardless, a criminal deportee is worse off, so he was harmed.

> "because Appellant has affirmatively shown that he was harmed by the failure
> of the trial court to admonish him regarding the deportation consequences of
> his plea"

Mansfield, J., dissented: a person already deportable cannot be harmed.

## Formalization notes

- Governing date: the plea. Its day is not stated; the appeal was filed in 1994
  and the offense was under the pre-September 1994 Penal Code. June 1, 1993
  stands in.
- `citizenship := .notCitizen`.
- `removableAnyway := true`: the field means "removable from the country
  whatever he pleaded", which is what the State argued and the majority assumed
  ("one who has an expired permit").
- `didNotKnow := true`: the opinion does not quote testimony about what he
  knew. The court stated the test as unawareness plus being misled or harmed
  and held he had shown harm; this field is read from that. Setting it false
  does not change the result of the block (`weighed` either way).
- Not legal advice.

## Analysis

The court's result **fails** under the block: `review` gives `weighed`, not
`reversible`. This is left as a real finding and not marked `#disputed`.

`harm` answers `reversible` for a deportation omission only if the defendant is
a noncitizen, `removableAnyway` is false, and he did not know. Its docstring
cites Carranza for "a noncitizen not otherwise removable who did not know is
harmed". But Carranza himself was, on the State's account, removable anyway as
an alien without valid papers, and the court held him harmed in spite of that,
because removal as a criminal deportee is worse than removal for lack of
papers. So the block's condition is narrower than the case it cites.

The statute's words, art. 26.13(c): "substantial compliance by the court is
sufficient, unless the defendant affirmatively shows that he was not aware of
the consequences of his plea and that he was misled or harmed by the
admonishment of the court." They draw no line at prior removability.

The block cites State v. Guerrero (2013) and Loch v. State (2021) for holding
an already-removable defendant unharmed, and applies that only to appeals
decided from 2013; those opinions were not read for this case. Before 2013,
with `removableAnyway`, it returns `weighed`, although Carranza had already
decided the point for an alien removable only for lack of papers. A fix would
distinguish that from removability because of other convictions.

The other claims agree: the omission is not substantial compliance, and the
State's argument that he was unharmed is not accepted by the block either
(the outcome is not `some true`).

## Block review (later)

The analysis above describes the block before this review. Fixed. `Complaint.removableForStatusOnly` marks removability for want of lawful status only; for appeals decided before 2013 such a noncitizen who did not know is harmed, as this court held. From 2013 the block still follows Guerrero as read in Loch (harmless).
