#ACC subregions - fMRI preprocessing - Slice timing and motion correction

import os, glob

prep_dir = glob.glob('F:\ACC_subregions\Data\P*')
prep_dir.sort()

for sub in prep_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    print(run_dir)
        
    for run in run_dir:
        
        print('current run: ',os.path.basename(run)) 
        
        fmr_file = glob.glob(run + '/stc_mc/*noNV.fmr')[0]
        fmr_data = bv.open_document(fmr_file)
        
        print("Functional preprocessing: SSTC_3DMC")
        if fmr_data != None:
            
            ok_sstc = fmr_data.correct_slicetiming_using_timingtable(1)
            preprocessed_file_name = fmr_data.preprocessed_fmr_name  # contains full path
        
            if run == run_dir[0]:
                target_fmr = preprocessed_file_name
                
            fmr = brainvoyager.open_document(preprocessed_file_name)
            print(f"  performed SSTC for run {os.path.basename(fmr_file)}: {ok_sstc}")
            ok_mc = fmr.correct_motion_to_run_ext(target_fmr, 0, 2, True, 100, False, True)
            fmr.close()
            print(f"  performed 3DMC for run {os.path.basename(fmr_file)}: {ok_mc}")
        else:
            print(f"  Error loading {os.basename(nifti_file)} of participant")
    print(f"Finished processing participant {sub_name}")  
