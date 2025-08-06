from PhysioCorr import ConvertBiopacAcqToBIDS
from brainvoyagertools import prt, sdm
import csv
import shutil
import bvbabel
import glob

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()

tsv_rows = []

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    
    siemens_dir = glob.glob(os.path.join(sub,'Physio_Siemens', '*.IMA'))
    siemens_dir.sort()
    biopac_dir = glob.glob(os.path.join(sub,'Physio_Biopac', '*.acq'))
    biopac_dir.sort()
    
    for n_run in range(0,len(run_dir)-1):
        
        run_name = os.path.basename(run_dir[n_run])
        print(run_name)
        
        files_dir = os.path.join(run_dir[n_run],'physio_data')
        
        if os.path.isdir(files_dir) is False:
            os.mkdir(files_dir) 
        
        shutil.copyfile(biopac_dir[n_run], files_dir + '\\' + os.path.basename(biopac_dir[n_run]))
        shutil.copyfile(siemens_dir[n_run], files_dir + '\\' + os.path.basename(siemens_dir[n_run]))

        files_dir = files_dir + '\\'      
        
        file_fmr = glob.glob(os.path.join(run_dir[n_run], 'topup', '*Hz.fmr'))[0]
        print(file_fmr)
        header, data = bvbabel.fmr.read_fmr(file_fmr)
        n_vols = header['NrOfVolumes']  

        # Convert Biopac .acq file to .tsv
        ConvertBiopacAcqToBIDS.convert_biopac(files_dir, n_vols)

        file_siemens = glob.glob(os.path.join(files_dir,'*.IMA'))[0]
        
        tsv_rows.append([file_siemens, file_fmr])
        
tsvFileName = 'F:/ACC_subregions/Data/tsv_file_pulse_allParticipants.tsv'

# Write tsv_file to run SavePhysiologInBIDSfrom_readCMRRPhysio in batch mode
with open(tsvFileName, 'w') as tsvfile:
    #csv writer to write in tsv file
    tsv_writer = csv.writer(tsvfile, delimiter='\t')
    #write rows
    tsv_writer.writerows(tsv_rows)
    #close csv file
    tsvfile.close()
    pass
