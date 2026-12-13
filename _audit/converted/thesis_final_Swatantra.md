CHARACTERIZING AGE-ASSOCIATED SLOWING
  DOWN OF SPEED OF TRANSITIONS IN BRAIN
                        STATES – M. S. by Research

                                                                       A Thesis submitted by

                                                      Swatantra Dhara

          in partial fulfillment of the requirements for the award of the degree of

                                                     M. S. by Research

                                               Indian Institute of Technology Jodhpur
                                   School of Artificial Intelligence and Data Science

                                                                                     April 2026
                                                                                          Abstract

The brain is a dynamic organ. Cognition arising from complex network activity cannot be
captured only through static functional connectivity measures. Dynamic functional connectivity
has raised up as an effective method for characterizing the minuscule fluctuations of the brain,
capturing the brain’s dynamicity better. In our current study we try to characterize age associated
changes in brain’s complex network dynamics during multiple task conditions. We used velocity
of dynamic functional connectivity(vdFC) to capture age associated changes during movie
watching, resting state and a sensorimotor task. We used a whole brain parcellation and further
zoomed into subnetwork specific network dynamics. We found a global, steady slow down of
vdFC values with age across all tasks, even for movie watching where the complex naturalistic
stimuli generally synchronizes brain activity. We further found that higher order brain networks
such as the Default Mode Network and the Fronto-Parietal Network show higher levels of
slowing down of network states, compared to lower order brain networks such as the Visual
Network. Our work sheds light on the brain’s active network reconstruction changes with age.

                                                               ...

                                                                      1
                               Declaration

I hereby declare that the work presented in this thesis titled “Characterizing Age-Associated
Slowing Down of Speed of Transitions in Brain States”, submitted to the Indian Institute of
Technology Jodhpur in partial fulfilment of the requirements for the award of the degree of
M.S. (by Research), is a bonafide record of the research work carried out under the supervision
of Dr. Dipanjan Roy. The contents of this thesis, in full or in parts, have not been submitted to,
and will not be submitted by me to, any other Institute or University in India or abroad for the
award of any degree or diploma.

                                                                                                                   Signature
                                                                                                         Swatantra Dhara

                                                                                                                 R23AB0003

                                                                      2
                                Certificate

This is to certify that the thesis titled “Characterizing Age-Associated Slowing Down of Speed
of Transitions in Brain States”, submitted by Swatantra Dhara (R23AB0003) to the Indian
Institute of Technology Jodhpur for the award of the degree of M.S.(by Research), is a bonafide
record of the research work done by her under my supervision. To the best of my knowledge,
the contents of this report, in full or in parts, have not been submitted to any other Institute or
University for the award of any degree or diploma.

                                                                                                                   Signature
                                                                                                         Dr. Dipanjan Roy
                                                                                                 MSR Thesis Supervisor

                                                                      3
                                                    Acknowledgements

The MS by Research journey at IIT Jodhpur was a heavily vibrant one. At the peak it was highly
challenging, and through the hardest experiences it had the steepest learning curve.

I would like to thank my supervisor Dr. Dipanjan Roy for his constant support throughout my
journey by understanding my ambitions and giving critical suggestions which not only helped
me develop my research in a unique fashion but also helped me grow to know how curiosity and
criticality are important in all aspects of life. I also would like to thank him for always connecting
with students on both professional and personal terms and for being caring to all. I would like to
thank my professor and SRC member Dr. Vignesh Muralidharan, for his amazing teaching and
help, in not only in my research but also to develop our Neurotech club, answering all my curious
questions about neuroscience and academia, and learnings from multiple conversations that
would help me for the rest of my life. I would like to thank my SRC member Dr. Bikas Santra for
his constant care for my research career and future. I would like to thank my SRC member Dr.
Romi Banarjee for her comments and support for my research and our neuroscience club. I would
like to thank Dr. Ganesh Majhi for his support to me though bright and dark times, and his lessons
on doing the right thing. I thank Dr. Siddharth Ranjan, for our conversations post my TA duty of
his class of Introduction to Cognitive Science, on the big pictures of: academia, the ethics of
widespread use of generative models, and doing something purely out of passion and ambition.
I would like to thank Dr. Taranjit Kaur for her tireless efforts to make our Cognitive Engineering
laboratory run seamlessly, without which I wouldn’t have learned so much about so many
instruments.

I would like to thank Dr. Suman Saha without whom my thesis and research work would have
been incomplete. Especially for his constant guidance though all of the pipeline of preprocessing,
data analysis and most importantly how to build the figures to best represent the results. I thank
Dr. Demian Battaglia for his detailed explanation of the velocity of dynamic functional
connectivity framework and suggestions on future directions and analysis. I would like to thank
Dr. Bhavna Bajpai for her expert suggestions and guidance on several aspects of my research.

I would like to thank my father Gobinda Nath Dhara, my mother Lipika Dhara, my brother Sidhanta
Dhara, and Biscuit for their constant support and care that made my life possible.

I would like to thank Shreya Deb and MD Shaheen Perwez, for accompanying me with my MSR
journey from the start to the end, not as colleagues but as a family. I would like to thank Rahul
Sinha and Somdatta Paul for teaching me how to enjoy and celebrate my wins, and how to navigate
several aspects of human life. I would like to thank Akash Banerjee for his lessons on philosophy
of life. I would like to thank Prajwal Kajare for our random cycling trips and accompanying me
through late night lab work sessions. I would like to thank Shruti Vatsa for several lessons and
conversations, on the field of neuroscience both in industry and academia, and making me start
playing badminton. I would like to thank Avni Anand for her constant help through multiple
conversations on our career and interpersonal development. I would like to thank all of our
labmates, department students, and many other who have directly or indirectly helped me in my
MSR journey and in my career in neurosciences.

                                                                                                           Swatantra Dhara
                                                                                             M. S. by Research Student

                                                                      4
Abstract                                                                                Contents
Declaration
Certificate                                                                                      page
Acknowledgements                                                                                      I
                                                                                                     II
                                                                                                     III

                                                                                                     IV

Contents                                                                                                   V-VI
List of Figures                                                                                           VII-IX
List of Tables
List of Symbols                                                                                               X
List of Abbreviations                                                                                        XI
                                                                                                             XII

Chapter 1: Introduction

1.1 Brain as a predictive Machine                                                                         1

1.2 Brain States and Transitions                                                                          1

1.3 Functional Connectivity                                                                               2

1.4 Dynamic Functional Connectivity and it’s Speed                                                        2-3

1.5 Age Associated Cognitive Change                                                                       3-4

Chapter 2: Literature Review

2.1 From Static to Dynamic Analysis of Functional Connectivity                                            5-6

2.2 Event Segmentation Dynamics and Boundary-Triggered Neural Reconfiguration with Age                    6-7

2.3 Subnetwork Specific Dynamics                                                                          7

Chapter 3: Methods

3.1 Data Collection and Preprocessing                                                                     8-9

3.1.1 Participant Information                                                                             8

3.1.2 Data Acquisition and Experimental Paradigm                                                          8

3.1.3 Preprocessing and Denoising                                                                         8

3.1.4 Parcellation and Time Series Extraction                                                             8

3.1.5 Cohort Division                                                                                     9

3.2 Velocity of Dynamic Functional Connectivity (vdFC) Calculation                                        10

3.3 vdFC Calculation from Phase Randomized Surrogates                                                     10-11

3.4 Median vdFC Calcualtion from Binned vdFC Distributions                                                11

Chapter 4: Results                                                                                        12-20
 4.1 Global vdFC Slowing Down With Age                                                                       12
          4.1.1 Age-Related Changes in Median vdFC Speed Across Timescales                                   12
          4.1.2 vdFC median slows down with age and coherent phase randomized surrogates but not for
          incoherent phase randomized surrogates                                                          14-15
          4.1.3 vdFC slows down with key developmental age groups (Young, Middle age and Old)             15-16
          4.1.4 Median vdFC slowing down with age is consistent in single window based results
          4.1.5 vdFC slowing significant for old age groups for empirical and coherent phased randomized     18
          surrogates but not for incoherent phase randomized surrogates
          4.1.6 vdFC slowing down with older ages significant across all tasks and temporal windows.         19
 4.2 vdFC Subnetwork Results
          4.2.1 vdFC subnetwork results for median vdFC comparisons for three age groups                    20
          4.2.2 Hierarchical Sensitivity to Aging Across Functional Networks                                 21
          4.2.3 Age-Related Network Based Slowing of vdFC Distributions
                                                                                                               21
                                                                      5
Chapter 5: Discussions
 5.1 Age-Related Slowing of vdFC: Convergence with the Chronnectomics Framework
 5.2 Scale-Dependent Attenuation of Age Effects from Sort Windows
 5.3 Task-Dependent Modulation of Age-Related vdFC Slowing
          5.3.1 Resting State as the Most Sensitive Condition
          5.3.2 Movie Watching and the Compensatory Role of Naturalistic Stimuli
          5.3.3 The Sensorimotor Task: Structured but not Externally Continuous
 5.4 Validation via Phase-Randomized Surrogates
 5.5 Network-Specific Hierarchical Sensitivity to Ageing
          5.5.1 Higher-Order Cognitive Networks: DMN and FPN
          5.5.2 Intermediate Networks: SMN, Limbic, and Subcortical
          5.5.3 Sensory/Cerebellar Networks: Relative Resilience and Task-Dependent Compensation
 5.6 Temporal Dedifferentiation and the Blurring of Neural Event Structure
 5.7 Implications for vdFC as a Lifespan Biomarker
 5.8 Limitations and Considerations
 5.9 Future Directions

Supplementary                                                                                        29
                                                                                                     29
  S1 Supplementary Figure: Distribution of velocity of dynamic functional connectivity (vdFC)        30
          across three distinct cognitive states and age groups for medium window(W~15-60s)       30-32

 S2 Supplementary Figure: Distribution of velocity of dynamic functional connectivity (vdFC)
          across three distinct cognitive states and age groups for long window(W~60-210s)

 S3 Supplementary Figure: Distribution of velocity of dynamic functional connectivity (vdFC)
          across three distinct cognitive states and age groups for medium window(W~15-60s)

 ST1 Supplementary Table1: Region of Interest information for each subnetwork

References                                                                                        33-34

            6
   List of Figures

Figures Title                                                                                                page
                                                                                                                 3
   1.1 Functional Connectivity Calcualtion: (a) Example fMRI time series from multiple brain
            regions over 193 TRs (Repetition Times). Each colored line represents the signal intensity          10
            from a single region. (b) The anatomical locations of the brain regions of interest, shown          10
            on standard coronal and sagittal brain templates. (c) A static functional connectivity matrix        11
            illustrating the Pearson correlation between the time series of the different brain regions.
            The color bar indicates the correlation strength, with warmer colors (reds) representing            13
            higher positive correlations.                                                                       13
                                                                                                                15
   3.1 CONN’s Standard Preprocessing Pipeline: The slices in green represent structural scans and               16
            the slices in dark grey represent functional scan.                                                  17

  3.2 Automated Anatomical Labelling 2 atlas’s brain regions. The left and right hemispheres are
            shown with “L” & “R” texts. The fixation cross is not shown for the coordinates.

  3.3 Functional Brain Networks and Regions of Interest (ROIs): (A) Spatial maps of the seven
            functional brain networks investigated: Default Mode Network (DMN), Fronto-Parietal
            Network (FPN), Sensori-Motor Network (SMN), Visual Network (VN), Limbic, Subcortical,
            and Cerebellum. Each network is displayed on a 3D brain rendering, with distinct
            colors representing different sub-regions. (B) The specific Regions of Interest (ROIs) that
            define each of the seven networks. The ROIs are displayed as spheres on a transparent
            brain surface, with labels indicating their anatomical location. Picture taken from Saha et
            al., 2026, bioRxiv, doi:10.1101/2026.01.16.699865.

   4.1 Scatter plots showing the relationship between age (x-axis, in years) and vdFC median
            values (y-axis) across three mental states (Rest, SMT, Movie; rows) and three window sizes
            (Short, Medium, Long; columns). Each plot displays individual data points with fitted linear
            regression lines. Pearson correlation coefficients (r) and p-values are reported for each
            combination. All correlations are negative, ranging from r = -0.479 (REST, Short) to r = -
            0.173 (SMT, Long), with all p-values < 0.0001.

  4.2 Bar plots displaying Spearman's rank correlation coefficient (rho) values between age and
            vdFC across three window sizes (Short, Medium, Long; panels) and three mental state
            conditions (Rest, SMT, Movie; x-axis groupings). Each condition shows three bars
            representing three data types: Incoherent (green), Coherent (blue), and Empirical (pink).
            The y-axis ranges from -0.6 to 0.2. Values are displayed for all combinations of window size
            and condition.

  4.3 Distribution of vdFC median values across three age groups (Young, Middle, Old) and three
            window sizes (Short, Medium, Long). Rows represent different mental states: resting state
            (REST), movie watching (MOVIE), and sensorimotor task (SMT). Horizontal lines above
            each group of distributions indicate statistically significant pairwise comparisons with
            Kolmogrov-Smirnov test, FDR corrected with Benjamini-Hochberg (* p < 0.05, ** p < 0.01,
            *** p < 0.001).

  4.4 Distribution of vdFC median values across three age groups (Young, Middle, Old) and three
            window sizes (Short, Medium, Long) from incoherent phase randomization. Rows
            represent different mental states: resting state (REST), movie watching (MOVIE), and
            sensorimotor task (SMT). Horizontal lines above each group of distributions indicate
            statistically significant pairwise comparisons with Kolmogrov-Smirnov test, FDR corrected
            with Benjamini-Hochberg (* p < 0.05, ** p < 0.01, *** p < 0.001).

  4.5 Median vdFC value with age plot for resting state from single window vdFC results
            (W=6TR, 1TR=1.97s). (Left) Scatter plot showing mean vdFC values plotted against age
            with fitted linear regression line. (Right) Violin plots with overlaid box plots displaying the
            distribution of mean vdFC across three age groups: Young, Middle, and Old. Horizontal
            lines with significance markers indicate pairwise Kolmogrov-Smirnov comparisons (* p <
            0.05, ** p < 0.01, *** p < 0.001). This visualization highlights a clear "slowing down" of
            neural dynamics, as evidenced by the downward shift in median values (represented in the
            box plots) and the changing distribution shapes (represented by the density clouds).

