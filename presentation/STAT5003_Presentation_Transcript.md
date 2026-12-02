---
title: "Speaker Transcript and Rehearsal Guide"
subtitle: "Predicting Self-Reported General Health from Non-Invasive Survey Indicators · STAT5003 W01 Group 05"
format:
  pdf:
    geometry: margin=2cm
    fontsize: 11pt
---

# Plan at a glance

| Speaker | Slides | Content | Target time | Words |
|---|---|---|---|---|
| Speaker 1 | 1–3 | Title, problem, research question, dataset, macro-F1 | 1:50 | 268 |
| Speaker 2 | 4–6 | Cleaning, EDA, checks prompted by the marker | 1:45 | 247 |
| Speaker 3 | 7–9 | Method, models in plain English, refinements, comparison | 1:55 | 279 |
| Speaker 4 | 10–13 | Performance, key drivers, robustness, limitations, conclusion | 1:40 | 240 |
| All | 13 | Q&A (slide 14, References, stays available if asked) | 3:00 | |

Slide numbers match the counter in the bottom-right corner of the deck. Spoken text is about 140 words per minute, so each part runs about 1 minute 45 seconds. **Words in bold** are worth stressing. Cues in [square brackets] are not spoken.

\newpage

# Speaker 1: Introduction and data (slides 1–3)

**[Slide 1: Title]**

Good morning, everyone. We're Group 05, and our project asks a simple question: how much can a few everyday survey answers tell us about someone's health?

[Next slide]

**[Slide 2: Why predict self-rated health?]**

Many health surveys ask one question: would you say your health is excellent, very good, good, fair or poor? It sounds vague, but research shows this **single answer predicts how long people live** and how much health care they will need, even after doctors take their own measurements.

We care most about the step from **Good to Fair**. That is the point where someone is starting to slip, but where prevention is still possible and still cheap.

So our research question has two parts. First, can we predict a person's health tier using **only non-invasive answers**: no blood tests and no clinical records? Second, which answers matter most at that Good-to-Fair boundary?

[Next slide]

**[Slide 3: The data]**

Our data is the CDC's Behavioral Risk Factor Surveillance System for 2022, a US telephone survey. It started with about four hundred and forty-five thousand people and three hundred and twenty-eight variables. We kept nearly **four hundred and forty-four thousand people** and **twenty-seven predictors**.

As the chart shows, the classes are very uneven: a third say Very Good, but only **four point four percent say Poor**. A lazy model that always guesses Very Good is right a third of the time, yet never finds a single person in Poor health. So instead of accuracy, we judge every model on **macro-F1**. For each tier, F1 balances how many of its people we catch with how often our guesses of that tier are right, and macro-F1 **averages the five tiers equally**.

[Handing off to Speaker 2]

\newpage

# Speaker 2: Cleaning and exploratory analysis (slides 4–6)

**[Slide 4: Cleaning a messy survey]**

Thanks. Real survey data is messy, so cleaning came first. Answers like "don't know" and "refused" are stored as numbers such as seven or ninety-nine, so we turned them into missing values, and "none" became zero days. We also removed variables the CDC builds from the health question itself, because using them would be **cheating**.

Income was missing for more than a fifth of people, and the reason mattered: people who refused to answer were healthier than average, while people who didn't know were sicker. So we **kept the reason as its own category** instead of just filling in a number. We capped impossible values, like a BMI near one hundred, and filled the remaining gaps **inside each training fold**, so the test data never leaked in.

[Next slide]

**[Slide 5: What the data told us]**

Once the data was clean, the pattern was striking. **Every risk factor climbs as health gets worse.** The steepest is difficulty walking: under three percent of people in Excellent health, but **seventy percent** in Poor health. Unhealthy physical days jump from a median of zero to thirty.

[Next slide]

**[Slide 6: Testing our own assumptions]**

Our marker asked us to test some of our assumptions, so we did. We used rank correlation for the skewed day counts, checked **every pair of categories** systematically, and merged only heart disease with heart attack. The small BMI dip between Fair and Poor turned out to be **real but tiny**, and the chart shows risk is U-shaped, so we modelled BMI as a curve. We also added an ordinal baseline model.

[Handing off to Speaker 3]

\newpage

# Speaker 3: Methods and model comparison (slides 7–9)

**[Slide 7: How we built and compared models]**

Thanks. Before modelling, we locked away **twenty percent of the data as a test set** and used it only once, at the very end. On the other eighty percent, we used five-fold cross-validation repeated three times, so every decision was made on data the model had not seen.

We compared **six models**, from simple to flexible. The baseline always guesses the most common tier. The ordinal model uses the order from Excellent to Poor. **Multinomial logistic regression** gives the odds of each tier for each answer, and its lasso version drops weak predictors. LDA treats each tier as a cloud of points and picks the closest. **k-nearest neighbours** copies the tier of the most similar respondents, and the **support vector machine** draws flexible, curved boundaries between tiers. These last two are slow, so they were trained on subsamples. Because Poor is so rare, we tried class weights and down-sampling, and **class weights won for every model**.

[Next slide]

**[Slide 8: Refining the models]**

We then refined the models one step at a time, keeping a change only if it held up in cross-validation. Class weights and a BMI curve both helped. Merging heart disease with heart attack cost nothing, so we kept it; merging arthritis with walking difficulty hurt, so we didn't. Interestingly, **the lasso kept every predictor**: the signal is spread across many answers, not concentrated in a few.

[Next slide]

**[Slide 9: Model comparison]**

Here are the results. The top four models are **tied within six thousandths**, and the flexible models add nothing over the linear ones. Cross-validation and the test set agree closely, so there is no sign of overfitting. We selected **multinomial logistic regression**: it had the best cross-validated score, and its results are easy to explain.

