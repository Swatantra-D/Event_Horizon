# vDFC_HCP GAMM Analysis.pptx (converted copy)

84 slides. Text, tables, picture names and speaker notes only; images are not OCRed.

## Slide 1  (slide1.xml)
vDFC GAMM Analysis

## Slide 2  (slide2.xml)
[picture: name="Google Shape;60;p14" descr="None" media=image1.png]
(HCP_360)

## Slide 3  (slide3.xml)
[picture: name="Google Shape;67;p15" descr="None" media=image12.png]
(Schaefer’s- 400)

## Slide 4  (slide4.xml)
[picture: name="Google Shape;74;p16" descr="None" media=image7.png]
(DK_70)

## Slide 5  (slide5.xml)
[picture: name="Google Shape;81;p17" descr="None" media=image2.png]
(HCP_360)

## Slide 6  (slide6.xml)
(Schaefer’s- 400)
[picture: name="Google Shape;89;p18" descr="None" media=image4.png]

## Slide 7  (slide7.xml)
(DK_70)
[picture: name="Google Shape;96;p19" descr="None" media=image5.png]

## Slide 8  (slide8.xml)
- Outliers removed
- BOLD threshold < 10-10

## Slide 9  (slide9.xml)
[picture: name="Google Shape;108;p21" descr="None" media=image9.png]
(HCP_360)

## Slide 10  (slide10.xml)
(Schaefer’s- 400)
[picture: name="Google Shape;116;p22" descr="None" media=image8.png]

## Slide 11  (slide11.xml)
(DK_70)
[picture: name="Google Shape;123;p23" descr="None" media=image6.png]

## Slide 12  (slide12.xml)
[picture: name="Google Shape;129;p24" descr="None" media=image11.png]
(HCP_360)

## Slide 13  (slide13.xml)
(Schaefer’s- 400)
[picture: name="Google Shape;137;p25" descr="None" media=image3.png]

## Slide 14  (slide14.xml)
(DK_70)
[picture: name="Google Shape;144;p26" descr="None" media=image10.png]

## Slide 15  (slide15.xml)
- Data we have :
- 542 CamCAN participants
- vDFC values (3 Tasks: rest, movie, smt)
- Age (18-88 yrs)
- BOLD amplitude (Across 3 tasks)
- SC matrices (Rest)
[picture: name="Google Shape;151;p27" descr="None" media=image16.png]

## Slide 16  (slide16.xml)
- Is relationship between vDFC_mean and BOLD amp task dependent
- (HCP_360) ?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC the exact same way in all tasks)
- Full model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC differently depending on the task)
- vDFC_mean
- AIC (Null) = -12426.21
- AIC (Full) = -12579.20
- P (Anova) <  2e-16***
- P (compareML) <  2e-16***
- vDFC_median
- AIC (Null) = -12089.45
- AIC (Full) = -12221.75
- P (Anova) <  2e-16***
- P (compareML) <  2e-16***
- vDFC_sd
- AIC (Null) = -16988.30
- AIC (Full) = -17015.46
- P (Anova) = 0.903
- P (compareML) = 0.903

## Slide 17  (slide17.xml)
[picture: name="Google Shape;167;p29" descr="None" media=image14.png]
[picture: name="Google Shape;168;p29" descr="None" media=image17.png]
[picture: name="Google Shape;169;p29" descr="None" media=image15.png]

## Slide 18  (slide18.xml)
[picture: name="Google Shape;175;p30" descr="None" media=image18.png]
[picture: name="Google Shape;176;p30" descr="None" media=image20.png]
[picture: name="Google Shape;177;p30" descr="None" media=image13.png]

## Slide 19  (slide19.xml)
- Is relationship between vDFC_mean and BOLD amp task dependent
- (Schaefer’s_400) ?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC the exact same way in all tasks)
- Full model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC differently depending on the task)
- vDFC_mean
- AIC (Null) = −10157.38
- AIC (Full) = −10259.20
- P (Anova) <  2e-16***
- P (compareML) <  2e-16***
- vDFC_median
- AIC (Null) = −9961.38
- AIC (Full) = −10040.05
- P (Anova) =  6.968e-14***
- P (compareML) <  2e-16***
- vDFC_sd
- AIC (Null) = -16988.30
- AIC (Full) = -17015.46
- P (Anova) = n/a
- P (compareML) = 7.055e-05***