7
4.6 Age-related decline in vdFC values during naturalistic movie-watching                         17

task, demonstrating that the "slowing down" of neural connectivity transitions persists

even during complex sensory stimulation. Utilizing a sliding window size of 6 TRs

(approximately 14.82 seconds per window, with TR = 2.47s), the analysis reveals a

significant negative correlation between age and mean vdFC (Pearson r = -0.326, p =

1.92x10^-17), as shown in the left scatter plot. The right raincloud plot categorizes these

dynamics into Young, Middle, and Old age groups, displaying a progressive downward shift

in median vdFC values and a increased spread. Despite the increased cognitive demand and

different temporal resolution compared to the resting state (TR = 1.97s), all group

comparisons marked by triple asterisks (***) remain highly significant at p < 0.001.

4.7 Age-associated decline in mean vdFC during a sensorimotor task. The left panel displays a     18

scatter plot illustrating a robust negative correlation (Pearson r = -0.399, p = 4.20 times 10^-

26) between age and the variance of dynamic functional connectivity, signifying that neural

flexibility decreases linearly across the adult lifespan. The right raincloud plot categorizes

these data into Young, Middle, and Old age groups, showing a progressive downward shift

in median connectivity variance and a narrowing of density distributions. All group

comparisons marked by triple asterisks (***) remain highly significant at p < 0.001.

4.8 Probability Density Functions Comparing the Distribution of Velocity of Dynamic Functional    19

Connectivity (vdFC) Across Three Distinct Scenarios: Empirical, and two phase randomized

surrogates Coherent and Incoherent. This is further broken down by age groups: Young

(18-44), Middle (45-65), and Old (66-88). The top "Empirical" panel represents real-world

brain data, showing subtle shifts in connectivity variability as a function of age. The middle

"Coherent" panel serves as a null model where phase randomization preserves the power

spectra between brain regions, resulting in a distribution that closely mimics the empirical

data. In contrast, the bottom "Incoherent" panel displays the results of independent phase

randomization, which destroys the spatial relationships between regions.

4.9 Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct      20

cognitive states and age groups for short window(W~6-15s). Frequency distributions of

vdFC are presented for Rest (top), Movie-watching (middle), and Sensorimotor Task (SMT;

bottom) conditions. Data are stratified across three age cohorts: Young (18–44 years; blue

line), Middle (45–65 years; orange line), and Older (66–88 years; red line) adults.

4.10 Median dynamic functional connectivity (vDFC) across brain networks and age groups           22

during different task conditions. Violin plots display the distribution of median vDFC values

for seven functional brain networks (DMN, VN, Limbic, Subcort, FPN, SMN, and

Cerebellum) across three age groups (Young [blue], Middle [yellow], and Old [pink]) during

three conditions: resting state (REST), movie watching (MOVIE), and sensorimotor task

(SMT). Statistical significance of age-group differences is indicated by asterisks (* p < 0.05,

** p < 0.01, *** p < 0.001). Overall, the results demonstrate widespread age-related

changes in dynamic functional connectivity across multiple brain networks that are

modulated by task engagement level, with generally higher vDFC in younger compared to

older adults

4.11 vdFC values across brain networks and age groups during different task conditions. Violin    22

plots display the distribution of median vdFC values for seven functional brain networks

(DMN, VN, Limbic, Subcort, FPN, SMN, and Cerebellum) across three age groups (Young

[blue], Middle [yellow], and Old [pink]) during three conditions: resting state (REST), movie

watching (MOVIE), and sensorimotor task (SMT). Statistical significance of age-group

differences is indicated by asterisks (* p < 0.05, ** p < 0.01, *** p < 0.001). Overall, the

results demonstrate widespread age-related changes in dynamic functional connectivity

across multiple brain networks that are modulated by task engagement level, with

generally higher vdFC in younger compared to older adults

S1 Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct       29

cognitive states and age groups for medium window(W~15-60s). Frequency distributions

of vdFC are presented for Rest (top), Movie-watching (middle), and Sensorimotor Task

(SMT; bottom) conditions. Data are stratified across three age cohorts: Young (18–44

years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red line) adults.

The vdFC metric quantifies the temporal variability of functional connectivity at the voxel

level, with distributions displayed along the normalized vdFC axis (0–1). Across all

conditions, the distributions demonstrate age-dependent effects on dynamic connectivity

              8
patterns, with notable variations in peak frequency and distribution shape, suggesting age-

related differences in the stability and flexibility of functional brain networks across task-

related and resting-state conditions.

S2 Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct      29

cognitive states and age groups for long window(W~60-210s). Frequency distributions

of vdFC are presented for Rest (top), Movie-watching (middle), and Sensorimotor Task

(SMT; bottom) conditions. Data are stratified across three age cohorts: Young (18–44

years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red line) adults.

The vdFC metric quantifies the temporal variability of functional connectivity at the voxel

level, with distributions displayed along the normalized vdFC axis (0–1). Across all

conditions, the distributions demonstrate age-dependent effects on dynamic connectivity

patterns, with notable variations in peak frequency and distribution shape, suggesting age-

related differences in the stability and flexibility of functional brain networks across task-

related and resting-state conditions.

S3 Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct      30

cognitive states and age groups for medium window(W~15-30s). Frequency distributions

of vdFC are presented for Rest (top), Movie-watching (middle), and Sensorimotor Task

(SMT; bottom) conditions. Data are stratified across three age cohorts: Young (18–44

years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red line) adults.

The vdFC metric quantifies the temporal variability of functional connectivity at the voxel

level, with distributions displayed along the normalized vdFC axis (0–1). Across all

conditions, the distributions demonstrate age-dependent effects on dynamic connectivity

patterns, with notable variations in peak frequency and distribution shape, suggesting age-

related differences in the stability and flexibility of functional brain networks across task-

related and resting-state conditions.

                                       9
Table Title                                              List of Tables
  S1 Region of Interest information for each subnetwork
                                                                         page
                                                                            33

10
                                               List of Symbols

Symbol Description

������  Design Seismic Horizontal Coefficient

α   Type I error rate

                                           11
List of Abbreviations

Abbreviation Full form

FC    Functional Connectivity
vdFC  Velocity of Dynamic Functional Connectivity
SMT   Sensorimotor Task
DFA   Detrended Fluctuation Analysis
K-S   Kolmogorov-Smirnov

                        12
                                                   1

                                                              Introduction

1.1 Brain as a Predictive Machine

The world around us happens at a very fast pace. While all the happenings arise from multiple
generative processes which have definite equations. We only get access to snippets of this world
through data samples which are taken in through our sensory systems. The brain makes an active
model of the world based on the information it accumulates over time [Friston, K. (2010)]. For
example, when you watch someone perform a repetitive, goal-directed task, such as making a
pout to blow a birthday candle at a birthday party, your brain expects the following scenes such
as the birthday candle to being put off and everyone clapping after the event. If before the
celebrated person has put off the candle, someone makes a loud burst by popping a balloon, you
would be surprised, and your immediate future prediction of blowing of the candle would be
changed and thinking why the guy would do such a thing. This error triggers a gating mechanism
that resets the internal representation and initiates the construction of a new event model (e.g.,
"expecting the guy’s explanation"). Thus, the models that the brain builds are always getting
updated as there is an active inference making process to predict the future and take necessary
actions [Friston, K. (2010)]. Hence at any point in time the brain processes to – 1) Building of a
model of the world, and estimation of how the environment might reveal itself in the next
timepoint. 2) Planning of actions and their potential rewards based on the future. 3) Updating the
models when something significant happens, that changes our estimation of the world.

1.2 Brain States and Transitions

The human brain perceptually reconfigures itself based on incoming information. The neurons
change their firing pattern based on the information processing.

         Brain states are conceptualized as stable patterns of neural activity maintained over
specific time intervals. For example, let’s say we record your brain activity while you sleep and
stay awake, for a week. If we average the whole brain’s activities during sleep and during awake
separately, those two would be very different from each other. We record another sleeping
activity and that will be very similar to the previously recorded brain activity during sleep. Now
if we shift to brain regions, and look at their activity, some regions may show faster shifts of
sustained activity while some other regions others may not. Thus, brain states differ at spatial
and temporal scales. This is organized into a hierarchical structure across the cortex. Lower-level
sensory areas, such as the visual cortex (V1), operate on short timescales (lasting only a few
seconds) to rapidly encode and process incoming perceptual features. Higher-level associative
regions, such as the medial prefrontal cortex (mPFC) and angular gyrus, demonstrate longer state
durations (often 30 seconds or more) [Baldassano et al., 2017], [Geerligs et al., 2021]. These
extended states allow the brain to integrate and accumulate information over longer periods,
leading to narrative comprehension and the creation of complex mental models.

         However, brain states are defined as the continuously evolving dynamics of widespread
networks characterized by condition-dependent self-organization, alternating between stable,
"quasi-stable," and transient arrangements. To move beyond mere correlational descriptions, a
mechanistic framework is required that characterizes these states in terms of their underlying
causal mechanisms and dynamical complexity.

                                                                      1
1.3 Functional Connectivity

Functional connectivity (FC) represents the coactivation pattern of brain regions or statistical
dependence between neural activity patterns in distinct brain regions. FC is measured by getting
timeseries data from neuroimaging techniques like functional MRI (fMRI), EEG, or MEG, and
applying statistical methods such as Pearson correlation to reveal how widely separated areas of
the brain coordinate dynamically during rest, tasks, or cognitive processes. FC can unravel
functional networks involved during tasks or cognitive states, for example, the default mode
network involved in introspection or the salience network for attention shifts. For each pair of
regions (say region A and region B), we take their fMRI (or EEG/MEG) time courses over the
whole scan. We then calculate correlation measures such as the Pearson correlation coefficient
between these two-time courses’ values. This correlation tells us how strongly and in what
direction the two regions’ activity levels are related: values close to +1 mean they are positively
correlated; values close to −1 mean they are negatively correlated or one goes up when the other
goes down; values near 0 mean almost no linear relationship. We do this for every possible pair
of regions in the brain to end up with a square matrix which is called the FC matrix where each
entry is just the Pearson correlation between the two regions. This matrix is then treated as a
representation of the brain’s functional network, showing which regions are more tightly
connected in terms of their synchronized fluctuations over time.

1.4 Dynamic Functional Connectivity and it’s Speed

