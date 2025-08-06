import glob, os
import math

data_dir = 'F:\ACC_subregions\Data'
SUBJ = ["P02","P03","P04","P05","P06","P07","P08","P09","P10","P11"]

for sub in SUBJ:
    
    vmr_file = glob.glob(os.path.join(data_dir,sub,'MRI','nifti','anat','vmr','*denoised.vmr'))[0]
    print('Processing file: ', os.path.basename(vmr_file))
    docVMR = brainvoyager.open_document(vmr_file)
    
    print("      IIHC and brain extration...")
    docVMR.correct_intensity_inhomogeneities() # command is run in place, current document is updated immediately
    docVMR.close()
    
    print('Done')
