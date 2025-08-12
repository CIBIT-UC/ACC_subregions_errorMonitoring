
"""
    Create topup input data (nifti)
    It creates a nifti file that contains 10 volumes: 5 AP + 5 PA

"""

import os
import numpy as np
import nibabel as nb
import glob

STUDY_PATH = glob.glob("F:\ACCsubregions_data\sub-*")
STUDY_PATH.sort()

for sub in STUDY_PATH:
    
    sub_name = os.path.basename(sub)
    print(sub_name)
      
    NIFTI_PA = glob.glob(os.path.join(sub, 'fmap', '*.nii'))[0]
    
    run_dir = glob.glob(os.path.join(sub,'func','run*'))
    run_dir.sort()
        
    for cur_run in run_dir:
        run_name = os.path.basename(cur_run)
        print('Working on {} '.format(run_name))
        NIFTI_AP = glob.glob(os.path.join(cur_run, 'topup', '*.nii.gz'))[0]
        
		# // Load data
		# AP
        nii_AP = nb.load(NIFTI_AP)
        data_AP = np.asarray(nii_AP.dataobj)
        data_AP = data_AP[..., 0:5]
        
        PATH_TOPUP = os.path.split(NIFTI_AP)[0]
        outname = os.path.join(PATH_TOPUP, "{}_{}_AP.nii.gz".format(sub_name, run_name))
        img = nb.Nifti1Image(data_AP, affine=nii_AP.affine, header=nii_AP.header)
        nb.save(img, outname)

		# PA
        nii_PA = nb.load(NIFTI_PA)
        data_PA = np.asarray(nii_PA.dataobj)
        data_PA = data_PA[..., 0:5]
        
        outname = os.path.join(PATH_TOPUP, "{}_{}_PA.nii.gz".format(sub_name, run_name))
        img = nb.Nifti1Image(data_PA, affine=nii_PA.affine, header=nii_PA.header)
        nb.save(img, outname)
        
        new_data = np.concatenate((data_AP, data_PA), axis=-1)

		# // Save
        outname = os.path.join(PATH_TOPUP, "{}_{}_updown_phase.nii.gz".format(sub_name, run_name))
        img = nb.Nifti1Image(new_data, affine=nii_AP.affine, header=nii_AP.header)	
        nb.save(img, outname)
        
    print("Finished.")
	
