import csv
import glob

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()

tsv_rows = []

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    
    prt_dir = glob.glob(os.path.join(sub,'protocol', '*.prt'))
    prt_dir.sort()
    
    for n_run in range(0,len(run_dir)-1):
        
        run_name = os.path.basename(run_dir[n_run])
        print(run_name)
        
        fmr_dir = glob.glob(os.path.join(run_dir[n_run],'topup'))[0]
        physio_dir = glob.glob(os.path.join(run_dir[n_run],'physio_data'))[0]
        json_file_biopac = glob.glob(os.path.join(physio_dir, '*.json'))[0]
        json_file_siemens = glob.glob(os.path.join(fmr_dir, '*.json'))[0]
        fmr_file = glob.glob(os.path.join(fmr_dir, '*Hz.fmr'))[0]
        sdm_file = "na"

        prt_file = prt_dir[n_run]
        
        tsv_rows.append([json_file_biopac,json_file_siemens,fmr_file,sdm_file,prt_file])
        
tsvFileName = 'F:/ACC_subregions/Data/tsv_physio_files_allParticipants.tsv'

# Write tsv_file to run BatchProcessingPhysioFiles in batch mode
with open(tsvFileName, 'w') as tsvfile:
    #csv writer to write in tsv file
    tsv_writer = csv.writer(tsvfile, delimiter='\t')
    #write rows
    tsv_writer.writerows(tsv_rows)
    #close csv file
    tsvfile.close()
    pass
    