"""
Compute multi-runs GLM 

"""

import os
import glob

# =============================================================================

data_dir = glob.glob('F:\ACCsubregions_data\sub-*')
data_dir.sort()

vmr_file = 'F:/ACCsubregions_data/MNI_ICBM152_T1_NLIN_ASYM_09c_BRAIN.vmr' # BV template
doc = brainvoyager.open(vmr_file)

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    # // Testing batch script
    PATH_GLM = os.path.join(sub, 'MRI','GLM')

    if not os.path.exists(PATH_GLM):
        os.mkdir(PATH_GLM)
    
    doc.clear_multistudy_glm_definition()
    
    run_dir = glob.glob(os.path.join(sub,'func', 'run*'))
    run_dir.sort()
    
    print('Creating .MDM')
    for run in run_dir:
        run_name = os.path.basename(run)        
        print(run_name)

        PATH_VTC = os.path.join(run, 'vtc')
        vtc_file = glob.glob(os.path.join(PATH_VTC, '*2.00vx.vtc'))[0]
        PATH_SDM = os.path.join(run, 'topup','PhysioOut') 
        sdm = glob.glob(os.path.join(PATH_SDM, '*design_matrix.sdm'))[0]

        doc.add_study_and_dm(vtc_file, sdm)
    doc.save_multistudy_glm_definition_file(os.path.join(PATH_GLM, '{}_all_runs.mdm'.format(sub)))
        
