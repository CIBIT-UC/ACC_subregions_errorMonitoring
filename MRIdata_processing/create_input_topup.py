
"""
    Create topup input data (nifti)
    It creates a nifti file that contains 10 volumes: 5 AP + 5 PA

"""

import os
import numpy as np
import nibabel as nb
import glob

STUDY_PATH = "F:\ACC_subregions\Data"
SUBJ = ["P02","P03","P04","P05","P06","P07","P08","P09","P10","P11"]

for sub in SUBJ:
    
    print(sub)    
    NIFTI_PA = glob.glob(os.path.join(STUDY_PATH, sub, 'MRI', 'nifti', 'func', 'run_PA', 'topup', '*.nii.gz'))[0]
    
    if sub == "P01":
        TOPUP_RUNS = ["run1","run2","run3"]
    elif sub == "P10":
        TOPUP_RUNS = ["run1","run2","run3","run4","run5"]
    else:
        TOPUP_RUNS = ["run1","run2","run3","run4","run5","run6"]
        
    for cur_run in TOPUP_RUNS:
        print('Working on {} '.format(cur_run))
        NIFTI_AP = glob.glob(os.path.join(STUDY_PATH, sub, 'MRI', 'nifti', 'func', cur_run, 'topup', '*.nii.gz'))[0]
        
		# // Load data
		# AP
        nii_AP = nb.load(NIFTI_AP)
        data_AP = np.asarray(nii_AP.dataobj)
        data_AP = data_AP[..., 0:5]
        
        PATH_TOPUP = os.path.split(NIFTI_AP)[0]
        outname = os.path.join(PATH_TOPUP, "{}_{}_AP.nii.gz".format(sub, cur_run))
        print(outname)
        img = nb.Nifti1Image(data_AP, affine=nii_AP.affine, header=nii_AP.header)
        nb.save(img, outname)

		# PA
        nii_PA = nb.load(NIFTI_PA)
        data_PA = np.asarray(nii_PA.dataobj)
        data_PA = data_PA[..., 0:5]
        
        outname = os.path.join(PATH_TOPUP, "{}_{}_PA.nii.gz".format(sub, cur_run))
        img = nb.Nifti1Image(data_PA, affine=nii_PA.affine, header=nii_PA.header)
        nb.save(img, outname)
        
        new_data = np.concatenate((data_AP, data_PA), axis=-1)

		# // Save
        outname = os.path.join(PATH_TOPUP, "{}_{}_updown_phase.nii.gz".format(sub, cur_run))
        img = nb.Nifti1Image(new_data, affine=nii_AP.affine, header=nii_AP.header)	
        nb.save(img, outname)
        
    print("Finished.")

