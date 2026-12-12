# In re Delta Equine Center, Inc.

- Court: Supreme Court of Texas (original proceeding, mandamus)
- Docket: 25-0340
- Date: 4 December 2026 (argued 17 September 2026); Chief Justice Blacklock
- Opinion: `data/raw/scotx/2026-12-04/txt/250340.txt`

## Facts

Herring sued Delta Equine Center, an equine reproductive services provider,
over injuries to her stallion. Both sides' motions in limine sought to keep
insurance out and counsel agreed not to mention it, but no order in limine was
ever signed or pronounced. At the August 2024 trial, after one text message in a
143-page exhibit had mentioned insurance (the parties dispute whether the jury
saw it), Delta Equine's counsel began a question by saying that the first text
message "there is talk about insurance". No answer was given; the court granted
a mistrial, saying no curative instruction would work. Two months after a
sanctions hearing it ordered counsel to pay $126,590.78 within thirty days,
Herring's fees for work to be redone at the second trial, finding that counsel
had deliberately flouted "the Court's limine", acted in bad faith, and had the
goal of forcing a mistrial or was reckless about it. It found that immediate
payment would not substantially restrict Delta Equine's access to the courts,
because an insurer paid the defense and the sanction was against counsel.
Delta Equine asked for reconsideration and for severance. The court of appeals
denied mandamus because appeal was adequate (735 S.W.3d 802).

## What the Court held

Mandamus conditionally granted; the sanctions order is to be vacated.

1. There was no court order to violate, so bad faith could not rest on one.
2. A lone, indeterminate mention of insurance is curable by instruction; nothing
   shows counsel meant to force a mistrial.
3. Even assuming an intentional breach of counsel's agreement, about $126,000 in
   second-trial fees was excessive.
4. Appeal is not adequate: the order made counsel prepay the other side's trial
   fees; the findings answered only the party's finances; seeking severance was
   the functional equivalent of asking for deferral.

## Formalization notes

- Precedent modules: `Sanctions` (Brewer, TransAmerican, Braden, Casey,
  Mayfield), `CurableError` (Dennis, Penalver), `Mandamus`.
- Judgments taken as inputs: that the statement was not "extreme"; that no
  compelling rebuttal of the curative-instruction presumption appears; that the
  record does not show intent; that a much smaller sanction was not shown to be
  inadequate; and which impairments of access the record shows.
- "Directly related" for the fee sanction is computed from whether the statement
  required a mistrial, which is how the Court ties the two ("conduct that should
  not have resulted in a second trial"). That reading of TransAmerican's first
  requirement is this formalization's.
- The exact day of the trial is not stated; 1 August 2024 stands for August 2024.
  No statute is involved.

## Doubts

- The Court cites Brewer at 717 for setting aside a bad-faith finding that
  "relies on erroneous determinations of law". The Brewer text on disk says that
  a decision lacking factual support must be set aside and that the reviewing
  court is not bound by conclusions of law; those words about erroneous
  determinations of law were not found in it.
- Dennis v. Hulse, cited for the curability of an insurance mention, also says
  the court "may either order a mistrial or instruct the jury". It supports that
  a mistrial is not required, not that ordering one is error.

- The Court says it does not understand Braden and Casey to require a showing of
  financial hardship, and lists other impairments. `Sanctions.appealAdequate`
  still requires the party to have raised impairment in the trial court (or done
  the functional equivalent): the Court expressly declined Delta Equine's
  position that the skew alone sufficed, yet closes by reiterating Mayfield in
  terms that would not need any contention. The block follows the narrower path
  the Court took.
- The Court says the trial court "found sanctions" necessary for flouting the
  limine, yet the relators include the law firms and the access-to-courts
  analysis is stated as to Delta Equine; the sanction was on counsel.
- The interference with chosen counsel is described only as a possibility; it is
  entered as an impairment, but the skew alone gives the same result.
