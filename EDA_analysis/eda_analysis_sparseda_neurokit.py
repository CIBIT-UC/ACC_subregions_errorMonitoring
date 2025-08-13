import neurokit2 as nk
import matplotlib
import matplotlib.pyplot as plt
import numpy as np
import json
from bvbabel.prt import read_prt
import os
import glob
from scipy.signal import decimate
import bvbabel
import pandas as pd
matplotlib.use('Qt5Agg')

path = 'F:/ACCsubregions_data/'
data_dir = glob.glob('F:/ACCsubregions_data/sub-*')
data_dir.sort()

sdm_ex = glob.glob(os.path.join(data_dir[0], 'func', 'run-01', 'topup', 'PhysioOut', '*design_matrix.sdm'))[0]
header, data = bvbabel.sdm.read_sdm(sdm_ex)

EDA_tonic_df = pd.DataFrame()
EDA_tonic_norm_df = pd.DataFrame()
df_phasic_tonic = pd.DataFrame()

for SUBJ in data_dir:

    sub = os.path.basename(SUBJ)
    print('Current participant: ', sub)

    beh_dir = glob.glob(os.path.join(SUBJ, 'beh'))[0]
    func_dir = glob.glob(os.path.join(SUBJ, 'func'))[0]
    run_dir = glob.glob(os.path.join(func_dir, 'run*'))
    run_dir.sort()

    mean_EDA_tonic = []
    mean_EDA_tonic_norm = []

    df_ind = pd.DataFrame()

    for nrun in range(0,len(run_dir)):

        print('Current run: ', os.path.basename(run_dir[nrun]))

        json_info = json.load(open(glob.glob(os.path.join(func_dir, '*edaresp_physio.json'))[nrun]))
        signals = np.loadtxt(glob.glob(os.path.join(func_dir, '*edaresp_physio.tsv.gz'))[nrun])
        
        # cut signal between the first and the last trigger
        start = np.where(np.floor(signals[:,2])==1)[0][0]
        stop = np.where(np.floor(signals[:,2])==1)[0][-1]

        signals = signals[start:stop, :]

        prt_file = glob.glob(os.path.join(beh_dir, '*.prt'))[nrun]
        hdr, prt_data = read_prt(prt_file)

        # Process the raw EDA signal using Neurokit (with SparsEDA method)

        # This function outputs two elements, a dataframe containing the different signals (e.g., the raw signal, clean signal,
        # SCR samples marking the different features etc.), and a dictionary containing information about the Skin Conductance Response
        # (SCR) peaks (e.g., onsets, peak amplitude etc.).

        processed_eda, info = nk.eda_process(signals[:,1], sampling_rate=json_info['SamplingFrequency'], method = 'sparsEDA', method_cleaning = 'neurokit', method_peaks = 'neurokit')

        result_corr = next((item for item in prt_data if item["NameOfCondition"] == "Correct"), None)
        result_err = next((item for item in prt_data if item["NameOfCondition"] == "Error"), None)
        result_fdbck_corr = next((item for item in prt_data if item["NameOfCondition"] == "Fdbck_corr"), None)
        result_fdbck_err = next((item for item in prt_data if item["NameOfCondition"] == "Fdbck_err"), None)
        result_obs_corr = next((item for item in prt_data if item["NameOfCondition"] == "Obs_corr"), None)
        result_obs_err = next((item for item in prt_data if item["NameOfCondition"] == "Obs_err"), None)
        result_others = next((item for item in prt_data if
                              item["NameOfCondition"] == "Instruction" or item["NameOfCondition"] == "Correct_f" or
                              item["NameOfCondition"] == "Error_f" or item["NameOfCondition"] == "Change_rule" or
                              item["NameOfCondition"] == "Catch_trial"), None)

        if len(result_corr['Time start']) > 0 or len(result_err['Time start']) > 0:
            onsets = [x for lst in [result_corr['Time start'], result_err['Time start'], result_others['Time start']] for x in lst]
            conditions = (["Correct"] * len(result_corr['Time start']) + ["Error"] * len(result_err['Time start']) +
                          ["Other"] * len(result_others['Time start']))

        elif len(result_fdbck_corr['Time start']) > 0 or len(result_fdbck_err['Time start']) > 0:
            onsets = [x for lst in [result_fdbck_corr['Time start'], result_fdbck_err['Time start'], result_others['Time start']] for x in lst]
            conditions = ["Fdbck_corr"] * len(result_fdbck_corr['Time start']) + ["Fdbck_err"] * len(
                result_fdbck_err['Time start']) + ["Other"] * len(result_others['Time start'])

        elif len(result_obs_corr['Time start']) > 0 or len(result_obs_err['Time start']) > 0:
            onsets = [x for lst in [result_obs_corr['Time start'], result_obs_err['Time start'], result_others['Time start']] for x in lst]
            conditions = ["Obs_corr"] * len(result_obs_corr['Time start']) + ["Obs_err"] * len(
                result_obs_err['Time start']) + ["Other"] * len(result_others['Time start'])

        epochs = nk.epochs_create(processed_eda, events=[x * json_info['SamplingFrequency'] for x in onsets], sampling_rate=json_info['SamplingFrequency'], epochs_start=0.5, epochs_end=6,
                                  event_labels=None, event_conditions=conditions, baseline_correction=False)

        # Extract events
        events = nk.eda_eventrelated(epochs)
        
        events_dir = os.path.join(run_dir[nrun], 'EDA')
        
        if ~os.path.isdir(events_dir):
            os.makedirs(events_dir)

        events.to_csv(os.path.join(events_dir,'events_05_6_all_conds.csv'), index=False)

        # Extract clean EDA and SCR features
        cleaned = processed_eda["EDA_Clean"]
        features = [info["SCR_Onsets"], info["SCR_Peaks"], info["SCR_Recovery"]]

        # Visualize SCR features in cleaned EDA signal
        plot = nk.events_plot(features, processed_eda["EDA_Raw"], color=['red', 'blue', 'orange'])

        ids = [x / json_info['SamplingFrequency'] for x in list(range(0, len(processed_eda["EDA_Phasic"])))]

        fig, ax = plt.subplots()
        ax.plot(ids, processed_eda["EDA_Clean"])
        ax.plot(ids, processed_eda["EDA_Tonic"])

        fig, ax = plt.subplots()
        ax.plot(ids, processed_eda["EDA_Phasic"])
        plt.show()

        output_file1 = os.path.join(events_dir, 'phasic_EDA_sparsEDA.sdm')
        output_file2 = os.path.join(events_dir, 'tonic_EDA_sparsEDA.sdm')

        EDA_phasic = processed_eda["EDA_Phasic"]

        downsampled_EDA_phasic = decimate(EDA_phasic, 2000)

        fig, ax = plt.subplots()
        ax.plot(ids, processed_eda["EDA_Phasic"])

        fig, ax = plt.subplots()
        ax.plot(range(0,len(downsampled_EDA_phasic)), downsampled_EDA_phasic)
        plt.show()
        
        header_eda_p = header
        header_eda_p['NrOfPredictors'] = 1
        header_eda_p['NrOfDataPoints'] = len(downsampled_EDA_phasic)
        header_eda_p['IncludesConstant'] = 0
        header_eda_p['FirstConfoundPredictor'] = 2

        data_eda_p = [data[0]]
        data_eda_p[0]['NameOfPredictor'] = 'EDA_phasic'
        data_eda_p[0]['ValuesOfPredictor'] = downsampled_EDA_phasic

        bvbabel.sdm.write_sdm(output_file1, header_eda_p, data_eda_p) # Extract sdm with phasic EDA

        EDA_tonic = processed_eda["EDA_Tonic"]
        EDA_tonic_norm = (EDA_tonic - EDA_tonic.min()) / (EDA_tonic.max() - EDA_tonic.min())
        mean_EDA_tonic.append(np.mean(EDA_tonic))
        mean_EDA_tonic_norm.append(np.mean(EDA_tonic_norm))

        downsampled_EDA_tonic = decimate(EDA_tonic, 2000)

        ids = [x / json_info['SamplingFrequency'] for x in list(range(0, len(processed_eda["EDA_Phasic"])))]

        fig, ax = plt.subplots()
        ax.plot(ids, processed_eda["EDA_Tonic"])

        fig, ax = plt.subplots()
        ax.plot(range(0, len(downsampled_EDA_tonic)), downsampled_EDA_tonic)
        plt.show()

        header_eda_t = header_eda_p

        data_eda_t = data_eda_p
        data_eda_t[0]['NameOfPredictor'] = 'EDA_tonic'
        data_eda_t[0]['ValuesOfPredictor'] = downsampled_EDA_tonic

        bvbabel.sdm.write_sdm(output_file2, header_eda_t, data_eda_t) # Extract sdm with phasic EDA

        concatenated_list = list(zip(np.full(len(downsampled_EDA_tonic), sub), np.full(len(downsampled_EDA_tonic), os.path.basename(run_dir[nrun])), list(downsampled_EDA_phasic), list(downsampled_EDA_tonic)))

        df_run = pd.DataFrame(concatenated_list)

        df_ind = pd.concat([df_ind, df_run], axis=0)

    df_phasic_tonic = pd.concat([df_phasic_tonic, df_ind], axis=0)
df_phasic_tonic.to_csv(os.path.join(path,'EDA_phasic_tonic.csv'), index=False)

