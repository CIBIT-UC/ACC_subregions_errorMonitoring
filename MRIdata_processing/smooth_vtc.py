import os, glob

data_dir = glob.glob('F:/ACCsubregions_data/sub-*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub)
    
    vmr_file = glob.glob(os.path.join(sub,'derivatives','rawdata_bv','anat', '*T1w_IIHC_ISO-1mm_MNI.vmr'))[0]    
    vmr = bv.open(vmr_file)
    
    run_dir = glob.glob(os.path.join(sub,'func','run*'))
    run_dir.sort()
    
    for run in run_dir:
        
        print('Current participant: ',sub_name)
        print('Current run: ',run)    

        vtc_file = glob.glob(run + '/vtc/*BBR.vtc')[0]
        vmr.link_vtc(vtc_file) 
        print(vtc_file)
        print("Functional preprocessing: Spatial smoothing 2 voxels")
        
        ok_smt = vmr.smooth_spatial(2,'vx')

        print(f"  Performed spatial smoothing for {os.path.basename(run)}: {ok_smt}")

    print(f"Finished processing participant {sub_name}")  
    
