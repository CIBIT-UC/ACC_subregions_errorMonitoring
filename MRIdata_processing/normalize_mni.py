# // Normalize .vmr to MNI space

import os
import glob

# =============================================================================
STUDY_PATH = "F:\ACC_subregions\Data"
SUBJ = ["P02","P03","P04","P05","P06","P07","P08","P09","P10","P11"]

for su in SUBJ:
   
    VMR = glob.glob(os.path.join(STUDY_PATH, su,'MRI','nifti','anat','vmr','*IIHC.vmr'))[0]
    print(os.path.split(VMR)[1][:-4])
    doc_vmr = bv.open(VMR)
    
    iso_vmr_file = os.path.split(VMR)[0] + "/" + os.path.split(VMR)[1][:-4] + "_ISO-1mm.vmr"
    doc_vmr.transform_to_std_isovoxel(1, iso_vmr_file) 
    doc_vmr_iso = bv.open(iso_vmr_file)
    
    doc_vmr_iso.normalize_to_mni_space()