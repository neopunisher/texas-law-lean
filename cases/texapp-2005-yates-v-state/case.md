# Yates v. State

Court of Appeals of Texas, Houston (1st District). 171 S.W.3d 215 (January 6,
2005). Nos. 01-02-00462-CR and 01-02-00463-CR.

The case is contested because a mother with a long, documented mental illness
drowned her five children, and the question was whether Texas law excused her.

## Facts

From the court of appeals' opinion.

- On June 20, 2001, the defendant's five children were drowned at home: Noah
  (born February 1994), John (December 1995), Paul (September 1997), Luke
  (February 1999) and Mary (November 2000).
- She called 9-1-1 and asked for the police, and called her husband.
- She had a history of severe depression, a suicide attempt and psychiatric
  hospitalizations. Her medication had been changed in June 2001.
- Two indictments charged capital murder for three of the deaths: cause 880205
  (Noah and John, Penal Code § 19.03(a)(7)(A)) and cause 883590 (Mary,
  § 19.03(a)(8), a child under six).
- She pleaded insanity. Ten psychiatrists and two psychologists testified. Four
  psychiatrists and a psychologist who saw her on or after June 20 testified that
  on that day she did not know right from wrong, was incapable of knowing what she
  did was wrong, or believed that her acts were right. The State's one
  mental-health expert testified that she was psychotic and knew that what she
  did was wrong.
- The jury rejected the defense and convicted. It answered "No" on continuing
  threat (at least ten jurors had a reasonable doubt), and punishment was life in
  prison.

## What the court held (results checked)

The court of appeals **reversed and remanded**: the State's expert had testified
about a television episode that did not exist, and the court held that the trial
court abused its discretion in denying a mistrial. It did not reach the factual
sufficiency of the verdict rejecting insanity or the other points.

The claims check what stood under the statutes: both charges were capital murder
under the text of 2001, and the sentence after a "No" answer was life. The
insanity claims are not holdings of this court. They show what the testimony
would and would not establish under § 8.01(a).

Not checked, because the opinion does not decide it: on retrial (July 2006) a
jury found her not guilty by reason of insanity. That is from news reporting
(for example https://www.nbcnews.com/news/amp/wbna14024728), not from an
opinion, and no claim is made about what that jury found.

## Formalization notes

- No finding on insanity is entered for the jury: a general verdict states none.
  The two accounts in `Case.lean` are testimony. That the State expert's "wrong"
  covers both law and morality, and that the disease was "severe" and caused any
  lack of knowledge, are assumptions.
- A fifth psychiatrist in the same group testified that she had not determined
  whether the defendant could know her actions were wrong (the opinion's note 2).
- The opinion gives no age for the defendant; 36 is entered and any adult age
  gives the same answers.
- The false-testimony ground of reversal is not modelled: no block covers new
  trials.
- Petition history was not verified and is not stated.
- Penal Code § 19.03 is read as in force on June 20, 2001 (the `v1994` words):
  a child "under six years of age". Today's "under 10" would also reach John's
  death, but that was not the law of the case. Noah, seven, was outside (a)(8)
  either way in 2001.
- Life without parole did not exist for the offense: the sentence checked is
  "life".

## Analysis

All claims are proved. Section 8.01(a) asks whether the actor "did not know that
his conduct was wrong" without saying wrong by what measure. The same facts can
give opposite answers under the two readings (`readings_differ`). The Court of
Criminal Appeals reads "wrong" as illegal: *Bigby v. State*, 892 S.W.2d 864, 878
(1994), and, stated outright, *Ruffin v. State*, 270 S.W.3d 586 (2008): "Under
Texas law, “wrong” in this context means “illegal.”" *Ruffin* was decided after
this opinion.
