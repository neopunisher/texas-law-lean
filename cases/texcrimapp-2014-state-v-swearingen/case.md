# State v. Swearingen

- Court: Court of Criminal Appeals of Texas, No. AP-77,020, delivered 5 February 2014, 424 S.W.3d 32
- CourtListener cluster and opinion id: 2950097
- Block: `TxLaw.Rules.CR.DnaTesting`

## Facts

From the opinion. Swearingen was convicted in 2000 of capital murder, mainly on
circumstantial evidence, and sentenced to death. On his fourth Chapter 64 motion
the trial court ordered testing of the pantyhose ligature, the matching
pantyhose leg, cigarette butts, the victim's clothing and scrapings from under
her fingernails. The State appealed. An analyst's affidavit said touch DNA of
the killer would likely be on the items. Blood flakes in the scrapings had been
tested before trial and matched neither him nor the victim, and the jury heard
that.

## What the court held (results checked)

1. Biological material must be proved, "not that it is merely probable"; it was
   not proved for the ligature, clothing or cigarette butts.
2. Fingernail scrapings are biological material by definition since 2011.
3. A third person's DNA in the scrapings would not show he would not have been
   convicted.
4. The order for testing is reversed.

## Formalization notes

- Governing date: the motion's filing, after the 2011 amendments took effect
  (the court applies them). The opinion gives no day; 1 January 2013 is used.
  The 2015 "reasonable likelihood" words do not reach it.
- `percentNotConvicted := 0` stands for the holding that the showing was not
  made.
- For the scrapings the court "assume[d] without deciding" that the untested or
  retested mix qualified; they are entered as untested.
- Not modelled: the law-of-the-case doctrine, on which the court also rested.
- Under today's words (`likelyHasBiologicalMaterial`) the ligature might pass
  the biological-material step; `today` shows that, and it is not a claim about
  this case's result.

Not legal advice.
