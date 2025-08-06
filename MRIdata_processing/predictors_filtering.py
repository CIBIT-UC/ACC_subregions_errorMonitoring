import bvbabel
import matplotlib.pyplot as plt
from scipy import signal
import glob
import shutil

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    
    for run in run_dir[:-1]:
        
        run_name = os.path.basename(run)
        print(run_name)
        
        motion_file = glob.glob(os.path.join(run, 'stc_mc', '*.sdm'))[0]
        
        predictors_dir = glob.glob(os.path.join(run, 'topup', 'PhysioOut'))[0]
        
        cardiac_retro_file = glob.glob(os.path.join(predictors_dir, '*cardiac_RETROICOR.sdm'))[0]
        hr_crf_file = glob.glob(os.path.join(predictors_dir, '*HRCRF.sdm'))[0]
        
        resp_retro_file = glob.glob(os.path.join(predictors_dir, '*_resp_RETROICOR.sdm'))[0]
            
        rvt_rrf_file = glob.glob(os.path.join(predictors_dir, '*RVTRRF.sdm'))[0]
        
        pred_files = [motion_file, cardiac_retro_file, hr_crf_file, resp_retro_file, rvt_rrf_file]       

        for pred in pred_files:
            
            header, data = bvbabel.sdm.read_sdm(pred)
                        
            for i in range(len(data)):
                
                sig = data[i]['ValuesOfPredictor']
                filter = signal.butter(4, 0.008, 'hp', fs=1, output='sos')
                sig_filt = signal.sosfilt(filter, sig)
                
                if i!=len(data)-1 or (i==len(data)-1 and pred == motion_file):
                    data[i]['ValuesOfPredictor'] = sig_filt
                
            # Save SDM
            outname = predictors_dir + '\\' + os.path.basename(pred)[:-4] + '_filtered.sdm'
            bvbabel.sdm.write_sdm(outname, header, data)
