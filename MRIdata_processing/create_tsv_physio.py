import csv
import glob

data_dir = glob.glob('F:\ACCsubregions_data\sub-*')
data_dir.sort()

tsv_rows = []

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)
    print(sub)

    run_dir = glob.glob(os.path.join(sub, 'func','run*'))
    run_dir.sort()
    
    prt_dir = glob.glob(os.path.join(sub,'beh','*.prt'))
    prt_dir.sort()
    
    for nrun in range(0,len(run_dir)):
        
        run_name = os.path.basename(run_dir[nrun])
        print(run_name)
    
        physio_dir = glob.glob(os.path.join(sub,'func'))[0]
        json_file_edaresp = glob.glob(os.path.join(physio_dir, '*edaresp_physio.json'))[nrun]
        json_file_pulse = glob.glob(os.path.join(physio_dir, '*pulse_physio.json'))[nrun]
        
        fmr_dir = glob.glob(os.path.join(run_dir[nrun],'topup'))[0]
        fmr_file = glob.glob(os.path.join(fmr_dir, '*Hz.fmr'))[0]
        sdm_file = "na"

        prt_file = prt_dir[nrun]
        
        tsv_rows.append([json_file_edaresp,json_file_pulse,fmr_file,sdm_file,prt_file])
        
tsvFileName = 'F:/ACCsubregions_data/tsv_physio_files_allParticipants.tsv'

# Write tsv_file to run BatchProcessingPhysioFiles in batch mode
with open(tsvFileName, 'w') as tsvfile:
    #csv writer to write in tsv file
    tsv_writer = csv.writer(tsvfile, delimiter='\t')
    #write rows
    tsv_writer.writerows(tsv_rows)
    #close csv file
    tsvfile.close()
    pass
