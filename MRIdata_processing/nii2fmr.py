# -*- coding: utf-8 -*-
"""
Nifti to fmr (following topup)
"""

from bvbabel import fmr
import os, glob
import nibabel as nb
import matplotlib.pyplot as plt
import numpy as np

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()
print(data_dir)
print('\n')

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)
    
    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    
    for run in run_dir[:-1]:
        print('current session: ', os.path.basename(run)) 
        
        nii_file = glob.glob(os.path.join(run, 'topup', '*SCCTBL_3DMCTS_topup.nii.gz'))[0]
        print('Current nifti file: ', os.path.basename(nii_file))
        
        nii = nb.load(nii_file)
        
        nii_data = np.asarray(nii.dataobj, dtype=np.uint16)
        
        # Extract nifti header information
        dims = nii_data.shape
        voxdims = [nii.header["pixdim"][1],
                   nii.header["pixdim"][2],
                   nii.header["pixdim"][3]]
        
        fmr_file = glob.glob(os.path.join(run, 'stc_mc', '*SCCTBL_3DMCTS.fmr'))[0]
        print('Current fmr file: ', os.path.basename(fmr_file))
        fmr_header, data = fmr.read_fmr(fmr_file)
        fmr_header["SliceThickness"] = 1.8
           
        fmr.write_fmr(os.path.join(os.path.dirname(nii_file),os.path.basename(fmr_file)[:-4]+'_topup.fmr'), fmr_header, nii_data)
