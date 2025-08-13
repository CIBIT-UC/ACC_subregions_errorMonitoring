# // Normalize .vmr to MNI space

import os
import glob

# =============================================================================
data_dir = glob.glob('F:/ACCsubregions_data/sub-*')
data_dir.sort()

for sub in data_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)
   
    VMR = glob.glob(os.path.join(sub,'derivatives','rawdata_bv','anat','*IIHC.vmr'))[0]
    print(os.path.split(VMR)[1][:-4])
    doc_vmr = bv.open(VMR)
    
    iso_vmr_file = os.path.split(VMR)[0] + "/" + os.path.split(VMR)[1][:-4] + "_ISO-1mm.vmr"
    doc_vmr.transform_to_std_isovoxel(1, iso_vmr_file) 
    doc_vmr_iso = bv.open(iso_vmr_file)
    
    doc_vmr_iso.normalize_to_mni_space()
   
