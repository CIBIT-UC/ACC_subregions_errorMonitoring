"""
Compute multi-runs GLM 

"""

import os
import glob

# =============================================================================

STUDY_PATH = "F:/ACC_subregions/Data"
SUBJ = ["P02","P03","P04","P05","P06","P07","P08","P09","P10","P11"]

PATH_GLM = os.path.join(STUDY_PATH, 'GLM','no_nordic')
if not os.path.exists(PATH_GLM):
    os.mkdir(PATH_GLM)

vmr_file = 'C:/Users/Camila Dias/Documents/BrainVoyager/MNITemplates/MNI_ICBM152_T1_NLIN_ASYM_09c_BRAIN.vmr'
doc = brainvoyager.open(vmr_file)
doc.clear_multistudy_glm_definition()

print('Creating .MDM')

for su in SUBJ:
    print('Working on {}'.format(su))
    
    if su == "P10":
        RUNS = ["run1", "run2", "run3", "run4", "run5"]
    else:
        RUNS = ["run1", "run2", "run3", "run4", "run5", "run6"]
    
    for itrun in RUNS:
        
        print(itrun)

        PATH_VTC = os.path.join(STUDY_PATH, su, 'MRI', 'nifti', 'func', itrun, 'vtc')
        PATH_SDM = os.path.join(STUDY_PATH, su, 'MRI', 'nifti', 'func', itrun, 'physio_data')
        sdm = glob.glob(os.path.join(PATH_SDM, 'EDA_design_matrix.sdm'))[0]
        vtc_file = glob.glob(os.path.join(PATH_VTC, '*2.00vx.vtc'))[0]
        doc.add_study_and_dm(vtc_file, sdm)
        
doc.save_multistudy_glm_definition_file(os.path.join(PATH_GLM, 'GLM_smooth2vx.mdm'))
