# Staley v. State; Ex parte Staley

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,798 and AP-76,868
- Decided: 11 September 2013
- CourtListener cluster: 2947720
- Blocks: `TxLaw.Rules.CR.NewScienceAndCompetency` (art. 46.05), `TxLaw.Rules.CR.HabeasCorpus` (art. 11.071)

## Facts (from the opinion)

Staley was sentenced to death for a 1991 capital murder and had been denied
relief on two habeas applications (1998, 2005). An execution date was set for
February 2006. The month before, he moved under art. 46.05; experts testified
that he understood he was to be executed but had no rational understanding of
the reason (paranoid schizophrenia), and the trial court found him
incompetent. It then ordered involuntary medication. In 2012 the State asked
for a new examination; the trial court found him competent, only because of the
forced medication, and set execution for May 2012. He asked that the record go
to the Court of Criminal Appeals and also filed a subsequent art. 11.071
application raising competency.

## What the court held

1. It has jurisdiction of the appeal under the current art. 46.05, because the
   State's motion was filed in 2012:
   > "we conclude that this Court has jurisdiction over this appeal pursuant to the current competency-to-be-executed statute"
2. The medication order was unauthorized and, without it, the evidence
   conclusively shows he is incompetent to be executed.
3. The competency claims in the habeas application are dismissed:
   > "we dismiss those claims as non-cognizable"

Results checked: each of the three, and rejected: the State's position that the
pre-2007 statute applied.

## Formalization notes

- Stand-in days: the 2012 motion (1 March 2012), the execution date (16 May
  2012), the first motion (15 January 2006) and its execution date (15 February 2006), the habeas filing (1 June 2012),
  the earlier applications (1 January 1997 and 2004). The opinion gives months
  or years only. Nothing turns on the exact day, so long as the 2012 motion was
  more than 20 days before the execution date (art. 46.05(l-1)).
- Art. 46.05 governing date: the State's 2012 motion.
- Competency facts are the unmedicated ones from the 2006 hearing:
  `understandsToBeExecuted := true`, `rationalUnderstanding := false`. The block
  reads (h) as failing either limb and as asking rational understanding.
- `partyMoved := true`: footnote 3.
- Habeas claim: `attacks := .sentenceAdministration` (whether the sentence may
  now be carried out), `ground := .constitutional` (*Ford*, *Panetti*),
  `factAscertainable` April 2012 (the new examination).
- Not modelled: the lawfulness of forced medication.
- Not legal advice.

## Failing claim: a real gap in the block

The block gives `merits` for the competency claims; the court dismissed them as
not cognizable, following *Green v. State*, 374 S.W.3d 434, 446 (Tex. Crim. App.
2012): competency to be executed is decided under art. 46.05, not by habeas.
`Ground` and `cognizable` in `TxLaw.Rules.CR.HabeasCorpus` have no way to say
this. The only route to `notCognizable` would be to call a constitutional claim
`statutoryOnly`, which would be false. Art. 11.071 itself does not mention
competency; the rule is in case law and in art. 46.05 being its own procedure.
The fault is in the block's coverage, not in the court or the facts. (Without a
new factual basis the block gives `barred`, which is not what the court held
either.)

## Resolution (block review)

Recorded as `#disputed`: art. 11.071 does not mention competency. The block now lists it as not modelled.
