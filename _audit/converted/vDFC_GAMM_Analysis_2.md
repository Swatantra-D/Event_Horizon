# vDFC GAMM Analysis (2).pptx (converted copy)

19 slides. Text, tables, picture names and speaker notes only; images are not OCRed.

## Slide 1  (slide1.xml)
vDFC GAMM Analysis

## Slide 2  (slide2.xml)
- Data we have :
- 632 CamCAN participants (18-88 yrs)
- vDFC values (Short, 3 Tasks: rest, movie, smt)
- Age
- BOLD amplitude (Across 3 tasks)
- SC matrices (Rest)

## Slide 3  (slide3.xml)
Is relationship between vDFC and BOLD amp task dependent ?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC the exact same way in all tasks)
- Full model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC differently depending on the task)
- AIC (Null) = -9987.994              AIC (Full) = -10003.773
- P (Anova) = 0.0044**

## Slide 4  (slide4.xml)
[picture: name="Google Shape;73;p16" descr="None" media=image3.png]

## Slide 5  (slide5.xml)
Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- AIC (Null) = -10003.77             AIC (Full) = -10027.80
- P (Anova) = 0.0014**

## Slide 6  (slide6.xml)
[picture: name="Google Shape;86;p18" descr="None" media=image7.png]

## Slide 7  (slide7.xml)
Does Age effect on vDFC differs across tasks?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- AIC (Null) = -10027.80            AIC (Full) = -10059.40
- P (Anova) = 9.56e-06 ***

## Slide 8  (slide8.xml)
[picture: name="Google Shape;99;p20" descr="None" media=image1.png]

## Slide 9  (slide9.xml)
- When Do Age Trajectories of vDFC
- Diverge Between Conditions?

## Slide 10  (slide10.xml)
[picture: name="Google Shape;112;p22" descr="None" media=image6.png]

## Slide 11  (slide11.xml)
- Is there any significant baseline difference
- between vDFC-age trajectories ?

## Slide 12  (slide12.xml)
[picture: name="Google Shape;125;p24" descr="None" media=image8.png]

## Slide 13  (slide13.xml)
- How Does the Rate of vDFC Decline Vary Across the Lifespan?
- OR
- Is vDFC Declining Throughout Adulthood, or Only During Specific Age Periods?

## Slide 14  (slide14.xml)
[picture: name="Google Shape;138;p26" descr="None" media=image9.png]

## Slide 15  (slide15.xml)
How does global SC vary across lifespan?

## Slide 16  (slide16.xml)
[picture: name="Google Shape;151;p28" descr="None" media=image4.png]

## Slide 17  (slide17.xml)
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (SC does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(SC) + s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (SC explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- Does SC Have an Independent Effect on vDFC After
- Accounting for BOLD Amplitude and Age?

## Slide 18  (slide18.xml)
[picture: name="Google Shape;163;p30" descr="None" media=image2.png]

## Slide 19  (slide19.xml)
[picture: name="Google Shape;169;p31" descr="None" media=image5.png]
