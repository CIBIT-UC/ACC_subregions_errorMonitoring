BV - Python development
1. remove_noise_volumes (~30s/run) - output: fmr file (and others) without the last noise volumes.
2. fmri_SSTC_MC (~4min/run) - output: fmr file (and others) following slice timing and motion corrections.
3. fmr2nii (~1min/run) - output: fmr file converted to nifti, to import to matlab and run the FSL tool topup.
4. create_input_topup (few sec/run) - output: nifti files needed for topup.

Matlab (FSL)
5. compute_topup
6. aplly_topup

BV - Python development
7. nii2fmr
8.temporal_filtering

BV
9. MP2Rage Background Denoising 

BV - Python development
10. vmr_IIHC

BV
11. Verify vmr_IIHC and repeat brain extraction if needed

BV - Python development
12. normalize_mni 
13. coregistration_BBR
14. create_vtc
15. smooth_vtc
16. create_prt
17. prepare_physio_data

Python
18. SavePhysiologInBIDSfrom_readCMRRPhysio (physiocorr Python library)

BV - Python development
19. create_tsv_physio

Python
20. BatchProcessingPhysioFiles (physiocorr Python library)

BV - Python development
21. predictors_filtering

BV
22. Create sdm: deconvolution, including nuisance regressors

BV - Python development
23. GLM_1st_level/GLM_2nd_level to create the mdm files

BV
24. Run GLM - 1st level: separate study predictors; 2nd level: RFX GLM, separate subject predictors; both: correct serial corr., z-transform, options - enable mask restriction




