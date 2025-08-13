import glob, os
import math

data_dir = glob.glob('F:/ACCsubregions_data/sub-*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)
    
    nifti_file = glob.glob(os.path.join(sub,'anat','*_T1w.nii.gz'))[0]
    bv.open_document(nifti_file)
    
    vmr_file = glob.glob(sub + '/derivatives/rawdata_bv/anat/*_T1w.vmr')[0]
    
    print('Processing file: ', os.path.basename(vmr_file))
    docVMR = brainvoyager.open_document(vmr_file)
    
    print("      IIHC and brain extration...")
    docVMR.correct_intensity_inhomogeneities() # command is run in place, current document is updated immediately
    docVMR.close()
    
    print('Done')
