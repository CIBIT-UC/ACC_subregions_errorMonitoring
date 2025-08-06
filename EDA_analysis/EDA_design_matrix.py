import bvbabel
import glob
import os

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()

EDA_sdm_ex = 'F:\\ACC_subregions\\Data\\P02\\MRI\\nifti\\func\\run1\\physio_data\\EDA_design_matrix.sdm'
header_EDA_ex, data_EDA_ex = bvbabel.sdm.read_sdm(EDA_sdm_ex)

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    
    for run in run_dir[:-1]:
        
        run_name = os.path.basename(run)
        print(run_name)

        # EDA phasic and tonic components

        phasic_file = glob.glob(os.path.join(run, 'physio_data', 'phasic_EDA_sparsEDA.sdm'))[0]
        tonic_file = glob.glob(os.path.join(run, 'physio_data', 'tonic_EDA_sparsEDA.sdm'))[0]

        header_phasic, data_phasic = bvbabel.sdm.read_sdm(phasic_file)
        header_tonic, data_tonic = bvbabel.sdm.read_sdm(tonic_file)

        data_EDA = data_EDA_ex
        header_EDA = header_EDA_ex
        header_EDA['NrOfDataPoints'] = header_phasic['NrOfDataPoints']
        data_EDA[0] = data_phasic[0]
        data_EDA[1] = data_tonic[0]

        # Noise predictors

        noise_preds_dir = glob.glob(os.path.join(run, 'topup', 'PhysioOut'))[0]

        motion_file = glob.glob(os.path.join(noise_preds_dir, '*3DMC_filtered.sdm'))[0]
        R_cardiac_file = glob.glob(os.path.join(noise_preds_dir, '*cardiac_RETROICOR_filtered.sdm'))[0]
        HR_file = glob.glob(os.path.join(noise_preds_dir, '*HRCRF_filtered.sdm'))[0]
        R_resp_file = glob.glob(os.path.join(noise_preds_dir, '*resp_RETROICOR_filtered.sdm'))[0]
        RVT_file = glob.glob(os.path.join(noise_preds_dir, '*RVTRRF_filtered.sdm'))[0]

        noise_preds_files = [motion_file, R_cardiac_file, HR_file, R_resp_file, RVT_file]

        ii = 2
        for i in range(0,len(noise_preds_files)):

            header_nr, data_nr = bvbabel.sdm.read_sdm(noise_preds_files[i])
            if header_nr['IncludesConstant'] == 1:
                data_EDA[ii:ii+len(data_nr)-1] = data_nr[:-1]
                data_constant = data_nr[-1]
                ii = ii+len(data_nr)-1
            else:
                data_EDA[ii:ii+len(data_nr)] = data_nr
                ii = ii + len(data_nr)

        data_EDA[-1] = data_constant

        # Save SDM
        outname = os.path.join(run, 'physio_data') + '\\' + 'EDA_design_matrix.sdm.'
        bvbabel.sdm.write_sdm(outname, header_EDA, data_EDA)
