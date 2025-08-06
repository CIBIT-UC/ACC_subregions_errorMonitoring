"""Read BrainVoyager FMR file format and convert it to nifti for topup."""

import os
import numpy as np
import nibabel as nb
import bvbabel
import os, glob

prep_dir = glob.glob('F:\ACC_subregions\Data\P*')
prep_dir.sort()

for sub in prep_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)
        
    run_dir = glob.glob(os.path.join(sub, "MRI", "nifti", "func", 'run*'))
    run_dir.sort()

    for run in run_dir:
        print('current run: ',os.path.basename(run))
            
        fmr_file = glob.glob(run + '\\stc_mc\\*SCCTBL_3DMCTS.fmr')[0]
        print('Current fmr file: ', os.path.basename(fmr_file))

        # Load fmr
        header, data = bvbabel.fmr.read_fmr(fmr_file)
        
        path_fmr = os.path.join(run, 'topup')
        
        if os.path.isdir(path_fmr) is False:
            os.mkdir(path_fmr) 

        # Save nifti
        basename = os.path.split(fmr_file)[1]
        outname = run + "\\topup\\" + "{}.nii.gz".format(basename)

        # Export nifti (assign an identity matrix as affine with default header)
        img = nb.Nifti1Image(data, affine=np.eye(4))
        nb.save(img, outname)
        print('Current nifti file: ', outname)

    print("Finished.")
      