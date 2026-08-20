/* Set options for detailed logging */
options notes source source2 macrogen mprint mlogic symbolgen;

/* Importing the dataset
   NOTE (jenner-check adaptation): the original script reads
   /home/u63930836/Andrew/Example_Anrew.xlsx via PROC IMPORT. That absolute
   path and the .xlsx file aren't portable to a standalone bundle, so this
   copy inlines a 27-row sample drawn from the same columns/values as the
   original workbook (ID, Gender, Age, BMI, waist, smoke, Cholestrole,
   Triglysirid, Glucose, Insulin, Apoa, Apob, HDL, LDL, Diabetes,
   Insulin_resistance, Mets_HD) via DATALINES, mirroring PROC IMPORT's
   character-typed output columns so the rest of the script is untouched. */
data work.imported_data;
    input ID Gender $ Age BMI $ waist smoke $ Cholestrole Triglysirid Glucose
          Insulin $ Apoa Apob HDL $ LDL $ Diabetes $ Insulin_resistance $ Mets_HD $;
    datalines;
497.0 F 24.0 24.302645 79.0 N 4.6 1.2 10.4 84.0 1.6 0.89 1.48 2.6 Y N N
514.0 M 24.0 31.4192 108.5 N 3.3 1.2 9.3 10.0 1.11 0.76 0.83 1.9 Y N Y
552.0 M 39.0 37.107378 122.5 N 4.5 0.8 12.7 11.0 1.25 0.98 1.1 3.0 Y Y Y
756.0 M 33.0 27.64409 96.8 Y 5.1 2.5 11.6 23.0 1.6 1.29 1.25 2.7 Y Y Y
786.0 F 27.0 24.361683 86.3 N 4.2 1.1 15.6 6.0 1.39 0.9 1.08 2.6 Y Y N
2114.0 M 27.0 29.912486 111.0 Y 4.5 1.2 8.1 12.0 1.09 1.1 0.82 3.1 Y Y Y
2262.0 M 27.0 31.855469 106.0 N 5.1 2.1 9.1 24.0 1.34 1.3 1.13 3.0 Y Y Y
1.0 F 33.0 35.592638 109.5 N 7.4 2.7 5.2 16.0 1.48 1.76 0.88 5.3 N N Y
41.0 F 36.0 30.120033 86.0 N 6.9 2.1 6.3 9.0 2.02 1.33 1.91 4.0 N N Y
85.0 F 39.0 30.082398 94.0 N 5.2 1.8 4.9 10.0 1.46 1.29 1.03 3.4 N N Y
98.0 F 24.0 28.701066 93.5 Y 5.3 2.6 5.2 14.0 1.58 1.37 1.13 3.0 N N Y
141.0 F 30.0 34.401878 101.5 N 6.0 3.2 5.9 21.0 1.18 1.6 0.69 3.9 N N Y
186.0 M 39.0 31.26737 107.0 Y 6.3 1.6 13.8 3.0 1.41 1.48 1.02 4.6 N N Y
196.0 M 36.0 23.475794 83.3 N 6.3 2.4 5.1 7.0 1.52 1.57 0.96 4.3 N N Y
205.0 M 36.0 25.217818 89.2 N 6.2 3.4 6.1 16.0 1.29 1.63 0.81 3.9 N N Y
2.0 F 33.0 20.651498 73.5 N 5.4 1.2 5.9 6.0 1.8 1.03 1.56 3.3 N N N
3.0 F 33.0 22.941931 77.2 N 5.0 1.0 4.5 5.0 1.73 0.94 1.55 3.0 N N N
5.0 F 33.0 24.683196 76.5 N 3.8 0.5 4.7 4.0 1.48 0.63 1.46 2.1 N N N
6.0 F 33.0 20.15625 65.0 N 3.9 0.5 5.3 3.0 1.49 0.52 1.53 2.1 N N N
7.0 F 33.0 23.877272 76.8 N 6.3 1.7 4.6 7.0 1.97 1.3 1.76 3.8 N N N
8.0 F 33.0 25.907512 82.0 N 5.7 1.1 5.1 4.0 1.54 1.15 1.43 3.8 N N N
9.0 F 33.0 30.305489 85.3 N 6.5 2.1 5.2 11.0 1.89 1.47 1.55 4.0 N N N
10.0 F 33.0 18.867641 68.0 N 4.2 1.3 5.2 4.0 1.54 0.87 1.31 2.3 N N N
11.0 F 33.0 21.874135 74.0 N 5.6 0.6 5.0 5.0 1.94 0.88 2.16 3.2 N N N
12.0 F 33.0 24.507591 78.0 N 5.2 1.0 4.7 4.0 1.44 1.1 1.33 3.4 N N N
14.0 F 33.0 21.123013 70.0 Y 4.7 0.8 4.3 4.0 1.37 0.91 1.29 3.1 N N N
15.0 F 36.0 30.7174 91.5 N 5.3 0.8 4.7 7.0 1.48 1.02 1.36 3.6 N N N
;
run;

/* Data Preparation: Converting character variables to numeric, creating binary variables */
data analysis_data;
    set work.imported_data;

    /* Convert character variables 'Diabetes', 'Insulin resistance', and 'Mets_HD' to binary */
    Diabetes_bin = (Diabetes = 'Y');
    Insulin_resistance_bin = (strip(Insulin_resistance) = 'Y');
    Mets_HD_bin = (Mets_HD = 'Y');

    /* Convert numeric variables from character to numeric */
    BMI_num = input(BMI, best32.);
    HDL_num = input(HDL, best32.);
    LDL_num = input(LDL, best32.);
    Insulin_num = input(Insulin, best32.);

    /* Apply log transformation where applicable */
    if BMI_num > 0 then Log_BMI = log(BMI_num); else Log_BMI = .;
    if Insulin_num > 0 then Log_Insulin = log(Insulin_num); else Log_Insulin = .;
    if HDL_num > 0 then Log_HDL = log(HDL_num); else Log_HDL = .;
    if LDL_num > 0 then Log_LDL = log(LDL_num); else Log_LDL = .;

    /* Ensuring all transformations have no missing values for analysis */
    if BMI_num = . or HDL_num = . or LDL_num = . or Insulin_num = . then delete;
run;

/* Logistic Regression and AUC
   NOTE (jenner-check adaptation): the original macro also plots an ROC
   curve with `proc sgplot; roc ...; rocanno ...;`. Neither ROC nor
   ROCANNO is a documented PROC SGPLOT statement in SAS 9.4 (ROC belongs to
   PROC LOGISTIC/PROC PHREG; ROCANNO does not exist) so that block is
   omitted here. The regression model, its outputs, and the AUC/
   association step below are otherwise unchanged from the original. */
%macro regression_analysis(outcome=, label=);
    proc logistic data=analysis_data plots(only)=roc;
        model &outcome.(event='1') = Log_Insulin Log_HDL Log_LDL / lackfit;
        title "Logistic Regression for Predicting &label.";
        output out=log_&outcome. predicted=predicted_prob p=p;
    run;

    /* Compute AUC - Area Under the Curve */
    proc logistic data=analysis_data;
        model &outcome.(event='1') = Log_Insulin Log_HDL Log_LDL;
        ods select Association;
    run;
%mend;

/* Run analysis for each condition */
%regression_analysis(outcome=Diabetes_bin, label=Diabetes);
%regression_analysis(outcome=Insulin_resistance_bin, label=Insulin Resistance);
%regression_analysis(outcome=Mets_HD_bin, label=Metabolic Syndrome HD);
