"""
Compute multi-runs GLM 

"""

import os
import glob

# =============================================================================

STUDY_PATH = "F:/ACC_subregions/Data"
SUBJ = ["P02","P03","P04","P05","P06","P07","P08","P09","P10","P11"]

vmr_file = 'C:/Users/Camila Dias/Documents/BrainVoyager/MNITemplates/MNI_ICBM152_T1_NLIN_ASYM_09c_BRAIN.vmr'

for su in SUBJ:
    print('Working on {}'.format(su))
    # // Testing batch script
    PATH_VMR = os.path.join(STUDY_PATH, su, 'MRI', 'nifti', 'anat', 'vmr')
    PATH_GLM = os.path.join(STUDY_PATH, su, 'MRI', 'nifti', 'GLM')

    if not os.path.exists(PATH_GLM):
        os.mkdir(PATH_GLM)
        
    doc = brainvoyager.open(vmr_file)
    doc.clear_multistudy_glm_definition()
    
    if su == "P10":
        RUNS = ["run1", "run2", "run3", "run4", "run5"]
    else:
        RUNS = ["run1", "run2", "run3", "run4", "run5", "run6"]

    print('Creating .MDM')
    for itrun in RUNS:
        
        print(itrun)

        PATH_VTC = os.path.join(STUDY_PATH, su, 'MRI', 'nifti', 'func', itrun, 'vtc')
        vtc_file = glob.glob(os.path.join(PATH_VTC, '*2.00vx.vtc'))[0]
        print(vtc_file)
        PATH_SDM = os.path.join(STUDY_PATH, su, 'MRI', 'nifti', 'func', itrun, 'topup', 'PhysioOut') 
        sdm = glob.glob(os.path.join(PATH_SDM, '*_design_matrix.sdm'))[0]

        doc.add_study_and_dm(vtc_file, sdm)
    doc.save_multistudy_glm_definition_file(os.path.join(PATH_GLM, '{}_GLM_moothing_2vx_template.mdm'.format(su)))
        
