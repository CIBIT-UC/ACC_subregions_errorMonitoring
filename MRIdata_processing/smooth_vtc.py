import os, glob

data_dir = glob.glob('F:/ACC_subregions/Data/P*')
data_dir.sort()
print(data_dir)
print('\n')

for sub in data_dir:
    sub_name = os.path.basename(sub)

    run_dir = glob.glob(os.path.join(sub,'MRI','nifti','func','R*'))
    run_dir.sort()
    
    if sub_name == "P09":
        vmr_file = glob.glob(os.path.join(sub,'MRI','nifti','anat', 'vmr', '*_denoised_IIHC_IIHC_ISO-1mm_MNI.vmr'))[0]
    else:
        vmr_file = glob.glob(os.path.join(sub,'MRI','nifti','anat', 'vmr', '*_denoised_IIHC_ISO-1mm_MNI.vmr'))[0]    
    
    vmr = bv.open(vmr_file)
    
    for run in run_dir[:-1]:
        
        print('Current participant: ',sub_name)
        print('Current run: ',run)    

        vtc_file = glob.glob(run + '/vtc/*BBR.vtc')[0]
        vmr.link_vtc(vtc_file) 
        print(vtc_file)
        print("Functional preprocessing: Spatial smoothing 2 voxels")
        
        ok_smt = vmr.smooth_spatial(2,'vx')

        print(f"  Performed spatial smoothing for {os.path.basename(run)}: {ok_smt}")

    print(f"Finished processing participant {sub_name}")  
    
