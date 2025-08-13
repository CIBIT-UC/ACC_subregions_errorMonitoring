BV - Python development
1. remove_noise_volumes.py (~30s/run) - output: fmr file (and others) without the last noise volumes.
2. fmri_SSTC_MC.py (~4min/run) - output: fmr file (and others) following slice timing and motion corrections.
3. fmr2nii.py (~1min/run) - output: fmr file converted to nifti, to import to matlab and run the FSL tool topup.
4. create_input_topup.py (few sec/run) - output: nifti files needed for topup.

Matlab (FSL)
5. compute_topup.m (~2h/run) - output: files needed for apply_topup.
6. aplly_topup.m (~6min/run) - output: nifti file with the topup correction.

BV - Python development
7. nii2fmr.py (~1min/run) - output: fmr file with the topup correction.
8.temporal_filtering.py (~30s/run) - output: fmr file with filtered data.
9. vmr_IIHC.py (~30s/run) - output: vmr (anatomical) file following intensity inhomogeneities correction and brain extraction.

BV
10. Verify vmr_IIHC and repeat brain extraction if needed

BV - Python development
11. normalize_mni.py (~20s/participant) - output: vmr (anatomical) file with MNI normalization.
12. coregistration_BBR.py (~1min/run) - output: files needed for the vtc creation.
13. create_vtc.py (~40s/run) - output: vtc file.
14. smooth_vtc.py (~15s/run) - output: vtc file following spatial smoothing (2 voxels).
15. create_prt.py (few seconds) - output: prt file.
16. create_tsv_physio.py (ms/run) - output: tsv file needed for the next step (BatchProcessingPhysioFiles.py).

Python
17. BatchProcessingPhysioFiles.py (physiocorr Python library)

BV - Python development
18. predictors_filtering.py (few seconds) - output: filtered predictors.

BV
19. Create sdm: deconvolution, including nuisance regressors

BV - Python development
20. mdm_1st_level.py/mdm_2nd_level.py (few seconds) - output: mdm file (to run GLM).

BV
21. Run GLM - 1st level: separate study predictors; 2nd level: RFX GLM, separate subject predictors; both: correct serial corr., z-transform, options - enable mask restriction

















