# Ex parte Lave

- Court: Court of Criminal Appeals of Texas (per curiam)
- Docket: WR-44,564-02
- Decided: 25 June 2008 (256 S.W.3d 235)
- CourtListener cluster: 1587724
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Lave was convicted of capital murder on 29 March 1994 and sentenced to death.
His initial art. 11.071 application, filed 26 January 1998, was denied. A
subsequent application claimed a denial of confrontation; he admitted its legal
basis depended on the court overruling *Ex parte Keith*, which held that
*Crawford v. Washington* (2004) does not apply retroactively on collateral
review. The court dismissed it in 2007, saying he had not asserted a new,
previously unavailable legal basis. The Supreme Court vacated and remanded in
light of *Danforth v. Minnesota*.

## What the court held

Texas may give a new rule broader retroactive effect than federal law requires,
but the court kept *Keith*:

> "We again dismiss this subsequent application for writ of ha-beas corpus under Texas Code of Criminal Procedure, Article 11.071, Section 5."

Result checked: the subsequent application is dismissed under § 5.

## Formalization notes

- Governing date: the subsequent filing. Not stated; it was dismissed on 7
  September 2007, and 1 September 2007 stands in.
- `legalBasis`: *Crawford*, decided 8 March 2004 (the day is from the U.S.
  Reports, not this opinion), after the 1998 filing. `formulable` takes the same
  day.
- `presentedBefore := false`: the opinion does not say the initial application
  raised confrontation.
- Not legal advice.

## Failing claim: the block has no retroactivity

The block gives `merits`: *Crawford* was "not recognized by and could not have
been reasonably formulated from" a decision before January 1998 (art. 11.071
§ 5(d)), so § 5(a)(1) is met. The court dismissed all the same, because under
*Keith* the new rule does not apply to a case already final. A legal basis that
cannot benefit this applicant does not open the gate. `LegalBasis` has no field
for retroactivity, so the block cannot say so. The statute's words do not
mention retroactivity either; the limit is case law.

The block's own worked example for *Lave* passes only because it gives the
claim no legal basis at all. That matches the pleading defect the court noted in
2007 (no new basis asserted), and with `legalBasis := none` the result here would
be `barred`; but the application did rely on *Crawford*, and the 2008 reason is
*Keith*. The claim is left failing.

## Resolution (block review)

Recorded as `#disputed`: the statute's words say nothing of retroactivity. The block now lists it as not modelled, and its worked example says why it differs.
