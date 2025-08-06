# // Create VTC

import numpy as np
import os
import glob

# =============================================================================
STUDY_PATH = "F:\ACC_subregions\Data"
SUBJ = ["P02","P03","P04","P05","P06","P07","P08","P09","P10","P11"]

for su in SUBJ:
    
    if su == "P10":
        RUNS = ["run1","run2","run3","run4","run5"]
    else:
        RUNS = ["run1","run2","run3","run4","run5","run6"]
   
    VMR = glob.glob(os.path.join(STUDY_PATH, su,'MRI','nifti','anat','vmr','*IIHC_ISO-1mm.vmr'))[0]
    doc_vmr = bv.open(VMR)
    
    mni_trf_file = glob.glob(os.path.join(STUDY_PATH, su,'MRI','nifti','anat','vmr','*trf'))[0]
    
    for fmr_run in RUNS:
        
        # Input files
        
        coreg_ia_trf_file = glob.glob(os.path.join(STUDY_PATH, su,'MRI','nifti','func',fmr_run,'topup','*IA.trf'))[0]
        coreg_fa_trf_file = glob.glob(os.path.join(STUDY_PATH, su,'MRI','nifti','func',fmr_run,'topup','*FA.trf'))[0]
        
        PATH_OUT = os.path.join(STUDY_PATH,su,'MRI','nifti','func',fmr_run,'vtc')
        
        if os.path.isdir(PATH_OUT) is False:
            os.mkdir(PATH_OUT) 
        
        fmr_file = glob.glob(os.path.join(STUDY_PATH, su,'MRI','nifti','func',fmr_run,'topup','*topup_THP0.01Hz.fmr'))[0]

        #// Output name
        VTC = PATH_OUT + "\\" + os.path.basename(fmr_file[:-4]) + "_BBR.vtc"
        print(VTC)
        
        vtc_file = VTC
        #// 2 means we are using trilinear interpolation
        doc_vmr.create_vtc_in_mni_space(fmr_file, coreg_ia_trf_file, coreg_fa_trf_file, mni_trf_file, vtc_file, 2, 1)
        