## Slide 20  (slide20.xml)
[picture: name="Google Shape;193;p32" descr="None" media=image19.png]
[picture: name="Google Shape;194;p32" descr="None" media=image22.png]
[picture: name="Google Shape;195;p32" descr="None" media=image24.png]

## Slide 21  (slide21.xml)
[picture: name="Google Shape;201;p33" descr="None" media=image25.png]
[picture: name="Google Shape;202;p33" descr="None" media=image26.png]
[picture: name="Google Shape;203;p33" descr="None" media=image23.png]

## Slide 22  (slide22.xml)
- Is relationship between vDFC_mean and BOLD amp task dependent
- (DK_70) ?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC the exact same way in all tasks)
- Full model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (BOLD affects vDFC differently depending on the task)
- vDFC_mean
- AIC (Null) = −11978.20
- AIC (Full) = −12083.54
- P (Anova) <  2e-16***
- P (compareML) = 1.502e-14***
- vDFC_median
- AIC (Null) = −11765.27
- AIC (Full) = −11861.92
- P (Anova) =  5.983e-15***
- P (compareML) =  2.041e-12***
- vDFC_sd
- AIC (Null) = -16988.30
- AIC (Full) = -17015.46
- P (Anova) = 0.00197**
- P (compareML) = 0.101

## Slide 23  (slide23.xml)
[picture: name="Google Shape;219;p35" descr="None" media=image21.png]
[picture: name="Google Shape;220;p35" descr="None" media=image29.png]
[picture: name="Google Shape;221;p35" descr="None" media=image36.png]

## Slide 24  (slide24.xml)
[picture: name="Google Shape;227;p36" descr="None" media=image27.png]
[picture: name="Google Shape;228;p36" descr="None" media=image30.png]
[picture: name="Google Shape;229;p36" descr="None" media=image28.png]

## Slide 25  (slide25.xml)

## Slide 26  (slide26.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (HCP_360 - Short window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −12579.20
- AIC (Full) = −12582.17
- P (Anova) =  0.421
- P (compareML) = 0.022 *
- vDFC_median
- AIC (Null) = −12221.75
- AIC (Full) = −12229.35
- P (Anova) = 4.5e-05***
- P (compareML) = 0.041 *
- vDFC_sd
- AIC (Null) = −17015.46
- AIC (Full) = −17015.95
- P (Anova) = 0.113
- P (compareML) = 0.48
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 27  (slide27.xml)
[picture: name="Google Shape;250;p39" descr="None" media=image31.png]

## Slide 28  (slide28.xml)
[picture: name="Google Shape;256;p40" descr="None" media=image32.png]
NOTES: Derivative test : "At each specific age point, is the instantaneous slope of the curve significantly different from zero?" This tests the curve's local behavior — is it rising, falling, or flat at that exact point. You get an answer at every one of the 200 grid points, which is why it needs multiple-comparisons correction (simultaneous CIs) when you scan across all of them. / Why this matters — the multiple comparisons problem / You evaluated the derivative at 200 points along Age. If each of those 200 points individually had a 5% false-positive rate (pointwise CI), then just by chance, some of them will falsely appear "significant" even if the true relationship is completely flat — this is the same logic as running 200 independent t-tests without correction. Simultaneous CIs are the multiple-comparisons-corrected version: they ask "if I look at this whole curve at once, how wide do the bands need to be so that only 5% of the time does any part of the true curve fall outside?" That requires wider bands, which is exactly why your simultaneous bands never excluded zero anywhere in Plot 2. / Practical implication for analysis / Simultaneous CIs are the right choice if you want to make a rigorous, corrected claim like "the slope is significantly positive specifically between ages 25–40" — a claim about a sub-region you're identifying after looking at the data (which is inherently a multiple-comparisons situation). / Pointwise CIs are more appropriate/interpretable if you already have an a priori hypothesis about one specific age (e.g., "is the slope significant at age 65 specifically, the point we predicted would show decline?") — using pointwise there isn't p-hacking, it's a single planned test.

