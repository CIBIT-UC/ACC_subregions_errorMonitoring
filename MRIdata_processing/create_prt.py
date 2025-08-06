"""Write BrainVoyager PRT (protocol) file using bvbabel."""

import os, glob
import bvbabel
import pandas as pd
import numpy as np

data_dir = glob.glob('F:\ACC_subregions\Data\P*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)
    
    prt_dir = glob.glob(os.path.join(sub,'protocol', '*.csv'))
    prt_dir.sort()
    
    for file_prt in prt_dir:
        
        protocol = pd.read_csv(file_prt)
        
        conditions = ["Instruction", "Correct", "Error", "Correct_f", "Error_f", "Fdbck_corr", "Fdbck_err", "Obs_corr", "Obs_err", "Change_rule", "Catch_trial", "Baseline"]
        n_conds = len(conditions)
        
        conds = protocol.Condition.unique()

        data = [dict.fromkeys(["NameOfCondition", "NrOfOccurances", "Time start", "Time stop", "Color"],[]) for cond in range(n_conds)]

        for cond in range(n_conds):
    
            data[cond]["NameOfCondition"] = conditions[cond]
            
            if conditions[cond] in conds:
    
                protocol_cond = protocol.loc[protocol['Condition']==conditions[cond]]
                
                data[cond]["NrOfOccurances"] = len(protocol_cond)
                data[cond]["Time start"] = np.asarray(round(protocol_cond['Onset_time']), dtype=int)
                    
                if conditions[cond] == "Baseline" or conditions[cond] == "Catch_trial" or conditions[cond] == "Change_rule":
                    data[cond]["Time stop"] = np.asarray(round(protocol_cond['Onset_time']+protocol_cond['Duration']-1), dtype=int)
                else:
                    data[cond]["Time stop"] = np.asarray(round(protocol_cond['Onset_time']), dtype=int)
                    
            else:
                
                data[cond]["NrOfOccurances"] = 0
                data[cond]["Time start"] = []
                data[cond]["Time stop"] = []
    
        data[list(conditions).index("Instruction")]["Color"] = [195, 195, 195]
        data[list(conditions).index("Change_rule")]["Color"] = [255, 255, 0]
        data[list(conditions).index("Baseline")]["Color"] = [0, 204, 204]
        data[list(conditions).index("Error")]["Color"] = [255, 0, 0]
        data[list(conditions).index("Correct")]["Color"] = [0, 210, 0]
        data[list(conditions).index("Error_f")]["Color"] = [102, 0, 0]
        data[list(conditions).index("Correct_f")]["Color"] = [0, 102, 0]
        data[list(conditions).index("Fdbck_err")]["Color"] = [51, 0, 0]
        data[list(conditions).index("Fdbck_corr")]["Color"] = [0, 51, 0]
        data[list(conditions).index("Obs_err")]["Color"] = [255, 153, 153]
        data[list(conditions).index("Obs_corr")]["Color"] = [153, 255, 153]
        data[list(conditions).index("Catch_trial")]["Color"] = [153, 51, 255]

        header = dict.fromkeys(["FileVersion", "ResolutionOfTime", "Experiment", "BackgroundColor", "TextColor", \
        "TimeCourseColor", "TimeCourseThick", "ReferenceFuncColor", "ReferenceFuncThick", "NrOfConditions"],[])

        header["FileVersion"] = '2'
        header["ResolutionOfTime"] = 'Volumes'
        header["Experiment"] = 'ACC_subregions'
        header["BackgroundColor"] = '0 0 0'
        header["TextColor"] = '255 255 255'
        header["TimeCourseColor"] = '255 255 255'
        header["TimeCourseThick"] = '3'
        header["ReferenceFuncColor"] = '0 0 80'
        header["ReferenceFuncThick"] = '3'
        header["NrOfConditions"] = n_conds

        # Save PRT
        basename = file_prt.split(os.extsep, 1)[0]
        outname = "{}.prt".format(basename)
        bvbabel.prt.write_prt(outname, header, data)

print("Finished.")