While FC is efficient in understanding and extracting network functionality during the duration
of the tasks, the connectivity pattern may be more flexible than that. Static FC assumes fixed
correlations, not being able to reveal subtle fluctuations or transition of activity from one state to
another. Dynamic Functional Connectivity(dFC), which is also known as time varying FC,
captures the fluctuations by using a sliding window approach. First, the full time series of each
brain region is divided into small windows (for example, 30–60 seconds long), and the windows
are shifted forward by a few time points at a time. Within each window, the Pearson correlation
is computed for all region pairs, giving a separate functional connectivity matrix for that time
window. As the window slides over time, you obtain a sequence of correlation matrices, each
representing the functional connectivity pattern at that moment. These matrices can then be
concatenated into a time‑varying network, from which you can study how connections wax and
wane over time, characterize transient network states, or cluster similar connectivity patterns
across windows. The window length and step size are key parameters: shorter windows capture
faster fluctuations but are noisier, while longer windows are smoother and more like “static”
connectivity. dFC is a more sensitive marker for developmental changes, aging, and pathologies
than time-averaged FC.

         Building on the sliding window approach, velocity of dynamic functional connectivity
(vdFC) quantifies the rate at which brain connectivity activity traverses the high-dimensional
space of possible network configurations. This is defined by vdFC(t) = 1 – corr(FC t, FC t+������),
where ������ represents the temporal offset, this metric measures the representational distance
between connectivity patterns at consecutive moments to determine how fast the brain is
reconfiguring its network [Battaglia et al., 2020]. This perspective treats neural activity not as a
series of jumps between fixed states, but as a continuous stream where the flow is characterized
by a stochastic walk with heterogeneous speeds. These dynamics consist of periods of relative
stability called "dFC knots" where configurations linger, intertwined with rapid "dFC leaps"
where the network quickly morphs into a new pattern. Empirical vdFC distributions deviate
significantly from stationary or uncorrelated random null models, exhibiting non-Gaussian
profiles and long-range correlations which is quantified by detrended fluctuation analysis (DFA).
Because this speed represents the connectome's nimble ability to reorganize, it serves as a
sensitive biological marker of neural efficiency.

                                                                      2
Figure 1.1: Functional Connectivity Calcualtion: (a) Example fMRI time series from multiple brain regions over 193
TRs (Repetition Times). Each colored line represents the signal intensity from a single region. (b) The anatomical
locations of the brain regions of interest, shown on standard coronal and sagittal brain templates. (c) A static
functional connectivity matrix illustrating the Pearson correlation between the time series of the different brain
regions. The color bar indicates the correlation strength, with warmer colors (reds) representing higher positive
correlations.

1.5 Age Associated Cognitive Changes

Cognitive aging is a complex process characterized by a heterogeneous pattern of change across
various structural and functional domains. While the phrase "cognitive decline" is often used
broadly. Aging does not involve a uniform loss of function. Instead, it is defined by a distinct
divergence between fluid intelligence, the ability to process new information, solve novel
problems, and maintain processing speed, and crystallized intelligence, which encompasses
accumulated knowledge, vocabulary, and expertise [Salthouse et al., 2010]. While fluid abilities
typically begin a gradual decline in early to mid-adulthood, crystallized abilities often remain
stable or even improve well into the seventh decade of life.

The primary drivers of these changes are linked to structural and neurochemical alterations,
particularly in the prefrontal cortex and the hippocampus, which are susceptible to volume loss
[Buckner et al., 2004]. Physiologically, this often involves reduced white matter integrity and a

                                                                      3
fundamental slowing of the central nervous system, a phenomenon known as the processing
speed theory [Salthouse et al., 1996]. This theory posits that as the brain takes longer to perform
basic operations, high-level functions like working memory become taxed because early
information may be lost before later processing is complete.

                                                              …

                                                                      4
                                                   2

                                                       Literature Review

2.1 From Static to Dynamic Analysis of Functional Connectivity

The study of brain activity has evolved from time averaged static representations to the
"chronnectome" framework, which emphasizes time varying network connectivity changes
essential for ongoing cognition [Calhoun et al., 2014], [Battaglia et al., 2020]. Previous research
relied heavily on these grand averages of resting-state networks, which often mistook temporal
variability for inter-subject differences and lost the itinerant nature of neuronal coordination
[Barttfeld et al., 2015], [Kringelbach et al., 2020]. Current perspectives define "brain states" as
stable patterns of neural activity maintained over specific intervals as the brain navigates a multi-
stable attractor landscape governed by cognitive demands [Kringelbach et al., 2020], [Sastry et al.,
2023]. This navigation is conceptualized as a stochastic walk where the network states transverses
through a high-dimensional space of potential network configurations. The states alternates
between slow and stable “dFC knots” and rapid reconfigurations called "dFC leaps" [Battaglia et
al., 2020], [Lombardo et al., 2020]. While static functional connectivity provides a map of the
brain's wiring, dynamic functional connectivity (dFC) captures the structured fluctuations that
correlate better with behavioral and cognitive performance. A primary hallmark of healthy aging
is a measurable reduction in the speed of this network reconfiguration (vdFC speed), as older
adults spend longer durations in stable dFC knots and demonstrate a reduced capacity for rapid
state transitions across both resting-state and task conditions [Battaglia et al., 2020]. This age-
associated slowing of vdFC speed serves as a highly sensitive biomarker for cognitive decline
than traditional static connectivity measures [Battaglia et al., 2020], [Deco et al., 2014], [Lombardo
et al., 2020].

This restructuring of the brain's dynamic repertoire is further defined by temporal
dedifferentiation, a process wherein the hierarchical organization of neural state durations is
fundamentally altered [Lugtmeijer et al., 2025], [Henderson et al., 2025]. While the healthy brain
maintains a temporal processing hierarchy where lower-level sensory areas operate on short
timescales (seconds) and higher-order associative regions maintain longer states (30+ seconds),
aging causes these states to become globally longer and less distinct [Lugtmeijer et al., 2025].
This "blurring of time" is driven by a weakening of state boundary strength, meaning the neural
reconfiguration patterns between successive states become more similar with age.
Consequently, older adults exhibit a reduced ability to differentiate between successive
experiences, leading to a loss of dynamic complexity in the dFC stream that is increasingly
replaced by randomness [Battaglia et al., 2020], [Lugtmeijer et al., 2025]. Older adults show
heightened neural variability and unstable state transitions in regions like the lateral
orbitofrontal cortex, reflecting a sub-optimal computation of uncertainty [Gargi, et al. 2023].

The temporal stability of these dynamics is significantly modulated by the individual's mental
state, with stability peaking during discrete sensorimotor tasks (SMT), followed by continuous
movie watching, and reaching its lowest point during unconstrained resting state [Sastry et al.,
2023]. During task conditions, cognitive constraints force the brain to visit a limited repertoire of
task-specific stable states for longer durations, whereas the resting state involves a global
exploration of a widespread multistable dynamic repertoire [Sastry et al., 2023]. At the

                                                                      5
subnetwork level, the sensorimotor network (SMN) has been identified as a primary driver of
whole-brain resting-state stability across the lifespan, exhibiting a U-shaped curve that reflects
peak reconfiguration flexibility in middle age [Sastry et al., 2023]. In contrast, higher-order
cognitive systems such as the Default Mode Network (DMN) and frontoparietal control
network (FPCN) show persistent age-related slowing across all conditions that is not easily
compensated for by external task structure [Sastry et al., 2023], [Geerligs and Campbell, 2018].

Naturalistic movie watching studies has revealed that while younger adults show high
intersubject synchronization (ISS) during shared narratives, older adults exhibit increased
idiosyncrasy, where their neural responses becoming more individualistic and as well very
random [Geerligs and Campbell, 2018], [Campbell et al., 2015]. These synchrony declines are most
pronounced in the Fronto-Parietal Control Network (FPCN), medial temporal lobe (MTL), and
medial prefrontal cortex (mPFC). This often correlates with deficits in attentional control and
processing speed [Geerligs and Campbell, 2018]. In specific regions like the lateral orbitofrontal
cortex (lOFC), older adults demonstrate heightened neural variability and unstable latent state
transitions during emotional scenes [Gargi et al., 2023]. This instability reflects a sub-optimal
computation of uncertainty around emotional valence, which distorts affective profiles and
further contributes to the idiosyncratic nature of neural experience in older age [Gargi et al., 2023].

The aging brain also demonstrates impairments in neural event segmentation, particularly at the
transitions between meaningful events [Zacks et al., 2007], [Reagh et al., 2020]. Older adults show
a marked and disproportionate decline in boundary-evoked activity within the posterior
hippocampus (pHPC) and the posterior medial (PM) network regions like the angular gyrus
[Reagh et al., 2020]. This reduction in boundary sensitivity is a sensitive marker for age-related
episodic memory impairment and may be an early indicator of preclinical Alzheimer’s disease:
as PM network dysfunction often precedes amyloid accumulation [Reagh et al., 2020]. These
dynamic changes are accompanied by a loss of hemispheric and long-axis specialization in the
hippocampus, characterized by reduced contralateral connectivity and increased coupling
between the anterior hippocampus and cognitive control networks. This pattern is associated
with poorer memory performance rather than successful compensation [Fenerci et al., 2024],
[Ritchey et al., 2015]. Higher functional connectivity between the pHPC and PM network
specifically at an event’s offset is critical for stable memory retention, this mechanism becomes
increasingly compromised with age.

2.2 Event Segmentation Dynamics and Boundary-Triggered Neural Reconfiguration
with Age

Central to understanding these dynamics is the concept of event segmentation, where the brain
parses continuous experience into meaningful internal models to predict upcoming states and
guide goal-directed actions [Zacks et al., 2007]. These neural states are organized into a temporal
processing hierarchy across the cortex; lower-level sensory regions exhibit short state durations
of just a few seconds to process rapid perceptual features, while higher-level associative regions
like the medial prefrontal cortex maintain states for 30 seconds or more to support narrative
comprehension [Baldassano et al., 2017], [Geerligs et al., 2022]. According to Event Segmentation
Theory, transitions between these states occur when prediction error spikes which signals that
the current model no longer accurately reflects the environment [Zacks et al., 2007]. These
transitions are frequently coupled with a burst of hippocampal activity that registers the just-
concluded event into episodic memory [Ben-Yakov et al., 2018], [Reagh et al., 2020]. Despite these
attempts to map the neural basis of segmentation, a critical gap remains in understanding how
these mechanisms change across the adult lifespan, as behavioural evidence regarding age-

                                                                      6
related segmentation agreement has been notably mixed, with some studies showing preserved
abilities and others showing decline [Kurby et al., 2011], [Sargent et al., 2013], [Reagh et al., 2020].

The application of velocity of dynamic functional connectivity (vdFC) to movie watching and
event boundaries further clarifies age-associated variability by demonstrating how the brain’s
internal efficient information processing and cognitive reserve responds to narrative shifts
[Battaglia et al., 2020], [Reagh et al., 2020]. During naturalistic viewing, the brain acts as a Bayesian
learner, continuously generating event models to predict upcoming states and guide attention
[Zacks et al., 2007], [Lu et al., 2022]. Event boundaries act as triggers for neural state transitions,
which are typically marked by transient spikes in hippocampal and cortical activity that facilitate
the segmentation and encoding of discrete experiences [Baldassano et al., 2017], [Ben-Yakov et
al., 2018]. This process is critical for memory organization, as event boundaries exert a dual role:
they simultaneously enhance temporal order memory (TOM) for items within an event while
impairing memory for items that span across a boundary [Pu et al., 2022]. This segmentation
effectively chunks continuous experience into episodes that are more cohesively bound in long-
term memory [Zacks et al., 2010].

Healthy aging disrupts these organizational mechanisms through temporal dedifferentiation,
where neural state boundaries become longer and less distinct, a process that can be tracked with
high sensitivity using vdFC speed metrics [Lugtmeijer et al., 2025], [Battaglia et al., 2020].
Evidence regarding age-related behavioral differences in event segmentation remains mixed;
while some studies show a reduction in segmentation agreement for fine-grained events, others
suggest that the perception of coarse, major event boundaries remains relatively preserved across
the lifespan [Kurby et al., 2011], [Sargent et al., 2013], [Lugtmeijer et al., 2025]. However, even
when segmentation appears preserved, older adults show a marked decline in boundary-evoked
responses within the posterior hippocampus and posterior medial network (PMN), which
uniquely predicts deficits in episodic memory for complex narratives [Reagh et al., 2020]. This
age-associated memory decline is further characterized by increased neural idiosyncrasy and a
loss of dynamic complexity, as older brains increasingly occupy states of randomness rather than
structured coordination [Geerligs and Campbell, 2018], [Battaglia et al., 2020].

2.3 Subnetwork Specific Dynamics

