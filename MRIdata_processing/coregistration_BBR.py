"""
brain voyager coregistration (BBR)

"""

import os, glob

data_dir = glob.glob('F:\ACCsubregions_data\sub-*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print('Current participant: ',sub_name)

    vmr_file = glob.glob(os.path.join(sub,'derivatives','rawdata_bv','anat','*T1w_IIHC.vmr'))[0]
    vmr = bv.open_document(vmr_file)
    
    run_dir = glob.glob(os.path.join(sub,'func','run*'))
    run_dir.sort()

    for run in run_dir:
        
        print('Current run: ',os.path.basename(run))    
        
        fmr_file = glob.glob(os.path.join(run, 'topup', '*topup_THP0.01Hz.fmr'))[0]
                
   		#compute IA and FA
        vmr.coregister_fmr_to_vmr_using_bbr(fmr_file)

    print(f"Finished processing participant {sub_name}")  
    #vmr.close()
