
ind = 1;
data = dir('F:/ACCsubregions_data/sub-*'); 
%% 
for i = 1:size(data,1)
        
    fprintf(data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/func/run*']);
    
    for j = runs
        
        spm_folder = [data_func(j).folder, '/', data_func(j).name, '/GLM_trial_errF_mask05/'];

        if exist([spm_folder, '/SPM.mat'])
            
            file = [spm_folder, '/SPM.mat'];

            matlabbatch{ind}.spm.stats.fmri_est.spmmat = {file};
            matlabbatch{ind}.spm.stats.fmri_est.write_residuals = 0; 
            matlabbatch{ind}.spm.stats.fmri_est.method.Classical = 1;
            ind = ind + 1;

        end
    end

end