## Slide 29  (slide29.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (Schaefer’s_400 - Short window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −10259.20
- AIC (Full) = −10291.91
- P (Anova) =  n/a
- P (compareML) = 3.071e-06***
- vDFC_median
- AIC (Null) = −10040.05
- AIC (Full) = −10073.18
- P (Anova) =  n/a
- P (compareML) = 3.580e-04***
- vDFC_sd
- AIC (Null) = −14653.97
- AIC (Full) = −14683.11
- P (Anova) =  n/a
- P (compareML) = 3.257e-05***
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 30  (slide30.xml)
[picture: name="Google Shape;272;p42" descr="None" media=image33.png]

## Slide 31  (slide31.xml)
[picture: name="Google Shape;278;p43" descr="None" media=image37.png]

## Slide 32  (slide32.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (DK_70 - Short window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −12083.54
- AIC (Full) = −12088.17
- P (Anova) = 0.113
- P (compareML) = 2.087e-06***
- vDFC_median
- AIC (Null) = −11861.92
- AIC (Full) = −11866.78
- P (Anova) = 0.175
- P (compareML) = 2.314e-05***
- vDFC_sd
- AIC (Null) = −16705.08
- AIC (Full) = −16709.39
- P (Anova) = 0.294
- P (compareML) = 5.383e-04***
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 33  (slide33.xml)
[picture: name="Google Shape;294;p45" descr="None" media=image35.png]

## Slide 34  (slide34.xml)
[picture: name="Google Shape;300;p46" descr="None" media=image34.png]

## Slide 35  (slide35.xml)

