
ind = 1;
data = dir('/DATAPOOL/ERRORMONITORING/ACC_subregions/P*'); 
%% 
for i = 1:size(data,1)
        
    fprintf(data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/nifti/func/run*']);
    
    if data_func(end).name == "run_PA"
        runs = [1:size(data_func,1)-1];
    else
        runs = [1:size(data_func,1)];
    end
    
    for j = runs
        
        spm_folder = [data_func(j).folder, '/', data_func(j).name, '/GLM_trial_errF/'];

        if exist([spm_folder, '/SPM.mat'])
            
            file = [spm_folder, '/SPM.mat'];

            matlabbatch{ind}.spm.stats.fmri_est.spmmat = {file};
            matlabbatch{ind}.spm.stats.fmri_est.write_residuals = 0; 
            matlabbatch{ind}.spm.stats.fmri_est.method.Classical = 1;
            ind = ind + 1;

        end
    end

end