Analyzing brain dynamics through the lens of subnetwork transitions provides a vital layer of
granularity that whole-brain measures often obscure, offering a critical compromise between
time-averaged spatial structures and global temporal variations [Lombardo et al., 2020]. While
whole-brain dynamic functional connectivity (dFC) is an effective biomarker for identifying
broad cognitive deficits affecting multiple domains simultaneously, it often lacks the sensitivity
to detect subtle, task-specific performance shifts because the rate of change is averaged across the
entire brain, causing relevant fluctuations to be buried under irrelevant network noise [Lombardo
et al., 2020]. Modular dFC speed analysis circumvents this by quantifying reconfiguration rates
independently for subnetworks that follow their own dynamics which reveals cognitive
performance in specific domains, such as sustained visual attention, robustly correlates with the
fluidity of characteristic modules like the frontoparietal network [Lombardo et al., 2020].

                                                              …

                                                                      7
                                                   3

                                                                   Methods

3.1 Data Collection and Preprocessing
3.1.1 Participants Information

We utilized a large-scale dataset from Stage 2 of the Cambridge Centre for Aging and
Neuroscience (Cam-CAN) project [Shafto et al., 2014]. A subset of approximately 700 cognitively
healthy individuals for the MRI portion of the study was used. To be eligible, participants had to
score above 25 on the Mini-Mental State Examination (MMSE), have no history of drug abuse,
meet specific hearing and vision thresholds, and be native or bilingual English speakers. The final
analysis was conducted on a cohort of 645 healthy adults spanning a lifespan of 18 to 88 years.

3.1.2 Data Acquisition and Experimental Paradigm
Functional MRI data were collected using a 3 T Siemens TIM Trio scanner equipped with a 32-
channel head coil. The study compared brain activity across three distinct conditions: Resting
State, Naturalistic Movie watching and Sensorimotor task. Resting state involved 8-minute and
40-second long session where participants remained still with their eyes closed (EPI sequence, TR
= 1970ms, TE = 30ms, flip angle = 78°, voxel size = 3x3x4.44mm). During Naturalistic Movie
Watching participants watched an 8-minute, clipped, black-and-white version of Alfred
Hitchcock’s television drama "Bang! You’re Dead," instructed to simply pay attention to the
narrative (Movie: Multi-echo EPI, TR = 2470ms, TEs = 9.4, 21.2, 33, 45, 57ms, flip angle = 78°, voxel
size = 3x3x4.44mm). The Sensorimotor Task (SMT) involved participants to press a button with
their right index finger whenever they perceived visual checkerboards or auditory tones (EPI
sequence, TR = 1970ms, TE = 30ms, flip angle = 78°, voxel size = 3x3x4.44mm).

3.1.3 Preprocessing and Denoising
fMRI data were processed with CONN Toolbox (SPM12 engine) with MATLAB batch script
[Whitfield-Gabrieli, and Nieto-Castanon, 2012]. The first four volumes of every 4-D BOLD run
(TR = 2.470 s for movie, TR = 1.970s for rest and sensorimotor task) were discarded and the
remaining images underwent (i) realignment-with-unwarping and re-centering, (ii) slice-timing
correction in descending order, (iii) ART detection of outlier volumes using 3 SD global-signal
and 0.5 mm motion thresholds, (iv) structural re-centering, (v) unified segmentation of the T1
image followed by direct MNI152 normalisation of both anatomical and functional data.
Denoising employed CONN’s linear regression framework: white-matter, CSF, six head-motion
parameters, ART scrubbing regressors, and a boxcar regressor modelling the continuous task
state were removed while simultaneously despiking, linearly detrending, and high-pass filtering
the data (0.008 Hz, regbp = 1).

