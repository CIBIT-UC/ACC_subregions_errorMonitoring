
ind = 1;
data = dir('F:/ACCsubregions_data/sub-*'); 
%% 
for i = 1:size(data,1)
    
    fprintf(data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/func/run*']);

    if data_func(end).name == "run_PA"
        runs = [1:size(data_func,1)-1];
    else
        runs = [1:size(data_func,1)];
    end
    
    for j = runs
    
        dir_folder = [data_func(j).folder, '/', data_func(j).name, '/GLM_trial_mask05'];  

        if ~exist(dir_folder)
            mkdir(dir_folder)
        end

        TR=1;
        hpf= 10000; % We already performed high-pass filtering in BV

        matlabbatch{ind}.spm.stats.fmri_spec.dir = {dir_folder};
        matlabbatch{ind}.spm.stats.fmri_spec.timing.units = 'secs'; 
        matlabbatch{ind}.spm.stats.fmri_spec.timing.RT = 1;
        matlabbatch{ind}.spm.stats.fmri_spec.timing.fmri_t = 16; 
        matlabbatch{ind}.spm.stats.fmri_spec.timing.fmri_t0 = 1; 

        images = spm_vol([data_func(j).folder, '/', data_func(j).name, '/', ...
            data(i).name, '_', data_func(j).name, '_SCCTBL_3DMCTS_topup_THP0_bvbabel.nii']); % Without smoothing
        multi_reg = [data_func(j).folder, '/', data_func(j).name, '/noise_preds_filt.txt'];
                
        scans = [];
        for k = 1:size(images,1)

            images_n = images(k).n;
            index = num2str(images_n(1));
            scan{1,1} = [images(k).fname, ',', index];
            scans = [scans; scan];

        end

        protocol_dir = strcat(data(i).folder, '/', data(i).name,"/beh/");
        protocol_file = dir(fullfile(protocol_dir, strcat("*run-0",num2str(j),"_events.tsv")));
        protocol_filename = strcat(protocol_file.folder,"\",protocol_file.name);
        protocol_table = readtable(protocol_filename, 'FileType', 'text', 'Delimiter', '\t');
        
        matlabbatch{ind}.spm.stats.fmri_spec.sess.scans = scans;

        types    = string(protocol_table.Condition);   
        is_fdbck = any(types == "Fdbck_corr") || any(types == "Fdbck_err");
        is_obs = any(types == "Obs_corr") || any(types == "Obs_err");
        if is_fdbck
            trial_types = ["Fdbck_corr" "Fdbck_err"];
            other_cond  = ["Instruction" "Change_rule" "Correct_f" "Error_f" "Wrong_fdbck"];
        elseif is_obs
            trial_types = ["Obs_corr" "Obs_err"];
            other_cond  = ["Instruction" "Change_rule" "Catch_trial"];
        else
           trial_types = ["Correct" "Error"];
            other_cond  = ["Instruction" "Change_rule"];
        end

        c = 0;
        for t = 1:height(protocol_table)
            if any(types(t) == trial_types)
                c = c + 1;
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).name     = strcat('resp_idx_', num2str(t));
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).onset    = protocol_table.Onset_time(t);
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).duration = protocol_table.Duration(t);
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).tmod     = 0;
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).pmod     = struct('name', {}, 'param', {}, 'poly', {});
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).orth     = 1;
            end
        end
        for k = 1:numel(other_cond)
            idx = types == other_cond(k);
            if any(idx)
                c = c + 1;
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).name     = char(other_cond(k));
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).onset    = protocol_table.Onset_time(idx).';
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).duration = protocol_table.Duration(idx).';
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).tmod     = 0;
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).pmod     = struct('name', {}, 'param', {}, 'poly', {});
                matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).orth     = 1;
            end
        end

        matlabbatch{ind}.spm.stats.fmri_spec.sess.multi = {''};
        matlabbatch{ind}.spm.stats.fmri_spec.sess.regress = struct('name', {}, 'val', {});
        matlabbatch{ind}.spm.stats.fmri_spec.sess.multi_reg = {multi_reg};
        matlabbatch{ind}.spm.stats.fmri_spec.sess.hpf = hpf;
        matlabbatch{ind}.spm.stats.fmri_spec.fact = struct('name', {}, 'levels', {});
        matlabbatch{ind}.spm.stats.fmri_spec.bases.hrf.derivs = [0 0];
        matlabbatch{ind}.spm.stats.fmri_spec.volt = 1;
        matlabbatch{ind}.spm.stats.fmri_spec.global = 'None'; 
        matlabbatch{ind}.spm.stats.fmri_spec.mthresh = 0.5; 
        matlabbatch{ind}.spm.stats.fmri_spec.mask = {''};
        matlabbatch{ind}.spm.stats.fmri_spec.cvi = 'AR(1)';
        ind = ind + 1; 

    end
end
