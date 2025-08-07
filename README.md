# Folders
- Task: stimulus code. **Requirements**: Matlab R2018b, Psychtoolbox 3.0
- Protocol_definition: response analysis to define the protocol (triggers and durations) and use it in the GLM. **Requirements**: Matlab R2018b.
- MRIdata_processing: MRI data processing using BrainVoyager and FSL. Read pipeline.txt. **Requirements**: Python 3.10, BV V22.4, Matlab R2019b, FSL V6, [bvbabel](https://github.com/ofgulban/bvbabel) and physiocorr (https://github.com/BrainInnovation/physiocorr).
- Behavioural_analysis: code for analysing the impact of condition, instruction/difficulty, and run order/learning effects on error rates using a linear mixed-effects model. **Requirements**: SPSS V27.
- LMM_ACC_Yale: code for analysing the impact of condition, performance, and ACC subregion (based on the Yale atlas) on neural activity using a linear mixed-effects model. **Requirements**: Matlab R2019b, SPM12, SPSS V27, RStudio V1.3.1093.
- LMM_ACC_Yale_Feedback: code for studying the influence of feedback on ACC activity. **Requirements**: Matlab R2019b, SPM12, SPSS V27.
- EDA_analysis: code for running the EDA analysis. **Requirements**: Python 3.10, BV V22.4, SPSS V27, bvbabel and neurokit2.

  # Installation
  - Download and unzip the code;
  - Follow the instructions of each folder (readme.txt or pipeline.txt).