## Slide 36  (slide36.xml)
- Does Age Have an Independent Effect on vDFC
- (HCP_360 - Medium window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −17528.65
- AIC (Full) = −17527.05
- P (Anova) =  0.063
- P (compareML) = 0.002* Null favoured
- vDFC_median
- AIC (Null) = −17445.58
- AIC (Full) = −17447.80
- P (Anova) = 0.172
- P (compareML) = 3.117e-04***
- vDFC_sd
- AIC (Null) = −17744.45
- AIC (Full) = −17753.93
- P (Anova) = 0.359
- P (compareML) = 2.862e-07***
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 37  (slide37.xml)
[picture: name="Google Shape;321;p49" descr="None" media=image38.png]

## Slide 38  (slide38.xml)
[picture: name="Google Shape;327;p50" descr="None" media=image39.png]

## Slide 39  (slide39.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (Schaefer’s_400 - Medium window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −10259.20
- AIC (Full) = −10291.91
- P (Anova) =  n/a
- P (compareML) = 9.414e-07***
- vDFC_median
- AIC (Null) = −10040.05
- AIC (Full) = −10073.18
- P (Anova) =  n/a
- P (compareML) = 6.432e-08***
- vDFC_sd
- AIC (Null) = −14653.97
- AIC (Full) = −14683.11
- P (Anova) =  0.99
- P (compareML) = 6.211e-13***
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 40  (slide40.xml)
[picture: name="Google Shape;343;p52" descr="None" media=image42.png]

## Slide 41  (slide41.xml)
[picture: name="Google Shape;349;p53" descr="None" media=image40.png]

## Slide 42  (slide42.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (DK_70 - Medium window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −17113.03
- AIC (Full) = −17120.94
- P (Anova) = 0.138
- P (compareML) = 1.060e-08***
- vDFC_median
- AIC (Null) = −16982.12
- AIC (Full) = −16994.57
- P (Anova) = 0.271
- P (compareML) = 1.116e-09***
- vDFC_sd
- AIC (Null) = −17473.48
- AIC (Full) = −17481.17
- P (Anova) = 0.281
- P (compareML) = 1.167e-06***
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 43  (slide43.xml)
[picture: name="Google Shape;365;p55" descr="None" media=image47.png]

## Slide 44  (slide44.xml)
[picture: name="Google Shape;371;p56" descr="None" media=image44.png]

## Slide 45  (slide45.xml)

## Slide 46  (slide46.xml)
- Does Age Have an Independent Effect on vDFC
- (HCP_360 - Long window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −21980.69
- AIC (Full) = −21982.51
- P (Anova) =  3.137e-08***
- P (compareML) = 0.120
- vDFC_median
- AIC (Null) = −22203.88
- AIC (Full) = −22204.08
- P (Anova) = 0.1667
- P (compareML) = 0.021*
- vDFC_sd
- AIC (Null) = −19538.41
- AIC (Full) = −19537.37
- P (Anova) = 0.258
- P (compareML) = 0.031
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 47  (slide47.xml)
[picture: name="Google Shape;392;p59" descr="None" media=image45.png]

## Slide 48  (slide48.xml)
[picture: name="Google Shape;398;p60" descr="None" media=image43.png]

## Slide 49  (slide49.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (Schaefer’s_400 - Long window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −20644.11
- AIC (Full) = −20663.08
- P (Anova) =  n/a
- P (compareML) = 0.010
- vDFC_median
- AIC (Null) = −20141.42
- AIC (Full) = −20172.63
- P (Anova) =  n/a
- P (compareML) = 1.856e-05***
- vDFC_sd
- AIC (Null) = −18246.30
- AIC (Full) = −18266.62
- P (Anova) =  2.292e-06
- P (compareML) = 2.644e-05***
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 50  (slide50.xml)
[picture: name="Google Shape;414;p62" descr="None" media=image41.png]

## Slide 51  (slide51.xml)
[picture: name="Google Shape;420;p63" descr="None" media=image46.png]

## Slide 52  (slide52.xml)
- Does Age Have an Independent Effect on vDFC After Accounting for BOLD Amplitude
- (DK_70 - Long window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age does not explain any additional variation in vDFC)
- Full model:
- vDFC ~  s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age explains additional variance in vDFC beyond what is explained by BOLD amplitude)
- vDFC_mean
- AIC (Null) = −21706.27
- AIC (Full) = −21720.30
- P (Anova) = 0.923
- P (compareML) = 4.542e-06***
- vDFC_median
- AIC (Null) = −21729.71
- AIC (Full) = −21740.52
- P (Anova) = 0.320
- P (compareML) = 3.425e-08***
- vDFC_sd
- AIC (Null) = −19538.51
- AIC (Full) = −19542.65
- P (Anova) = 0.512
- P (compareML) = 0.004**
NOTES: References supporting "compareML is more trustworthy than anova.gam's p-value here" / 1. mgcv's own documentation (Wood) — the primary, most authoritative source. / The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero. / → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN). / CRAN / ETH Zurich / 2. Wood (2013), the theoretical basis for GAM smooth-term p-values. / Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above. / Oxford Academic / 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects. / This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care. / → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN). / Rdrr.io / 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects. / The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method. / → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling." / Martijnwieling / 5. Foundational package citation for itsadug/GAMM model-comparison practice. / van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package. / How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.

## Slide 53  (slide53.xml)
[picture: name="Google Shape;436;p65" descr="None" media=image48.png]

## Slide 54  (slide54.xml)
[picture: name="Google Shape;442;p66" descr="None" media=image49.png]

## Slide 55  (slide55.xml)

## Slide 56  (slide56.xml)
- Does Age effect on vDFC differs across tasks
- (HCP_360 - Short window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) = −12582.17
- AIC (Full) = −12615.04
- P (Anova) =  9.38e-06***
- P (compareML) = 2.70e-04***
- vDFC_median
- AIC (Null) = 12229.35
- AIC (Full) = −12248.07
- P (Anova) = 8.61e-04***
- P (compareML) = 0.02 *
- vDFC_sd
- AIC (Null) = −17015.95
- AIC (Full) = −17058.22
- P (Anova) = 3.09e-07***
- P (compareML) = 2.71e-06***

## Slide 57  (slide57.xml)
[picture: name="Google Shape;463;p69" descr="None" media=image50.png]

## Slide 58  (slide58.xml)
[picture: name="Google Shape;469;p70" descr="None" media=image53.png]

## Slide 59  (slide59.xml)
- Does Age effect on vDFC differs across tasks
- (Schaefer’s_400 - Short window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) = −10291.91
- AIC (Full) = −10295.60
- P (Anova) =  0.027*
- P (compareML) = 0.085
- vDFC_median
- AIC (Null) = −10073.18
- AIC (Full) = −10075.95
- P (Anova) = 0.036*
- P (compareML) = 0.103
- vDFC_sd
- AIC (Null) = −14683.11
- AIC (Full) = −14695.10
- P (Anova) = 0.0004***
- P (compareML) = 0.004**

## Slide 60  (slide60.xml)
[picture: name="Google Shape;485;p72" descr="None" media=image52.png]

## Slide 61  (slide61.xml)
[picture: name="Google Shape;491;p73" descr="None" media=image51.png]

## Slide 62  (slide62.xml)
- Does Age effect on vDFC differs across tasks
- (DK_70 - Short window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) =−12088.17
- AIC (Full) = −12134.66
- P (Anova) =  1.475e-07***
- P (compareML) = 1.126e-06***
- vDFC_median
- AIC (Null) = −11866.78
- AIC (Full) = −11903.41
- P (Anova) = 3.525e-06***
- P (compareML) = 2.897e-05***
- vDFC_sd
- AIC (Null) = −16709.39
- AIC (Full) = −16725.58
- P (Anova) = 0.0014**
- P (compareML) = 0.008**

## Slide 63  (slide63.xml)
[picture: name="Google Shape;507;p75" descr="None" media=image57.png]

## Slide 64  (slide64.xml)
[picture: name="Google Shape;513;p76" descr="None" media=image58.png]

## Slide 65  (slide65.xml)

## Slide 66  (slide66.xml)
- Does Age effect on vDFC differs across tasks
- (HCP_360 - Medium window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) = −17527.05
- AIC (Full) = −17574.29
- P (Anova) =  5.851e-08***
- P (compareML) = 1.224e-06***
- vDFC_median
- AIC (Null) = −17447.80
- AIC (Full) = −17482.91
- P (Anova) = 4.354e-06***
- P (compareML) = 5.103e-05***
- vDFC_sd
- AIC (Null) = −17753.93
- AIC (Full) = −17755.53
- P (Anova) = 0.1045
- P (compareML) = 0.287

## Slide 67  (slide67.xml)
[picture: name="Google Shape;534;p79" descr="None" media=image56.png]

## Slide 68  (slide68.xml)
[picture: name="Google Shape;540;p80" descr="None" media=image54.png]

## Slide 69  (slide69.xml)
- Does Age effect on vDFC differs across tasks
- (Schaefer’s_400 - Medium window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) = −15374.97
- AIC (Full) = −15378.80
- P (Anova) =  0.023*
- P (compareML) = 0.10
- vDFC_median
- AIC (Null) = −15366.23
- AIC (Full) = −15369.62
- P (Anova) = 0.025*
- P (compareML) = 0.11
- vDFC_sd
- AIC (Null) = −16653.41
- AIC (Full) = −16653.04
- P (Anova) = 0.1774
- P (compareML) = 0.031*

## Slide 70  (slide70.xml)
[picture: name="Google Shape;556;p82" descr="None" media=image63.png]

## Slide 71  (slide71.xml)
[picture: name="Google Shape;562;p83" descr="None" media=image55.png]

## Slide 72  (slide72.xml)
- Does Age effect on vDFC differs across tasks
- (DK_70 - Medium window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) =−17120.94
- AIC (Full) = −17183.38
- P (Anova) =  6.043e-10***
- P (compareML) = 6.873e-09***
- vDFC_median
- AIC (Null) = −16994.57
- AIC (Full) = −17046.98
- P (Anova) = 2.379e-08***
- P (compareML) = 1.269e-07***
- vDFC_sd
- AIC (Null) = −17481.17
- AIC (Full) = −17482.03
- P (Anova) = 0.132
- P (compareML) = 0.394

## Slide 73  (slide73.xml)
[picture: name="Google Shape;578;p85" descr="None" media=image61.png]

## Slide 74  (slide74.xml)
[picture: name="Google Shape;584;p86" descr="None" media=image59.png]

## Slide 75  (slide75.xml)

## Slide 76  (slide76.xml)
- Does Age effect on vDFC differs across tasks
- (HCP_360 - Long window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) = −21982.51
- AIC (Full) = −22003.95
- P (Anova) =  2.774e-04***
- P (compareML) = 0.003**
- vDFC_median
- AIC (Null) = −22204.08
- AIC (Full) = −22235.67
- P (Anova) = 7.511e-06***
- P (compareML) = 3.298e-04***
- vDFC_sd
- AIC (Null) = −19537.37
- AIC (Full) = −19537.63
- P (Anova) = 0.1538
- P (compareML) = 0.588

## Slide 77  (slide77.xml)
[picture: name="Google Shape;605;p89" descr="None" media=image60.png]

## Slide 78  (slide78.xml)
[picture: name="Google Shape;611;p90" descr="None" media=image64.png]

## Slide 79  (slide79.xml)
- Does Age effect on vDFC differs across tasks
- (Schaefer’s_400 - Long window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) = −20663.08
- AIC (Full) = −20660.13
- P (Anova) =  0.33
- P (compareML) = 0.27
- vDFC_median
- AIC (Null) = −20172.63
- AIC (Full) = −20168.99
- P (Anova) = 0.27
- P (compareML) = 0.05
- vDFC_sd
- AIC (Null) = −18266.62
- AIC (Full) = −18266.80
- P (Anova) = 0.12
- P (compareML) = 0.39

## Slide 80  (slide80.xml)
- Does Age effect on vDFC differs across tasks
- (DK_70 - Long window)?
- GAMM model comparison approach :
- Null model:
- vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect is identical across all tasks)
- Full model:
- vDFC ~  s(Age|Condition) + s(BOLD|Condition) + Condition + Gender +  s(Subject, bs = "re")
- (Age effect changes depending on the task)
- vDFC_mean
- AIC (Null) =−21720.30
- AIC (Full) = −21727.91
- P (Anova) =  0.017*
- P (compareML) = 0.025*
- vDFC_median
- AIC (Null) = −21740.52
- AIC (Full) = −21781.95
- P (Anova) = 5.991e-07***
- P (compareML) = 1.333e-05***
- vDFC_sd
- AIC (Null) = −19542.65
- AIC (Full) = −19544.30
- P (Anova) = 0.1276
- P (compareML) = 0.450

