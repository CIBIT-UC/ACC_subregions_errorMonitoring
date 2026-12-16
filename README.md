# Folders
- Task: stimulus code. **Requirements**: Matlab R2018b, [Psychtoolbox 3.0](http://psychtoolbox.org/docs/Psychtoolbox).
- Protocol_definition: response analysis to define the protocol (triggers and durations) and use it in the GLM. **Requirements**: Matlab R2018b.
- MRIdata_processing: MRI data processing using BrainVoyager and FSL. Read pipeline.txt. **Requirements**: Python 3.10, [BrainVoyager V22.4](https://www.brainvoyager.com/), Matlab R2019b, [FSL V6](https://fsl.fmrib.ox.ac.uk/fsl/docs/#/), [bvbabel](https://github.com/ofgulban/bvbabel), [physiocorr](https://github.com/BrainInnovation/physiocorr), [numpy](https://numpy.org/), [nibabel](https://nipy.org/nibabel/), [pandas](https://pandas.pydata.org/), [matplotlib](https://matplotlib.org/), [scipy](https://scipy.org/).
- Behavioural_analysis: code for analysing the impact of condition, instruction/difficulty, and run order/learning effects on error rates using a linear mixed-effects model. **Requirements**: Matlab R2018b, R V4.6.2.
- LMM_ACC_Yale: code for analysing the impact of condition, performance, and ACC subregion (based on the Yale atlas) on neural activity using a linear mixed-effects model. **Requirements**: Matlab R2019b, SPM12, R V4.6.2.
- LMM_ACC_Yale_Feedback: code for studying the influence of feedback on ACC activity. **Requirements**: Matlab R2019b, SPM12, R V4.6.2.
- coverage: code for analysing the mean coverage of each subregion for different masking thresholds. **Requirements**: Matlab R2019b, SPM12.
- EDA_analysis: code for running the EDA analysis. **Requirements**: Python 3.10, BV V22.4, SPSS V27, [bvbabel](https://github.com/ofgulban/bvbabel), [neurokit2](https://neuropsychology.github.io/NeuroKit/), [matplotlib](https://matplotlib.org/), [numpy](https://numpy.org/), [bvbabel](https://github.com/ofgulban/bvbabel), [scipy](https://scipy.org/), [pandas](https://pandas.pydata.org/).

# Installation
- Download (few seconds) and unzip the code;
- Follow the instructions of each folder (README.txt).

# Data
The data generated during the current study are available in the OpenNeuro repository - DOI [10.18112/openneuro.ds006550.v1.0.0](10.18112/openneuro.ds006550.v1.0.0).
