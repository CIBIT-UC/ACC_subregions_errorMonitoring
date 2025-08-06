"""
brain voyager FMR temporal filtering

"""

import os, glob

data_dir = glob.glob('F:/ACC_subregions/Data/P*')
data_dir.sort()
print(data_dir)
print('\n')

for sub in data_dir:
    sub_name = os.path.basename(sub)

    run_dir = glob.glob(os.path.join(sub,'MRI','nifti','func','R*'))
    run_dir.sort()
    
    for run in run_dir[:-1]:
        
        print('Current participant: ',sub_name)
        print('Current run: ',run)    
        fmr_file = glob.glob(run + '/topup/*topup.fmr')[0]
        print("Functional preprocessing: Temporal Filtering 0.008 Hz")
        fmr = bv.open(fmr_file)
        if fmr != None:
            ok_tf = fmr.filter_temporal_highpass_fft(0.008,'Hz')
            preprocessed_file_name = fmr.preprocessed_fmr_name  # contains full path
            fmr.close()

            print(f"  performed Temporal filtering for run {os.path.basename(fmr_file)}: {ok_tf}")
            print(f" Output file: {preprocessed_file_name}")
            
        else:
            print(f"  Error loading {os.basename(fmr_file)} of this participant")

    print(f"Finished processing participant {sub_name}")  
    