## Slide 81  (slide81.xml)
[picture: name="Google Shape;637;p93" descr="None" media=image62.png]

## Slide 82  (slide82.xml)
[picture: name="Google Shape;643;p94" descr="None" media=image65.png]

## Slide 83  (slide83.xml)

## Slide 84  (slide84.xml)
- References supporting "compareML is more trustworthy than anova.gam's p-value here"
- 1. mgcv's own documentation (Wood) — the primary, most authoritative source.
- The CRAN reference manual for anova.gam states directly: if models differ only in terms with no un-penalized components (such as random effects) then p values from anova(a,b) are unreliable, and usually much too low, and more generally that the p-values resulting from the multi-model case are only approximate, and must be used with care. The approximation is most accurate when the comparison relates to unpenalized terms, or smoothers with a null space of dimension greater than zero.
- → Wood, S.N. anova.gam documentation, package mgcv (R Project / CRAN).
- CRAN
- ETH Zurich
- 2. Wood (2013), the theoretical basis for GAM smooth-term p-values.
- Wood, S.N. (2013). "On p-values for smooth components of an extended generalized additive model." Biometrika, 100(1), 221–228. This paper works out when Wald-type p-values for smooth terms are reliable and shows the approximations break down in certain settings — which is the basis for anova.gam's own documented caveats above.
- Oxford Academic
- 3. itsadug's own documentation for compareML, explaining why it's preferred over deviance/AIC-style tests in models with random effects.
- This method is preferred over other functions such as AIC for models that include an AR1 model or random effects (especially nonlinear random smooths using bs='fs'). CompareML also reports the AIC difference, but that value should be treated with care.
- → van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. itsadug package documentation, compareML() function (CRAN).
- Rdrr.io
- 4. Applied GAMM tutorials recommending ML-based compareML over anova.gam/Wald tests for model selection with random effects.
- The itsadug function compareML can be used to compare (the AIC of) two models. As mentioned before, models differing in their fixed effects can only be compared when fit with the maximum likelihood (ML) estimation method.
- → Wieling, M. "Analyzing dynamic phonetic data using generalized additive mixed modeling."
- Martijnwieling
- 5. Foundational package citation for itsadug/GAMM model-comparison practice.
- van Rij, J., Wieling, M., Baayen, R.H., & van Rijn, H. (2015/2020). itsadug: Interpreting Time Series and Autocorrelated Data Using GAMMs. R package.
- How to frame this in a methods section: cite (1) and (2) to justify why anova.gam's p-value is suspect specifically when your null/full models differ mainly in a random-effect-containing, penalized smooth term (exactly your s(Subject, bs="re") + smooth-heavy setup), and cite (3)–(5) to justify using compareML's ML-score-based χ² test as the primary inferential tool instead.