3.1.4 Parcellation and Time Series Extraction
For region-of-interest (ROI) analysis, mean regional BOLD time series were estimated in 116
parcellated brain areas of the Anatomical Automatic Labelling atlas (AAL) [Tzourio-Mazoyer et
al., 2002] (available at http://www.gin.cnrs.fr/tools/aal). One of the regions in cerebellum
contained NaN values hence this ROI was removed, resulting in final ROIs count of 115.

                                                                      8
Figure 3.1: CONN’s Standard Preprocessing Pipeline: The slices in green represents structural scans and the slices
in dark grey represent functional scans.

Figure 3.2: Automated Anatomical Labelling 2 atlas’s brain regions. The left and right hemispheres are shown
with “L” & “R” texts. The fixation cross is not shown for the coordinates.

3.1.5 Cohort Division
To gather accurate insights into each stage of the adult lifespan, the whole data of n=645
participants was divided into 3 cohorts: young adults with an age range 18–44 years (n = 215
female = 50.23%, Mean age = 33.12 ± 6.98 years), middle adults with an age range 45–66 years (n
= 215, female = 52.09%, Mean age = 54.75 ± 6.17 years), old adults with an age range 66–88 years
(n = 215, female = 49.30%, Mean age = 75.55 ± 5.90 years). Each participant’s BOLD time series in
the resting state, naturalistic movie watching, and SMTs were extracted.

                                                                      9
3.2 Velocity of Dynamic Functional Connectivity Calculation

BOLD time-series from every brain region were segmented with an overlapping sliding window.
In each window we computed a functional-connectivity matrix by correlating all region pairs,
yielding an ordered sequence of connectivity snapshots (the dFC stream). Since FC matrices are
symmetric, only the upper triangle of each matrix were used. Consecutive matrices in the stream
were vectorized, and the network reconfiguration speed was calculated with the formula: vdFC
= 1 - corr[FC(t1),FC(t2)]. This distance represents the instantaneous velocity of dynamic FC. This
shows how much the network changed from one window to the next. Calculation of vdFC speeds
across the entire stream produced a time-resolved vdFC profile, where larger values indicate
faster reconfiguration of connectivity patterns. This series served as the primary measure for
comparing the speed of state transitions across age groups. The dFC related value extractions
were completed with the dFC-walk toolbox [8]. Furthermore, to check network specific speed of
transitions, we divided the brain into seven distinct brain networks: Default Mode Network
[DMN], Visual Network [VN], Limbic, Subcortical, Frontoparietal Network [FPN], and
Cerebellum and calculated vdFC values separately for those subnetworks (Figure 3.3).

Figure 3.3: Functional Brain Networks and Regions of Interest (ROIs): (A) Spatial maps of the seven functional
brain networks investigated: Default Mode Network (DMN), Fronto-Parietal Network (FPN), Sensori-Motor
Network (SMN), Visual Network (VN), Limbic, Subcortical, and Cerebellum. Each network is displayed on a 3D
brain rendering, with distinct colors representing different sub-regions. (B) The specific Regions of Interest
(ROIs) that define each of the seven networks. The ROIs are displayed as spheres on a transparent brain surface,
with labels indicating their anatomical location. Picture taken from Saha et al., 2026, bioRxiv,
doi:10.1101/2026.01.16.699865

3.3 vdFC Calculation from Phase Randomized Surrogates

To assess the statistical significance of dynamic functional connectivity (dFC) speeds, we
generated phase-randomized surrogate time series for each subject using two complementary
approaches. For incoherent phase randomization, random phase angles uniformly distributed
between −π and π were independently generated for each brain region and added to the phase
angle of the Fast Fourier Transform (FFT) of the original time series, thereby destroying both
static functional connectivity (FC) and dynamic FC. For coherent phase randomization, a single
set of random phases (conjugate symmetric to preserve real-valued output) was applied
uniformly across all regions, thus destroying dFC while preserving the original covariance
structure and static FC. Both phase-modified signals were inverse-transformed to generate
surrogate time series. The incoherent approach provides a maximally conservative null model,

                                                                     10
Figure 3.4: Calculation of velocity of dynamic functional connectivity (vdFC). (Top) Time series of percent signal
change (PSC) across the 193 time points (TRs) from 115 brain regions(AAL2 Atlas) displayed as colored lines. Two
consecutive sliding windows (W) are highlighted at different time points. (Bottom left and middle) Functional
connectivity (FC) matrices at times t1 and t2, computed from correlations between all pairs of regions within
each window. (Bottom right) Formula showing vdFC calculation as 1 minus the correlation between successive
FC matrices [vdFC = 1 - corr(FC(t1), FC(t2))].

while the coherent approach preserves spatial correlations and tests specifically for non-random
temporal dynamics. vdFC speeds were calculated for both surrogate types using identical
parameters (sliding window analysis, lag-1 correlation), allowing comparison of effects and
validation that observed results are not artifacts of temporal autocorrelation alone.

3.4 Median vdFC Calcualtion from Binned vdFC Distributions:

Median vdFC values were calculated by binning single subjects vdFC values calculated from
multiple window sizes. We had to adjust the window bins for movie watching differently since
movie watching in Cam-CAN had a TR of 2470ms. Short windows for resting state and
sensorimotor task had window range of 3-8 TR, and for movie watching it was 3-6 TR. Median
windows had window range of 8-30 TR for sensorimotor and resting state, and 7-24 for movie
watching. Long windows had a range of 31-107 TR for sensorimotor and resting state, and 25-85
for movie watching consecutively.

                                                              …

                                                                      11
                                                   4

                                                                     Results

4.1 Global vdFC Slowing Down with Age
4.1.1 Age-Related Changes in median vdFC Speed Across Timescales

Analysis of median vdFC values across the adult lifespan revealed significant negative
correlations between age across all three temporal window configurations. The magnitude of age
effects demonstrated a striking scale-dependent pattern. The shortest temporal windows (W~6-
15s) showed the strongest age-related correlations: Rest (r = −0.479, p < 0.001), Sensorimotor task
(r = −0.431, p < 0.001), and Movie (r = −0.373, p < 0.001). Medium-duration windows (W~15-60s)
showed more modest correlations ranging from r = −0.232 to r = −0.331, all significant at p < 0.001,
with Rest showing the weakest effect (r = −0.232, p < 0.001), SMT (r = −0.331, p < 0.001), and
Movie (r = −0.315, p < 0.001). The longest windows (W~60-210s) demonstrated the weakest
associations, with correlation coefficients r = −0.188, −0.173, −0.223, for Rest, Movie and SMT, all
maintaining p < 0.001 statistical significance.

         Age-related reductions in vdFC speed were observed consistently across three distinct
contexts: resting state (rest), sensorimotor task (SMT), and movie watching activity (movie). This
similarity of effect magnitudes across task contexts indicates that age-related slowing may be trait
specific and not just dependent on single task type.

         The pattern of correlation strength as a function of window followed a hierarchy: Short >
Medium > Long across all task contexts. Specifically, correlations declined from the shortest to
longest windows by an average of 52.21% (from r = −0.428 to r = −0.196). This systematic
attenuation suggests that the age-related signal was strongest when measuring rapid transitions.

4.1.2 vdFC median slows down with age and coherent phase randomized surrogates but not
for incoherent phase randomized surrogates
Coherent connectivity in short windows (W ~ 6–15 seconds) also showed strong negative
correlations with age across all tasks: resting state (r = −0.443, p < 0.001), SMT (r = −0.484, p <
0.001), and movie watching (r = −0.383, p < 0.001). Medium windows (W ~ 15–60 seconds) exhibit
moderate negative correlations: resting state (r = −0.161, p < 0.001), movie watching (r = −0.182,
p < 0.001), and SMT (r = −0.188, p < 0.001). Long windows (W ~ 60–210 seconds) display weak
negative correlations similar to empirical data: resting state (r = −0.148, p < 0.001), movie
watching (r = −0.164, p < 0.001), and SMT (r = −0.181, p < 0.001).

Incoherent phase randomized vdFC speeds results show more variability and randomness. In
short temporal windows (W ~ 6–15 seconds), it exhibits moderate negative correlations with age,
r = −0.206 (p < 0.001) for movie, r = −0.251 (p < 0.001) for rest, and r = −0.215 (p < 0.001) for SMT.
While in medium windows (W ~ 15–60 seconds) we see strong positive correlations: r = +0.232
(p < 0.001) for movie, and r = +0.274 (p < 0.001) for SMT, with the sensorimotor task showing the
strongest effect and magnitudes 2–3 times larger than in short windows. Long windows (W ≈ 60–
210 seconds) maintain these positive trends with slight attenuation—r = +0.239 (p < 0.001) for
movie, r = +0.141 (p < 0.001) for rest, and r = +0.250 (p < 0.001)

                                                                      12
Figure 4.1: Scatter plots showing the relationship between age (x-axis, in years) and vdFC median values (y-axis)
across three mental states (Rest, SMT, Movie; rows) and three window sizes (Short, Medium, Long; columns).
Each plot displays individual data points with fitted linear regression lines. Pearson correlation coefficients (r)
and p-values are reported for each combination. All correlations are negative, ranging from r = -0.479 (REST,
Short) to r = -0.173 (SMT, Long), with all p-values < 0.0001.

Figure 4.2: Bar plots displaying Spearman's rank correlation coefficient (rho) values between age and vdFC
across three window sizes (Short, Medium, Long; panels) and three mental state conditions (Rest, SMT, Movie;
x-axis groupings). Each condition shows three bars representing three data types: Incoherent (green), Coherent
(blue), and Empirical (pink). The y-axis ranges from -0.6 to 0.2. Values are displayed for all combinations of
window size and condition.

                                                                     13
4.1.3 vdFC slows down with key developmental age groups (Young, Middle age and Old)
To assess whether age-related reductions in vdFC speed shows up as separable shifts across age
groups, we conducted between-group Kolmogorov-Smirnov (K-S) tests comparing Young (18–
44 years, n=215), Middle (45–65 years, n=215), and Old (66–88 years, n=215) participants across
all conditions and temporal windows. Results were corrected for multiple comparisons using
Bonferroni correction (α = 0.001852 for 27 tests).

During rest condition at Short windows, all three age comparisons showed significant
differences, with Young versus Old producing the largest effect (K-S=0.5456, p < 0.001), Middle
versus Old (K-S=0.3411, p < 0.001), and Young versus Middle (K-S=0.2149, p < 0.001). This pattern
indicates clear separation of vdFC median values across the entire lifespan. At Medium windows,
only Young versus Old remained significant (K-S=0.2039, p < 0.001), with Middle-age showing
intermediate characteristics that do not differ significantly from either Young or Old groups. At
Long windows, Young versus Old (K-S=0.2119, p < 0.001) and Young versus Middle (K-S=0.1963,
p < 0.001) remained significant, but Middle versus Old again failed to reach significance post FDR
correction.

In contrast for SMT Condition, the pattern closely paralleled Rest, with Short windows showing
all three comparisons significant (Young vs. Old: K-S=0.4623, p < 0.001, Middle vs. Old: K-
S=0.3128, p < 0.001, Young vs. Middle: K-S=0.1952, p < 0.001). At Medium windows, two of three
comparisons reached significance (Young vs. Old: K-S=0.3623, p < 0.001; Middle vs. Old: K-
S=0.2566, p < 0.001). At Long windows, only Young versus Old remained significant (K-S=0.2126,
p < 0.001) after FDR correction.

For Movie condition all three comparisons were significant at Short windows (Young vs. Old: K-
S=0.3826, p < 0.001, Middle vs. Old: K-S=0.2435, p < 0.001, Young vs. Middle: K-S=0.2249, p <
0.001) and persisting at Medium windows (Young vs. Old: K-S=0.3543, p < 0.001, Middle vs. Old:
K-S=0.2188, p < 0.001). Notably, at Long windows, two of three comparisons remained significant
(Young vs. Old: K-S=0.2892, p < 0.001, Young vs. Middle: K-S=0.2075, p < 0.001), post FDR
correction.

Cross-Condition Pattern: The Young versus Old comparison was most significant, achieving
significance at 9 of 9 window-condition combinations, with effect sizes consistently largest at
Short windows (average K-S=0.45 at Short, 0.31 at Medium, 0.24 at Long). In contrast, Middle
versus Old comparisons showed substantial variability, with significance emerging primarily at
Short windows and diminishing at longer timescales (Long).

The raincloud plots reveal clear distributional separations at Short windows across all conditions,
with Young populations clustering at higher vdFC values, Middle populations showing
intermediate distributions with substantial overlap with both Young and Old groups, and Old
populations shifted toward lower vdFC values with increased variance. At Medium windows,
distributions show greater overlap, though Young and Old remain detectably separated. At Long
windows, the visual separation becomes more modest, with many individual data points from
Old groups overlapping with Young group values, consistent with K-S statistics showing highly
significant but smaller effect sizes.

The high significance of Young versus Old comparisons across virtually all timescales and
conditions (p < 0.001 in 7/9 cases), combined with the weaker and variable significance of
Middle-age transitions, suggests that median vdFC values provide robust, quantitative markers
of aging. The consistency of effects across behavioral contexts and the preservation of significant
Young-Old differences even at Long windows indicate that age-related network slowing is a
fundamental, scale-robust property of aging brain dynamics.

                                                                     14
Figure 4.3 : Distribution of vdFC median values across three age groups (Young, Middle, Old) and three window
sizes (Short, Medium, Long). Rows represent different mental states: resting state (REST), movie watching
(MOVIE), and sensorimotor task (SMT). Horizontal lines above each group of distributions indicate statistically
significant pairwise comparisons with Kolmogrov-Smirnov test, FDR corrected with Benjamini-Hochberg (* p <
0.05, ** p < 0.01, *** p < 0.001).

We found significant, but more random group comparisons for group based median vdFC
differences for Phase-randomized surrogates (incoherent). Although Young vs Old, age effect is
highly significant in this case as well.

4.1.4 Median vdFC slowing down with age is consistent in single window based results
Even for single window vdFC analysis (without binning multiple window’s vdFC values and
median extraction), we get significantly high age associated decline for resting state (r=-0.445, p
<0.001)(W~6TR,TR=1.97s). The analysis demonstrates that the age-associated "slowing down" of
brain dynamics is robust. This effect is further solidified by paired Kolmogorov-Smirnov (K-S)
tests used for group comparisons, which reveal that the shifts in distribution are highly significant
(p < 0.001) across all group comparisons: Young vs Middle, Middle vs old, and young vs Old.
These results collectively indicate that the transition toward less variable, more rigid neural
configurations is a fundamental characteristic of the aging resting-state connectome, maintaining
extreme statistical significance regardless of the specific temporal windowing parameters used in
the study.

         The analysis of neural dynamics during naturalistic movie-watching (TR = 2.47s) further
confirms that the age-associated "slowing down" is, task-invariant phenomenon. Utilizing a
sliding window size of 6 TRs (approximately 14.82 seconds), we observed a significant negative
correlation between age and mean vdFC (r = -0.326, p <<0.001), indicating that the brain's capacity

                                                                     15
Figure 4.4 : Distribution of vdFC median values across three age groups (Young, Middle, Old) and three window
sizes (Short, Medium, Long) from incoherent phase randomization. Rows represent different mental states:
resting state (REST), movie watching (MOVIE), and sensorimotor task (SMT). Horizontal lines above each group
of distributions indicate statistically significant pairwise comparisons with Kolmogrov-Smirnov test, FDR
corrected with Benjamini-Hochberg (* p < 0.05, ** p < 0.01, *** p < 0.001).

for flexible network reconfiguration diminishes during complex sensory integration just as it does
during rest. Paired Kolmogorov-Smirnov (K-S) tests for group comparisons established that these
age-group effects are highly significant (p < 0.001) across comparison cohorts. This consistency
across window bins and task states demonstrates that the reduction in connectivity variance is a
fundamental characteristic of the aging brain, persisting independently of the specific temporal
resolution (rest TR = 1.97s vs. movie TR = 2.47s) or the cognitive demands placed upon the
individual.

For the sensorimotor task, mean vdFC also showed age-associated decline (Pearson r = -0.399,
p<<0.001) confirming that aging limits the brain's dynamic range even when task demands
require rapid reconfiguration. While the direction of this effect is universal across all three states,
the magnitude varies: the Resting State (r = -0.445) appears most sensitive to aging, whereas
Movie Watching (r = -0.326) shows a slightly attenuated correlation, likely due to external
temporal drivers in the film that partially synchronize brain activity. Despite these variations and
differences in TR resolution, the paired K-S tests for all group conversions (Young, Middle, and
Old) remained highly significant at p < 0.001. This consistency proves that the reduction in
functional flexibility is a global neurobiological shift rather than a task-specific reaction.

                                                                     16
Figure 4.5: Median vdFC value with age plot for resting state from single window vdFC results (W=6TR,
1TR=1.97s). (Left) Scatter plot showing mean vdFC values plotted against age with fitted linear regression line.
(Right) Violin plots with overlaid box plots displaying the distribution of mean vdFC across three age groups:
Young, Middle, and Old. Horizontal lines with significance markers indicate pairwise Kolmogrov-Smirnov
comparisons (* p < 0.05, ** p < 0.01, *** p < 0.001). This visualization highlights a clear "slowing down" of neural
dynamics, as evidenced by the downward shift in median values (represented in the box plots) and the changing
distribution shapes (represented by the density clouds).

Figure 4.6: age-related decline in vdFC values during naturalistic movie-watching task, demonstrating that the
"slowing down" of neural connectivity transitions persists even during complex sensory stimulation. Utilizing a
sliding window size of 6 TRs (approximately 14.82 seconds per window, with TR = 2.47s), the analysis reveals a
significant negative correlation between age and mean vdFC (Pearson r = -0.326, p = 1.92x10^-17), as shown in
the left scatter plot. The right raincloud plot categorizes these dynamics into Young, Middle, and Old age groups,
displaying a progressive downward shift in median vdFC values and a increased spread. Despite the increased
cognitive demand and different temporal resolution compared to the resting state (TR = 1.97s), all group
comparisons marked by triple asterisks (***) remain highly significant at p < 0.001.

                                                                     17
Figure 4.7: Age-associated decline in mean vdFC during a sensorimotor task. The left panel displays a scatter plot
illustrating a robust negative correlation (Pearson r = -0.399, p = 4.20 times 10^-26) between age and the variance
of dynamic functional connectivity, signifying that neural flexibility decreases linearly across the adult lifespan.
The right raincloud plot categorizes these data into Young, Middle, and Old age groups, showing a progressive
downward shift in median connectivity variance and a narrowing of density distributions. All group comparisons
marked by triple asterisks (***) remain highly significant at p < 0.001.

4.1.5 vdFC slowing significant for old age groups for empirical and coherent phased
randomized surrogates but not for incoherent phase randomized surrogates

vdFC slows down with age, the kernel density estimation plots reveal the fundamental
distributional character of age-related changes across the age groups, Young (18–44, blue),
Middle (45–65, orange), and Old (66–88, red).

The empirical metric shows a systematic left-shift in the distribution with advancing age from
movie watching, which indicates progressive loss of network dynamical complexity. Young and
Middle adults show substantially overlapping, right-shifted distributions with modal peaks close
to 0.22, while the Old group distribution is noticeably left-shifted. The tail of the Young and
Middle distribution extends further rightward, indicating a greater proportion of high-
complexity network states in younger brains. The comparisons between all distributions pairwise
reached significant statistical significance(p<<0.001).

The Coherent phase randomized surrogates show a similar age associated left-shift, with the peak
of the Young distribution displaced rightward compared to Middle, and the Middle distribution
displaced rightward compared to Old. The Young distribution's right tail remains more extended,
indicating that younger brains achieve and maintain higher levels of rapid synchronization more
frequently. The comparisons between all distributions pairwise reached significant statistical
significance(p<<0.001) for this situation as well.

In contrast to the Coherent and Empirical metrics, the Incoherent metric shows a fundamentally
different direction of distributional change. Whereas Young and Middle distributions overlap
substantially and peak at lower incoherence values, the Old distribution is clearly right shifted.
The distributions for all age groups in the slower values shows highly overlapping.

                                                                     18
Figure 4.8: Probability Density Functions Comparing the Distribution of Velocity of Dynamic Functional
Connectivity (vdFC) Across Three Distinct Scenarios: Empirical, and two phase randomized surrogates Coherent
and Incoherent. This is further broken down by age groups: Young (18-44), Middle (45-65), and Old (66-88). The
top "Empirical" panel represents real-world brain data, showing subtle shifts in connectivity variability as a
function of age. The middle "Coherent" panel serves as a null model where phase randomization preserves the
power spectra between brain regions, resulting in a distribution that closely mimics the empirical data. In
contrast, the bottom "Incoherent" panel displays the results of independent phase randomization, which
destroys the spatial relationships between regions.

4.1.6 vdFC slowing down consistent across tasks from distributions
The kernel density distributions show across all three behavioural conditions, there is a
consistent left-shift in the vdFC distribution with advancing age, indicating systematic age-
related network slowing. In Rest, Movie, and SMT conditions alike, the Young age group (blue
line) shows a distribution with its peak positioned more towards right. The Middle-age group
(orange line) shows distribution characteristics intermediate between Young and Old, with
modal peaks around. The Old age group (red line) shows a pronounced left-shift. This stays
consistent across all tasks.

The visual consistency of this left-shift pattern across Rest, Movie, and SMT demonstrates
that age-related network slowing is a robust, task-invariant phenomenon that persists regardless
of whether the brain is in unconstrained spontaneous activity, externally driven sensory input,
or active motor task engagement. The identical directional change (Young right-shifted → Old
left-shifted) across all three conditions indicates that aging does not create task-specific network
dysfunction but rather produces a fundamental, context-independent reduction in the brain's
capacity for rapid network transitions.

         Despite the consistent directional pattern of age-related slowing across all tasks,
substantial variations emerge in the magnitude and distributional character of age effects
between the task contexts. The Rest state shows the cleanest and most prominent age-group
separation, with Young and Middle distributions showing minimal overlap, while the Old
distribution is substantially displaced leftward. The Old distribution shows not only a leftward
shift but also broadening (increased variance), suggesting that older adults during rest exhibit
both slower network transitions and less consistent speed maintenance. The Movie condition
shows similar overlap between age groups compared to Rest. There is a visible difference
between the vdFC values. The peak of the distribution is more right shifted, also the vdFC values

                                                                     19
are more broadly distributed than the other two conditions. The distributions for SMT is almost
exactly same as rest condition, than a few places in the extreme conditions.

Figure 4.9: Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct cognitive
states and age groups for short window(W~6-15s). Frequency distributions of vdFC are presented for Rest (top),
Movie-watching (middle), and Sensorimotor Task (SMT; bottom) conditions. Data are stratified across three age
cohorts: Young (18–44 years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red line)
adults.

4.2 vdFC Subnetwork Results

From our network specific vdFC analysis we found that slowing is not uniformly distributed
across functional networks but rather shows striking task specific network-specific patterns.
Analysis of seven distinct brain networks (Default Mode Network [DMN], Visual Network [VN],
Limbic, Subcortical, Frontoparietal Network [FPN], Sensorimotor Network [SMN], Cerebellum)
across three behavioral conditions (Rest, Movie, SMT) demonstrates both consistent principles
and substantial heterogeneity in aging's impact on network dynamics. We found this trend
throughout all three window bins. Following we show results for W~6-15s.

4.2.1 vdFC subnetwork results for median vdFC comparisons for three age groups
Default Mode Network (DMN): The DMN, for short windows exhibited a highly significant and
progressive decline in vdFC scores across all states. During Rest, every age group comparison
came out with extreme statistical separation: Young vs. Middle (p = 1.31 × 10-6), Middle vs. Old
(p = 1 × 10-11), and Young vs. Old (p = 5.25 × 10-27). This persisted during the sensorimotor task
(SMT) (p < 10-5 for all) and Movie-Watching (p < 10-3 for all).
Frontoparietal Network (FPN): The FPN, responsible for executive control, showed the most
dramatic sensitivity to aging during Rest, with the Young vs. Old comparison reaching a
significance of p = 7.53 x 10-40. While the Middle vs. Old decline remained robust across all
conditions (p < 10-7), the Movie-Watching task provided a unique modulation; the Young vs.
Middle transition became non-significant (p = 0.256), suggesting that naturalistic stimuli may
temporarily stabilize executive dynamics in middle age.
Sensorimotor Network (SMN): The SMN exhibited consistent slowing that was particularly
evident during active sensorimotor engagement, not very surprisingly. In the SMT condition, all
transitions were highly significant, including the Young vs. Middle (p = 3.63 x 10-6) and Middle

                                                                     20
vs. Old (p = 2.14 x 10-14) comparisons. Similar highly significant slowing was found for the
other two conditions.

Visual Network (VN): Visual dynamics demonstrated a delayed aging profile in task-based
states. During Rest, significant differences were observed across all groups, including Young vs.
Middle (p = 0.014). During both Movie-Watching (p = 0.404) and SMT (p = 0.200), the Young vs.
Middle comparison failed to reach significance.

Limbic Network: The Limbic network showed a steady decline in connectivity variance. During
Rest, significant differences were noted for Young vs. Middle (p = 2.02 x 10-6) and for Middle
vs. Old (p = 1.16 x 10-8). During Movie-Watching, the Young vs. Middle comparison was
significant (p = 5.74 x 10-4), but markedly less so than the Middle vs. Old shift (p = 2.61 x 10-4).

Subcortical Network: The Subcortical network exhibited robust age-related shifts across all
conditions. During Rest, the distributions were highly distinct for all age groups, with the
Young vs. Old comparison reaching p = 1.39 x 10-26. Notably, during the Sensorimotor Task
(SMT), subcortical dynamics remained highly stratified (Young vs. Middle: p = 1.35 x 10-7;
Middle vs. Old: p = 1.43 x 10-8).

Cerebellum: The Young vs. Old difference was extreme across all conditions (p < 10-8), the
Young vs. Middle transition was notably non-significant or marginal during Rest (p = 0.0501)
and SMT (p = 0.473). Significant cerebellar slowing was only triggered in advanced aging
(Middle vs. Old, p < 10-7)

4.2.2 Hierarchical Sensitivity to Aging Across Functional Networks
Higher-order cognitive networks, DMN and FPN showed most age-sensitive slowing down
(>35% Young-Old reduction, all three-way separations p < 0.001). Moderately age-sensitive
networks (25–30% reduction, all comparisons p < 0.001) included SMN, Limbic, and Subcortical
networks. Least age-sensitive networks (<20% reduction, Young-Middle p > 0.05 ns) were VN
and Cerebellum.

4.2.3 Age-Related Network Based Slowing of vdFC Distributions
The statistical analysis across all functional networks for the vdFC distributions reveals age-
related network slowing with very high significance levels. (p < 1×10⁻³⁰ for most comparisons
with KS test). Age-related differences in dynamic functional connectivity speeds were highly
significant across all functional networks during resting state. The default mode network (p =
1.59×10⁻⁷⁵) and visual network (p = 5.41×10⁻³¹) showed the highest statistical significance
between age groups, with the cerebellum also demonstrating significant separation (p =
3.88×10⁻³³). Young, middle-aged, and older adults exhibited statistically non-overlapping vdFC
distributions across all seven networks at rest (p < 0.001 for Young-Middle and Middle-Old
comparisons). During movie viewing, while Young-Old and Middle-Old comparisons remained
highly significant across nearly all networks (p < 0.001). While for SMT, Young-Old and Middle-
Old comparisons remained highly significant across nearly all networks (p < 0.001). The
cerebellum showed near-statistical equivalence between young and middle-aged groups (p =
0.003876), indicating that motor task engagement preserved cerebellar network dynamics in
middle age. In contrast, higher-order cognitive networks (DMN, FPN) demonstrated very high
statistical significance (p < 10⁻⁵⁰) across all age comparisons and conditions. Young-Old and
Middle-Old comparisons remain at p < 0.001 even in optimally compensatory conditions (e.g.,
VN during Movie), indicating that old age (65+) represents a fundamental, context-independent
shift in network dynamics.

                                                                      21
Figure 4.10: Median dynamic functional connectivity (vdFC) across brain networks and age groups during
different task conditions. Violin plots display the distribution of median vdFC values for seven functional brain
networks (DMN, VN, Limbic, Subcort, FPN, SMN, and Cerebellum) across three age groups (Young [blue], Middle
[yellow], and Old [pink]) during three conditions: resting state (REST), movie watching (MOVIE), and
sensorimotor task (SMT). Statistical significance of age-group differences is indicated by asterisks (* p < 0.05, **
p < 0.01, *** p < 0.001). Overall, the results demonstrate widespread age-related changes in dynamic functional
connectivity across multiple brain networks that are modulated by task engagement level, with generally higher
vdFC in younger compared to older adults

Figure 4.11: vdFC values across brain networks and age groups during different task conditions. Violin plots
display the distribution of median vdFC values for seven functional brain networks (DMN, VN, Limbic, Subcort,
FPN, SMN, and Cerebellum) across three age groups (Young [blue], Middle [yellow], and Old [pink]) during three

                                                                     22
conditions: resting state (REST), movie watching (MOVIE), and sensorimotor task (SMT). Statistical significance
of age-group differences is indicated by asterisks (* p < 0.05, ** p < 0.01, *** p < 0.001). Overall, the results
demonstrate widespread age-related changes in dynamic functional connectivity across multiple brain networks
that are modulated by task engagement level, with generally higher vdFC in younger compared to older adults

                                                              …

                                                                     23
                                                   5

                                                                Discussions

The present study investigated the velocity of dynamic functional connectivity (vdFC) as a
continuous, quantitative marker of age-related changes in whole-brain network reconfiguration
across three contexts: resting state, naturalistic movie watching, and a sensorimotor task. Using
a large, well characterized adult lifespan cohort (Cam-CAN; n = 645, 18–88 years), we
demonstrated that the speed of network activity transitions declines with age, regardless of the
ongoing cognitive state. This chapter situates these findings within the broader theoretical
frameworks of chronnectomics and temporal dedifferentiation, interprets the scale and
taskdependent modulation of the age effect, discusses the network-specific hierarchical
sensitivity revealed by subnetwork analyses, and addresses the methodological controls
provided by phase-randomized surrogates. The implications for the study of cognitive ageing,
the limitations of the current approach, and directions for future work are considered.

5.1 Age-Related Slowing of vdFC: Convergence with the Chronnectomics
Framework

Our fundamental finding of this thesis is that vdFC values decreases with age across all
conditions and temporal scales, which supports the chronnectomics framework proposed by
Calhoun et al. (2014) and Battaglia et al. (2020). Within this framework, healthy brain
function is characterized not by fixed functional connectivity states but by a continuous
stochastic walk through a high-dimensional space of potential network configurations.
Which is punctuated by alternating epochs of relative stability (“dFC knots”) and rapid
reconfiguration transients (“dFC leaps”). The present results confirm that this walk slows
appreciably with advancing age not only during resting and sensorimotor states as shown
by Battaglia et al. (2020) but for movie watching as well.

The progressive slowing of vdFC with age is likely linked to several well-documented
neurobiological changes that accompany normal ageing. Global structural deterioration of white-
matter tracts happens in multiple pathways, particularly in the fronto-parietal and fronto-
hippocampal reduced axonal conduction velocity and inter-regional synchrony is seen (Salthouse
et al., 1996; Buckner et al., 2004). Reduced GABAergic inhibition in ageing cortex weakens the
precision of neural predictions, blurring the sharp state boundaries that normally generate rapid
reconfiguration transients [Lugtmeijer et al., 2025; Lalwani et al., 2025]. The processing speed
theory of cognitive ageing [Salthouse, 1996] maps cleanly onto the dFC-walk metaphor: as each
elementary neural operation takes longer, the connectome’s capacity for rapid state-to-state
transitions is slowed.

5.2 Scale-Dependent Attenuation of Age Effects from Sort Windows

A key quantitative observation of this study is the inverse relationship between temporal
window size and the strength of age-related vdFC correlations, across all three task
conditions. Correlations were strongest at short windows (W ~ 6–15s; mean |r| ~ 0.43),
intermediate at medium windows (W ~ 15–60 s; mean |r| ~ 0.29), and weakest at long
windows (W ~ 60–210 s; mean |r| ~ 0.19), representing an average attenuation of
approximately 52% from shortest to longest window. This gradient has a straightforward

                                                                     24
neurophysiological interpretation grounded in the temporal processing hierarchy of the
cortex.

Short temporal windows preferentially capture fast, transient connectivity fluctuations. Long
windows, by contrast, capture sustained, slowly evolving connectivity patterns that more closely
approximate the time-averaged functional connectivity (static FC). The preserved, though still
significant, age effects at long windows indicate that even the sustained connectivity envelope is
affected by ageing, but that the primary locus of degradation is at rapid timescales.

Clinically, the finding suggests that short-window vdFC metrics may serve as more sensitive
early biomarkers of age-related cognitive decline than conventional static FC or long-window
dFC measures a possibility that warrants prospective validation in longitudinal cohorts and in
individuals at risk for neurodegenerative disease.

5.3. Task-Dependent Modulation of Age-Related vdFC Slowing
5.3.1 Resting State as the Most Sensitive Condition

Among the three conditions, resting state consistently yielded the strongest age-vdFC
correlations (e.g., r = −0.479 at short windows) and the clearest distributional separation
between age groups (Young vs. Old: K-S = 0.5456 at short windows). These results follow
the practicality that during rest, the brain’s network dynamics are entirely endogenously
generated and free to move in any direction, making them maximally sensitive to intrinsic
neurobiological deterioration. Without external stimuli to stabilize or drive connectivity
patterns, the capacity for rapid reconfiguration in older adults is reduced.

5.3.2 Movie Watching and the Compensatory Role of Naturalistic Stimuli
The naturalistic movie-watching condition produced age correlations that were
systematically attenuated relative to rest (e.g., r = −0.373 vs. −0.479 at short windows), the
continuous complex stimuli partially synchronize brain activity across age groups and
thereby partially masking the underlying intrinsic slowing compared to rest for the median
vdFC values. Importantly, however, the movie condition produced the most sustained
group-level differences across window sizes especially for Young–Old comparisons. The
maintained significance even at long windows in the movie condition likely reflects the
film’s rich event structure triggers vdFC fluctuations across the entire scan duration and
causes a direct separation for the Young and the Old group.

5.3.3 The Sensorimotor Task: Structured but not Externally Continuous
The sensorimotor task (SMT) produced intermediate age effects between rest and movie
watching (r = −0.431 at short windows), which reflects its hybrid nature of goal-directed
structure on neural dynamics, but the discrete button-press events do not provide the
continuous narrative temporal scaffolding of the naturalistic stimuli such as Hitchcock film.
When the task event rate is low, inter-event intervals resemble brief resting-state epochs,
preserving sensitivity to intrinsic age-related slowing. The structured nature of the task
effects the dynamic configurations observed during rest, consistent with the task imposing a
“cognitive constraint” that compresses the dynamic repertoire (Sastry et al., 2023).

5.4 Validation via Phase-Randomized Surrogates
We used two types of phase randomized surrogate types to find the validity of age
associated slowing down of dynamic network reconfiguration. We found very similar age
associated slowing of vdFC distributions with the coherent phase-randomized surrogates.
This type of phase randomization destroyed temporal dynamics while preserving the
spatial covariance structure (static FC). Hence seeing a similar age-related left-shift in vdFC
distributions to the empirical data with the coherent surrogates, it may suggest that part of

                                                                     25
the vdFC age effect is attributable to age-related changes in static FC structure not purely to
the temporal dynamics of how the brain navigates between states. The coherent surrogate
age correlations were consistently somewhat attenuated relative to empirical values, this
suggests that the “Dynamic” component of vdFC carries unique age-related information not
captured by static FC alone.

The incoherent phase-randomized surrogates, which destroy both static FC and temporal
dynamics independently for each region, produced a very different pattern: moderate negative
correlations at short windows that reversed to positive correlations at medium and long
windows. This inversion confirms that the consistent negative correlation between age and
empirical vdFC is not an artifact of signal autocorrelation or frequency-content differences
between age groups; rather, it is a genuine property of the organized and multi-region
coordination that characterizes functional brain dynamics.

Taken together, the surrogate analyses validate the biological interpretability of vdFC and
confirm that the age-related slowing documented in this study reflects genuine deterioration of
organized neural dynamics rather than methodological confounds.

5.5 Network-Specific Hierarchical Sensitivity to Ageing
5.5.1 Higher-Order Cognitive Networks: DMN and FPN

The subnetwork analyses again support the fact that not all brain networks age at the same
rate. The Default Mode Network (DMN) and the Frontoparietal Network (FPN) showed the
earliest, most severe, and most statistically significant age-related slowing: all three
pairwise age-group comparisons (Young–Middle, Middle–Old, Young–Old). This is
consistent with the well-established vulnerability of prefrontal and parietal regions to age-
related structural deterioration, which includes progressive loss of grey-matter volume,
white-matter integrity, and synaptic density [Buckner et al., 2004]. The DMN’s role in self-
referential processing and the FPN’s role in executive control require sustained, rapid
reconfiguration of connectivity patterns, which is most compromised by ageing.

5.5.2 Intermediate Networks: SMN, Limbic, and Subcortical
We found that Sensorimotor Network (SMN), Limbic Network, and Subcortical Network
showed progressive but moderately attenuated age-related slowing compared to DMN and
FPN. In the SMN, even the Young–Middle transition was statistically significant during the
SMT condition (p = 3.63 × 10−6) which indicates early deuteriation of SMN. The Limbic
network’s pattern which was significant in Young–Middle differences during rest (p = 2.02
× 10−6), relatively attenuated during movie watching. This suggests that emotional
processing dynamics may be partially preserved by rich naturalistic stimuli which connects
to that connects the positivity effect in emotional ageing effects [Gargi et al., 2023].

5.5.3 Sensory/Cerebellar Networks: Relative Resilience and Task-Dependent
Compensation
In contrast to the higher-order and intermediate networks, the Visual Network (VN) and
Cerebellum showed resilience to early ageing, with Young–Middle comparisons frequently
non-significant. During movie watching the Young–Middle comparison in the VN became
non-significant (p = 0.404), which indicates that sustained visual input normalizes visual
network vdFC in middle-aged adults to match young adults. This compensatory
normalisation did not extend to older adults (Middle–Old remained p < 10−7), confirming
that it represents a middle-age-specific compensation rather than genuine sparing of the
ageing process. The Cerebellum showed a particularly sharp threshold effect: Young–
Middle differences were non-significant or marginal during rest (p = 0.0501) and SMT (p =

                                                                     26
0.473), while Middle–Old differences were extreme (p < 10−7). This suggests that cerebellar
timing and coordination functions are among the last to succumb to age-related dynamic
slowing, consistent with the known structural resilience of cerebellar grey matter relative to
prefrontal cortex in normal ageing.

The hierarchical sensitivity revealed by these network-specific findings that DMN/FPN networks
are most sensitive, VN/Cerebellum networks are most resilient. Higher-order networks that
maintain long-timescale, high-level predictive models are most dependent on the precise, rapid
reconfiguration of connectivity patterns. Primary sensory and motor networks, whose
representations are continuously updated by bottom-up sensory input, can draw on stimuli to
partially compensate for the loss of intrinsic dynamic flexibility. This interpretation is consistent
with the chronnectomics view that each functional system follows its own “independent
choreography” [Lombardo et al., 2020] and that the ageing brain does not slow uniformly but
undergoes a targeted failure in networks responsible for maintaining stable, endogenously
generated task representations.

5.6 Temporal Dedifferentiation and the Blurring of Neural Event Structure
The present results taken as a whole, are consistent with the concept of temporal
dedifferentiation advanced by Lugtmeijer et al. (2025). In a healthy young brain, neural state
durations are organised into a clear temporal processing hierarchy where brief states in
sensory regions encode fast perceptual features, while extended states in higher-order
regions support narrative comprehension and complex mental model maintenance. Ageing
causes this hierarchy to flatten and blur and states become globally longer and less distinct.
State boundaries also become weaker. The structured temporal organisation of neural
processing is replaced by increasing randomness.

As state boundaries weaken, consecutive functional connectivity (FC) matrices grow more
similar and the network shifts less from one time window to the next. The vdFC metric captures
this blurring directly, producing lower vdFC values. In older adults, vdFC distributions shift
leftward, meaning high-velocity transitions happen less often. This marks temporal
dedifferentiation's signature in the connectivity domain. We can see this effect most clearly in
short temporal windows, where we measure rapid boundary crossings, and in higher-order
networks, where state boundaries matter most for behaviour. These patterns tie our findings to
why cognitive aging varies. Different functions rely on different layers of the temporal
processing hierarchy, and those layers break down at uneven rates.

These insights also shed light on episodic memory. Event Segmentation Theory [Zacks et al.,
2007] explains how the brain breaks continuous experience into events by spotting prediction-
error spikes that demand an update to the current event model. These boundary moments
trigger hippocampal activation, locking the finished event into long-term memory. Temporal
dedifferentiation blurs these boundary signals in older adults [Reagh et al., 2020], impairing
episodic encoding and explaining the classic age-related drop in remembering complex stories.
Our vdFC data add a whole-brain layer: aging doesn't just weaken specific boundary responses
it also slows the entire connectivity landscape's speed and flexibility, likely worsening memory
deficits.

5.7 vdFC as a Lifespan Biomarker

Our results represents vdFC as a strong and practical biomarker for neural aging. It works
across conditions and temporal scale to capture age effects. Especially vdFC to understand
subnetwork specific differentiation to understand where dynamic slowing hits hardest can
flagging vulnerabilities before broad cognitive decline shows up. The two-stage lifespan pattern
we found carries clinical weight. Middle-aged adults hold onto vdFC better during driven tasks
but lose it sharply at rest. This makes resting-state short-window vdFC a prime tool for spotting

                                                                     27
preclinical decline before symptoms hit. It aligns with our strongest age correlation in rest (r =
−0.479) and the idea that rest unmasks intrinsic flexibility, revealing the aging connectome's
true state.

5.8 Limitations and Considerations

The Cam-CAN dataset's cross-sectional design limits us to make causal claims about individual
vdFC trajectories. Longitudinal studies will confirm our two-stage pattern and test if early
short-window vdFC drops predict cognitive slide. fMRI's sluggish timing (TR = 1.97–2.47 s)
misses sub-second dynamics that aging might hit hardest, pairing it with EEG or MEG could
unlock faster scales. The movie watching had a different repetition time (TR = 2.47s) than the
other two conditions, although we have accounted for the difference of data points at most
places, the slower TR might effect comparison. We only used 115-region AAL parcellation, a
finer parcellation such as 400 ROI Schaefer atlas [Schaefer et al., 2018] could uncover more
nuanced spatio-temporal patterns in dynamic aging.

5.9 Future Directions

There is a number of future directions one can go from this. Link vdFC directly to behavioural
responses not just global scores like MoCA, but targeted ones like fluid intelligence, working
memory, and episodic memory. The hierarchy we uncovered predicts specifics short-window
FPN vdFC should flag executive decline best, while posterior medial and hippocampal vdFC
signal memory woes. Testing these will sharpen vdFC's power. How dynamically event
segmentation changes with ageing can also be tested with event boundary annotations.

                                                                     28
…

29
                                 Supplementary

Figure S1: Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct cognitive states
and age groups for medium window(W~15-60s). Frequency distributions of vdFC are presented for Rest (top),
Movie-watching (middle), and Sensorimotor Task (SMT; bottom) conditions. Data are stratified across three age
cohorts: Young (18–44 years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red
line) adults. The vdFC metric quantifies the temporal variability of functional connectivity at the voxel level, with
distributions displayed along the normalized vdFC axis (0–1). Across all conditions, the
distributions demonstrate age-dependent effects on dynamic connectivity patterns, with notable variations in
peak frequency and distribution shape, suggesting age-related differences in the stability and flexibility of
functional brain networks across task-related and resting-state conditions.

Figure S2: Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct cognitive states
and age groups for long window(W~60-210s). Frequency distributions of vdFC are presented for Rest (top),
Movie-watching (middle), and Sensorimotor Task (SMT; bottom) conditions. Data are stratified across three age

                                                                     30
cohorts: Young (18–44 years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red
line) adults. The vdFC metric quantifies the temporal variability of functional connectivity at the voxel level, with
distributions displayed along the normalized vdFC axis (0–1). Across all conditions, the
distributions demonstrate age-dependent effects on dynamic connectivity patterns, with notable variations in
peak frequency and distribution shape, suggesting age-related differences in the stability and flexibility of
functional brain networks across task-related and resting-state conditions.

Figure S3: Distribution of velocity of dynamic functional connectivity (vdFC) across three distinct cognitive states
and age groups for medium window(W~15-60s). Frequency distributions of vdFC are presented for Rest (top),
Movie-watching (middle), and Sensorimotor Task (SMT; bottom) conditions. Data are stratified across three age
cohorts: Young (18–44 years; blue line), Middle (45–65 years; orange line), and Older (66–88 years; red
line) adults. The vdFC metric quantifies the temporal variability of functional connectivity at the voxel level, with
distributions displayed along the normalized vdFC axis (0–1). Across all conditions, the
distributions demonstrate age-dependent effects on dynamic connectivity patterns, with notable variations in
peak frequency and distribution shape, suggesting age-related differences in the stability and flexibility of
functional brain networks across task-related and resting-state conditions.

#   Region             Code      #                 Region          Code

                       Default Mode Network (DMN)                  2312
                                                                   2402
9   Frontal_Inf_Tri_L  2311      10  Frontal_Inf_Tri_R             2832
                                                                   4002
15  Supp_Motor_Area_L  2401      16 Supp_Motor_Area_R              6202
                                                                   6212
31  OFC_lat_L          2831      32                OFC_lat_R

35  Cingulate_Ant_L    4001      36  Cingulate_Ant_R

65  Parietal_Inf_L     6201      66                Parietal_Inf_R

67  Supra_Marginal_L   6211      68  Supra_Marginal_R

                             31
#   Region                Code      #                   Region           Code

                          Visual Network (VN)                            4112
                                                                         4202
43  Para_Hippocampal_L    4111      44 Para_Hippocampal_R                5002
                                                                         5012
45  Amygdala_L            4201      46                  Amygdala_R       5022
                                                                         5102
47  Calcarine_L           5001      48                  Calcarine_R      5202

49  Cuneus_L              5011      50                  Cuneus_R         2832
                                                                         3002
51  Lingual_L             5021      52                  Lingual_R        4002
                                                                         4012
53  Occipital_Sup_L       5101      54                  Occipital_Sup_R  4022
                                                                         8102
55  Occipital_Mid_L       5201      56                  Occipital_Mid_R  8122

                          Limbic Network                                 4102
                                                                         6302
31  OFC_lat_L             2831      32                  OFC_lat_R        6402
                                                                         7002
33  Insula_L              3001      34                  Insula_R         7012

35  Cingulate_Ant_L       4001      36                  Cingulate_Ant_R  2302
                                                                         2332
37  Cingulate_Mid_L       4011      38                  Cingulate_Mid_R  5402
                                                                         6002
39  Cingulate_Post_L      4021      40         Cingulate_Post_R          6202

83  Heschl_L              8101      84                  Heschl_R         2002
                                                                         2502
87  Temporal_Pole_Sup_L   8121      88 Temporal_Pole_Sup_R               2602
                                                                         5302
                          Subcortical Network                            7102

41  Hippocampus_L         4101      42                  Hippocampus_R

71  Precuneus_L           6301      72                  Precuneus_R

73  Paracentral_Lobule_L  6401      74 Paracentral_Lobule_R

75  Caudate_L             7001      76                  Caudate_R

77  Putamen_L             7011      78                  Putamen_R

                          Frontoparietal Network (FPN)

7   Frontal_Inf_Oper_L    2301      8          Frontal_Inf_Oper_R

13  Rolandic_Oper_L       2331      14         Rolandic_Oper_R

59  Fusiform_L            5401      60                  Fusiform_R

61  Postcentral_L         6001      62                  Postcentral_R

65  Parietal_Inf_L        6201      66                  Parietal_Inf_R

                          Sensorimotor Network (SMN)

1   Precentral_L          2001      2                   Precentral_R

17  Olfactory_L           2501      18                  Olfactory_R

19 Frontal_Sup_Medial_L   2601      20 Frontal_Sup_Medial_R

57  Occipital_Inf_L       5301      58                  Occipital_Inf_R

81  Thalamus_L            7101      82                  Thalamus_R

                                32
#    Region             Code      #                            Region          Code

                        Cerebellum Network                                     8212
                                                                               8302
91 Temporal_Pole_Mid_L  8211      92 Temporal_Pole_Mid_R                       9002
                                                                               9012
93   Temporal_Inf_L     8301      94                           Temporal_Inf_R  9022
                                                                               9032
95   Cerebelum_Crus1_L  9001      96 Cerebelum_Crus1_R                         9042
                                                                               9061
97   Cerebelum_Crus2_L  9011      98 Cerebelum_Crus2_R

99   Cerebelum_3_L      9021      100                          Cerebelum_3_R

101  Cerebelum_45_L     9031      102                          Cerebelum_45_R

103  Cerebelum_6_L      9041      104                          Cerebelum_6_R

106  Cerebelum_7b_R     9052      107                          Cerebelum_8_L

108  Cerebelum_8_R      9062

Table ST1: Region of Interest information for each subnetwork

                              …

                              33
                                                                References

Baldassano, C., Chen, J., Zadbood, A., Pillow, J.W., Hasson, U., and Norman, K.A., (2017), "Discovering
event structure in continuous narrative perception and memory", Neuron, 95(3), 709–721.
Barnett, A.J., Nguyen, M., Spargo, J., Yadav, R., Cohn-Sheehy, B.I., and Ranganath, C., (2024), "Dynamic
hippocampal-cortical interactions during event boundaries support retention of complex narrative events", Neuron,
112, 319–330.
Barttfeld, P., Uhrig, L., Sitt, J.D., Sigman, M., Jarraya, B., and Dehaene, S., (2015), "Signature of
consciousness in the dynamics of resting-state brain activity", Proceedings of the National Academy of Sciences,
112(3), 887–892.
Battaglia, D., Boudou, T., Hansen, E.C.A., Lombardo, D., Chettouf, S., Daffertshofer, A., McIntosh, A.R.,
Zimmermann, J., Ritter, P., and Jirsa, V., (2020), "Dynamic functional connectivity between order and
randomness and its evolution across the human adult lifespan", NeuroImage, 222, 117156.
Ben-Yakov, A., and Henson, R.N., (2018), "The hippocampal film editor: sensitivity and specificity to event
boundaries in continuous experience", Journal of Neuroscience, 38(47), 10057–10068.
Buckner, R.L., Head, D., Parker, J., Fotenos, A.F., Marcus, D., Morris, J.C., and Snyder, A.Z., (2004), "A
unified approach for morphometric and functional data analysis in young, old, and demented adults using automated
atlas-based head size normalization: reliability and validation against manual measurement of total intracranial
volume", NeuroImage, 23(2), 724–738.
Calhoun, V.D., Miller, R., Pearlson, G., and Adalı, T., (2014), "The chronnectome: time-varying connectivity
networks as the next frontier in fMRI data discovery", Neuron, 84(2), 262–274.
Campbell, K.L., Shafto, M.A., Wright, P., Tsvetanov, K.A., Geerligs, L., Cusack, R., Tyler, L.K., and Cam-
CAN, (2015), "Idiosyncratic responding during movie-watching predicted by age differences in attentional control",
Neurobiology of Aging, 36(11), 3045–3055.
Deco, G., Ponce-Alvarez, A., Hagmann, P., Romani, G.L., Mantini, D., and Corbetta, M., (2014), "How
local excitation-inhibition ratio impacts the whole brain dynamics", Journal of Neuroscience, 34(23), 7886–7898.
Fenerci, C., Adjei, B., and Sheldon, S., (2024), "Remembering what we imagine: the role of event schemas in
shaping how imagined autobiographical events are recalled", Learning & Memory, 31(4), a053993.
Fenerci, C., Setton, R., Baracchini, G., Snytte, J., Spreng, R.N., Cam-CAN, and Sheldon, S., (2024),
"Lifespan differences in hippocampal subregion connectivity patterns during movie watching", Neurobiology of
Aging, 141, 182–193.
Friston, K., (2010), "The free-energy principle: a unified brain theory?", Nature Reviews Neuroscience, 11, 127–
138.
Geerligs, L., Cam-CAN, and Campbell, K.L., (2018), "Age-related differences in information processing during
movie watching", Neurobiology of Aging, 72, 106–120.
Geerligs, L., van Gerven, M., and Güçlü, U., (2021), "Detecting neural state transitions underlying event
segmentation", NeuroImage, 236, 118085.
Geerligs, L., Gözükara, D., Oetringer, D., Campbell, K.L., van Gerven, M., and Güçlü, U., (2022), "A
partially nested cortical hierarchy of neural states underlies event segmentation in the human brain", eLife, 11,
e77430.
Henderson, S.E., Oetringer, D., Geerligs, L., and Campbell, K.L., (2025), "Neural state changes during movie
watching relate to episodic memory in younger and older adults", Cerebral Cortex, 35(5), bhaf114.
Kringelbach, M.L., and Deco, G., (2020), "Brain States and Transitions: Insights from Computational
Neuroscience", Cell Reports, 32(10), 108128.
Kringelbach, M.L., Cruzat, J., Cabral, J., Knudsen, G.M., Carhart-Harris, R., Whybrow, P.C., Logothetis,
N.K., and Deco, G., (2020), "Dynamic coupling of whole-brain neuronal and neurotransmitter systems",
Proceedings of the National Academy of Sciences, 117(17), 9566–9575.
Lalwani, P., Polk, T., and Garrett, D.D., (2025), "Modulation of brain signal variability in visual cortex reflects
aging, GABA, and behavior", eLife, 14, e83865.
Lombardo, D., Casse-Perrot, C., Ranjeva, J.-P., Le Troter, A., Guye, M., Wirsich, J., Payoux, P., Bartres-
Faz, D., Bordet, R., Richardson, J.C., Felician, O., Jirsa, V., Blin, O., Didic, M., and Battaglia, D., (2020),
"Modular slowing of resting-state dynamic functional connectivity as a marker of cognitive dysfunction induced by
sleep deprivation", NeuroImage, 222, 117155.
Lugtmeijer, S., Oetringer, D., Geerligs, L., et al., (2025), "Temporal dedifferentiation of neural states with age
during naturalistic viewing", Communications Biology, 8, 1390.

                                                                     34
Majumdar, G., Yazin, F., Banerjee, A., and Roy, D., (2023), "Aging distorts the representation of emotions by
amplifying prefrontal variability", Cognitive Brain Dynamics Lab, National Brain Research Centre.
Ponce-Alvarez, A., (2025), "Network Mechanisms Underlying the Regional Diversity of Variance and Time Scales
of the Brain's Spontaneous Activity Fluctuations", Journal of Neuroscience, 45(10), e1699242024.
Pu, Y., Kong, X.Z., and Melloni, L., (2022), "Event boundaries shape temporal organization of memory by
resetting temporal context", Nature Communications, 13, 622.
Rajimehr, R., Xu, H., Farahani, A., Kornblith, S., Duncan, J., and Desimone, R., (2024), "Functional
architecture of cerebral cortex during naturalistic movie watching", Neuron, 112, 1–17.
Reagh, Z.M., Delarazan, A.I., Garber, A., and Ranganath, C., (2020), "Aging alters neural activity at event
boundaries in the hippocampus and Posterior Medial network", Nature Communications, 11, 3980.
Ritchey, M., Libby, L.A., and Ranganath, C., (2015), "Cortico-hippocampal systems involved in memory and
cognition: the PMAT framework", Progress in Brain Research, 219, 45–64.
Ritchey, M., Montchal, M.E., Yonelinas, A.P., and Ranganath, C., (2015), "Delay-dependent contributions of
medial temporal lobe regions to episodic memory retrieval", eLife, 4, e05025.
Saha, S., Hens, C., Dana, S.K., Chakraborty, P., Banerjee, A., Deco, G., and Roy, D., (2026), "A generalized
scaling law to characterize coordinated brain activity", bioRxiv, doi:10.1101/2026.01.16.699865.
Salthouse, T.A., (1996), "The processing-speed theory of adult age differences in cognition", Psychological
Review, 103(3), 403–428.
Salthouse, T.A., (2010), "Selective review of cognitive aging", Journal of the International Neuropsychological
Society, 16(5), 754–760.
Sargent, J.Q., Zacks, J.M., Hambrick, D.Z., Zacks, R.T., Kurby, C.A., Bailey, H.R., Eisenberg, M.L., and
Beck, T.M., (2013), "Event segmentation ability uniquely predicts event memory", Cognition, 129(2), 241–255.
Sastry, N.C., Roy, D., and Banerjee, A., (2023), "Stability of sensorimotor network sculpts the dynamic repertoire
of resting state over lifespan", Cerebral Cortex, 33(4), 1246–1262.
Schaefer, A., Kong, R., Gordon, E.M., Laumann, T.O., Zuo, X.N., Holmes, A.J., Eickhoff, S.B., and Yeo,
B.T.T., (2018), "Local-Global Parcellation of the Human Cerebral Cortex from Intrinsic Functional Connectivity
MRI", Cerebral Cortex, 28(9), 3095–3114.
Shafto, M.A., Tyler, L.K., Dixon, M., Taylor, J.R., Rowe, J.B., Cusack, R., Calder, A.J., Marslen-Wilson,
W.D., Duncan, J., Dalgleish, T., Henson, R.N., Brayne, C., Matthews, F.E., and Cam-CAN, (2014), "The
Cambridge Centre for Ageing and Neuroscience (Cam-CAN) study protocol: a cross-sectional, lifespan,
multidisciplinary examination of healthy cognitive ageing", BMC Neurology, 14, 204.
Tzourio-Mazoyer, N., Landeau, B., Papathanassiou, D., Crivello, F., Etard, O., Delcroix, N., Mazoyer, B.,
and Joliot, M., (2002), "Automated anatomical labeling of activations in SPM using a macroscopic anatomical
parcellation of the MNI MRI single-subject brain", NeuroImage, 15(1), 273–289.
Whitfield-Gabrieli, S., and Nieto-Castanon, A., (2012), "CONN: A functional connectivity toolbox for
correlated and anticorrelated brain networks", Brain Connectivity, 2(3), 125–141.
Zacks, J.M., Speer, N.K., Swallow, K.M., Braver, T.S., and Reynolds, J.R., (2007), "Event perception: a mind-
brain perspective", Psychological Bulletin, 133(2), 273–293.
Zacks, J.M., Kurby, C.A., Eisenberg, M.L., and Haroutunian, N., (2011), "Prediction error associated with the
perceptual segmentation of naturalistic events", Journal of Cognitive Neuroscience, 23(12), 4057–4066.

                                                                     35
