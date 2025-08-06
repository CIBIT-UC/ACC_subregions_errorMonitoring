#ACC subregions - fMRI preprocessing - Remove noise volumes (the last 5 volumes)

import os, glob
import numpy as np
import nibabel as nb
from bvbabel import fmr

prep_dir = glob.glob('F:\ACC_subregions\Data\P*')
prep_dir.sort()

for sub in prep_dir:
    sub_name = os.path.basename(sub)
    print(sub_name)

    run_dir = glob.glob(os.path.join(sub,'MRI', 'nifti', 'func', 'run*'))
    run_dir.sort()
    
    for run in run_dir:
        
        run_name = os.path.basename(run)
        print('current run: ', run_name) 

        nifti_file = glob.glob(run + '/raw/*.nii')[0]
        nii = nb.load(nifti_file)
                    
        nii_data = np.asarray(nii.dataobj, dtype=np.uint16)
        nii_data = nii_data[..., 0:-5]
        nii_data = np.flip(nii_data,axis=1) #flip y
            
        # Extract nifti header information
        dims = nii_data.shape
        voxdims = [nii.header["pixdim"][1],
                   nii.header["pixdim"][2],
                   nii.header["pixdim"][3]]
                   
        nifti_raw_files = glob.glob(run + '/raw/*.nii')
        nifti_raw_files.sort()
        bv.open_document(nifti_raw_files[0])
            
        fmr_file = glob.glob(run + '/raw/*.fmr')[0]
        print(fmr_file)
        print('Current fmr file: ', os.path.basename(fmr_file))
            
        fmr_header, data = fmr.read_fmr(fmr_file) 
            
        fmr_header["NrOfVolumes"] = dims[3]
        fmr_header["NrOfSlices"] = dims[2]
        fmr_header["ResolutionX"] = dims[0]
        fmr_header["ResolutionY"] = dims[1]
        fmr_header["LayoutNColumns"] = int(np.floor(np.sqrt(fmr_header["NrOfSlices"])))
        fmr_header["LayoutNRows"] = int(np.ceil(np.sqrt(fmr_header["NrOfSlices"])))
        fmr_header["InplaneResolutionX"] = voxdims[0]
        fmr_header["InplaneResolutionY"] = voxdims[1]
        fmr_header["SliceThickness"] = voxdims[2]
        fmr_header["TE"] = 22
                    
        path_fmr = os.path.join(run, 'stc_mc')
        
        if os.path.isdir(path_fmr) is False:
            os.mkdir(path_fmr) 
        
        fmr.write_fmr(os.path.join(path_fmr, "{}_{}_noNV.fmr".format(sub_name, run_name)), fmr_header, nii_data)