[Handing off to Speaker 4]

\newpage

# Speaker 4: Findings, limitations and conclusion (slides 10–13)

**[Slide 10: How good is 0.41?]**

Thanks. So how good is a macro-F1 of zero point four one? It is **four times better** than the lazy baseline. The model catches about **three in four people who are in Poor health**, and nearly three-quarters of its mistakes land on the **neighbouring tier**, for example calling someone Excellent when they said Very Good. Those neighbouring tiers are genuinely fuzzy, even for the people answering.

[Next slide]

**[Slide 11: What drives the step from Good to Fair?]**

This chart answers the second part of our question: what pushes someone from Good to Fair? **Difficulty walking** raises the odds by about two-thirds, followed by unhealthy days, diabetes, heart disease and being unable to work. Most of these are fixed or clinical, but two are things we can change. **Being physically active lowers the odds by twenty percent**, and **being unable to afford a doctor raises them by a third**.

[Next slide]

**[Slide 12: Robustness and limitations]**

The results are robust. Removing our strongest predictor lowers performance but doesn't collapse it, and using only complete cases or a different way of filling gaps gives the same answer. There are limits: this is one survey at one point in time, so these are **associations, not causes**, and everything is self-reported.

[Next slide]

**[Slide 13: Conclusions]**

To conclude: simple survey answers predict health tier well above chance, and a **transparent model does as well as a black box**. Our recommendation is to use it as a **cheap screening flag**, with a clinician following up, not as a diagnosis. Thank you. We're happy to take your questions.

[Q&A: stay on slide 13]

\newpage

# Q&A preparation (3 minutes)

Keep answers to about 20–30 seconds. Suggested owner in brackets: the speaker who presented that part.

**1. A macro-F1 of 0.41 sounds low. Is the model any good? (Speaker 4)**
It is four times the majority baseline (0.10) and twice the random baseline (0.20). Five tiers that people rate themselves are hard to separate: 74% of errors are only one tier off, and the model catches 76% of Poor cases. The ceiling comes from the fuzzy boundaries between tiers, not from the model.

**2. Why not just report accuracy? (Speaker 1)**
A model that always says "Very Good" gets 33% accuracy and never finds a Poor case. Macro-F1 weights all five tiers equally, so ignoring the rare Poor tier is penalised. We still report accuracy (about 40%) and Cohen's kappa (0.23).

**3. Isn't "unhealthy physical days" just the outcome in disguise? (Speaker 4)**
We tested that. Without it, test macro-F1 drops from 0.412 to 0.370: lower, but still far above the baselines. The other predictors carry real signal on their own.

**4. Why didn't the SVM or kNN beat the simpler models? (Speaker 3)**
The relationships turned out to be mostly smooth and additive, and the main non-linearity (BMI) was handled with a spline. The SVM reached 0.407, almost tied with the linear models. kNN struggles with many binary predictors and was the weakest (0.337). Both ran on subsamples (20,000 and 50,000 rows) because the SVM's cost grows roughly with the square of the sample size.

**5. The outcome is ordered. Why choose a non-ordinal model? (Speaker 3)**
We did fit an ordinal model, which the marker suggested. Its key assumption, that each predictor has the same effect at every step between tiers, was rejected for every predictor, and it scored lower (0.406, with 70% vs 76% Poor recall). It does make slightly fewer far-off errors, which we report.

**6. Why didn't you use the survey weights? (Speaker 1)**
We are predicting for an individual respondent, not estimating a US population rate. So the results describe respondents. Weighting would matter for prevalence estimates, which is listed as a limitation.

**7. You planned to use mice for missing data. Why median imputation? (Speaker 2)**
mice took about 5 minutes per 20,000 rows, which means hours per fold at full size. On a 30,000-row subsample, mice and median imputation gave the same macro-F1 (0.395 vs 0.399). Missingness is also kept as its own level, and a complete-case refit gives 0.414.

**8. The lasso kept every predictor. Did it fail? (Speaker 3)**
No. Cross-validation chose almost no penalty, and even the stricter one-standard-error rule keeps every predictor. With 355,000 training rows, every indicator adds a little signal, so there is nothing to remove.

**9. Can you say physical activity *causes* better health? (Speaker 4)**
No. This is a single cross-sectional survey, so the direction could run both ways: sick people may be less active. The odds ratios show which indicators flag risk, not what would happen after an intervention.

**10. Why not SMOTE or ROSE for the imbalance? (Speaker 3)**
ROSE handles two classes only, and we have five. We compared no adjustment, down-sampling and class weights, all inside the cross-validation folds. Class weights won for every model, and down-sampling throws away data.

**11. The model includes race. Why isn't it on the chart? (Speaker 4)**
Demographics are in the model as controls; the chart focuses on health and access factors relevant to prevention. Some race groups do show higher odds of Fair health. That may reflect access to care and how people interpret the question, and we don't read it causally.

**12. Why leave out the state? (Speaker 2)**
Fair-or-Poor rates range from 12.5% to 31.7% across states. But using state would tie the model to the places it was trained on, and we want it to work for any respondent.

**13. How would this be used in practice? (Speaker 4)**
As a cheap, non-invasive screening flag: a short questionnaire marks people likely to be in Fair or Poor health for follow-up by a clinician. It should not be used as a diagnosis.

# Rehearsal checklist

- Rehearse with a timer: each part should end at about 1:45, and the full talk at 7:00.
- Practise the four hand-offs: the next speaker should start straight after the cue.
- Look at the audience, not the slides; point to one number per chart.
- Signal the ending clearly ("To conclude…") so the audience knows Q&A is next.
- If time runs short, Speaker 3 can drop the slide 8 lasso sentence, and Speaker 4 the slide 12 limitations sentence.
