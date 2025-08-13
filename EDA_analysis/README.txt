EDA Analysis
1. eda_analysis_sparseda_neurokit.py (few seconds) - output: events_05_6_all_conds.csv (needed for the LMM analysis) and phasic_EDA_sparsEDA.sdm and tonic_EDA_sparsEDA.sdm (needed for the GLM analysis).
2. eda_analysis_lmm.m (matlab, few seconds) - output: .xls files to use in the SPSS analyses.
3. EDA_amplitude_stats.sps and EDA_frequency_stats.sps (SPSS, few seconds).
4. EDA_design_matrix.py (ms) - output: sdm file needed to run the GLM.
5. create_EDA_mdm (few seconds) - output: mdm file to run the GLM.
6. Run the GLM (BV) - RFX GLM, separate subject predictors, correct serial corr., z-transform, options - enable mask restriction.
