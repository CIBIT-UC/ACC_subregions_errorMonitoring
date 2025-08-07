# Folders:
- Task: stimulus code. **Requirements**: Psychtoolbox 3.0
- Protocol_definition: response analysis to define the protocol (triggers and durations) and use it in the GLM.
- MRIdata_processing: MRI data processing using BrainVoyager and FSL. Read pipeline.txt. **Requirements**: BV V22.4, FSL V6, bvbabel (https://github.com/ofgulban/bvbabel) and physiocorr (https://github.com/BrainInnovation/physiocorr).
- Behavioural_analysis: code for analysing the impact of condition, instruction/difficulty, and run order/learning effects on error rates using a linear mixed-effects model. **Requirements**: SPSS V27.
- LMM_ACC_Yale: code for analysing the impact of condition, performance, and ACC subregion (based on the Yale atlas) on neural activity using a linear mixed-effects model. **Requirements**: SPM12, SPSS V27, RStudio V1.3.1093.
- LMM_ACC_Yale_Feedback: code for studying the influence of feedback on ACC activity. **Requirements**: SPM12, SPSS V27.
- EDA_analysis: code for running the EDA analysis. **Requirements**: BV V22.4, SPSS V27, bvbabel and neurokit2.
