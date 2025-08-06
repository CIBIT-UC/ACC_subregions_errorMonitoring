"""
brain voyager coregistration (BBR)

"""

import os, glob

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()
print(data_dir)
print('\n')

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print('Current participant: ',sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI','nifti','func','run*'))
    run_dir.sort()
    
    if sub_name == "P09":
        vmr_file = glob.glob(os.path.join(sub,'MRI','nifti','anat','vmr', '*_denoised_IIHC_IIHC.vmr'))[0]
    else:
        vmr_file = glob.glob(os.path.join(sub,'MRI','nifti','anat','vmr', '*_denoised_IIHC.vmr'))[0]
    
    vmr = bv.open_document(vmr_file)

    for run in run_dir[:-1]:
        
        print('Current run: ',os.path.basename(run))    
        
        fmr_file = glob.glob(os.path.join(run, 'topup', '*topup_THP0.01Hz.fmr'))[0]
                
   		#compute IA and FA
        vmr.coregister_fmr_to_vmr_using_bbr(fmr_file)

    print(f"Finished processing participant {sub_name}")  
    #vmr.close()
