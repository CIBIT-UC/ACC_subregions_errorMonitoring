# // Create VTC

import numpy as np
import os
import glob

# =============================================================================
data_dir = glob.glob('F:\ACCsubregions_data\sub-*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print('Current participant: ',sub_name)
   
    VMR = glob.glob(os.path.join(sub,'derivatives','rawdata_bv','anat','*IIHC_ISO-1mm.vmr'))[0]
    doc_vmr = bv.open(VMR)
    
    mni_trf_file = glob.glob(os.path.join(sub,'derivatives','rawdata_bv','anat','*trf'))[0]
    
    run_dir = glob.glob(os.path.join(sub,'func','run*'))
    run_dir.sort()
    
    for fmr_run in run_dir:
        
        # Input files
        
        coreg_ia_trf_file = glob.glob(os.path.join(sub,'func',fmr_run,'topup','*IA.trf'))[0]
        coreg_fa_trf_file = glob.glob(os.path.join(sub,'func',fmr_run,'topup','*FA.trf'))[0]
        
        PATH_OUT = os.path.join(sub,'func',fmr_run,'vtc')
        
        if os.path.isdir(PATH_OUT) is False:
            os.mkdir(PATH_OUT) 
        
        fmr_file = glob.glob(os.path.join(sub,'func',fmr_run,'topup','*topup_THP0.01Hz.fmr'))[0]

        #// Output name
        VTC = PATH_OUT + "\\" + os.path.basename(fmr_file[:-4]) + "_BBR.vtc"
        print(VTC)
        
        vtc_file = VTC
        #// 2 means we are using trilinear interpolation
        doc_vmr.create_vtc_in_mni_space(fmr_file, coreg_ia_trf_file, coreg_fa_trf_file, mni_trf_file, vtc_file, 2, 1)
        
