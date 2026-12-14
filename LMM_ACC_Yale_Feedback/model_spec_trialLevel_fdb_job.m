ind = 1;
data = dir('F:/ACCsubregions_data/sub-*'); 
%% 
for i = 1:size(data,1)
    
    fprintf(data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/func/run*']);
    
    for j = runs
        
        protocol_dir = strcat(data(i).folder, '/', data(i).name,"/beh/");
        protocol_file = dir(fullfile(protocol_dir, strcat("*run-0",num2str(r),"_events.tsv")));
        protocol_filename = strcat(protocol_file.folder,"\",protocol_file.name);
        protocol_table = readtable(protocol_filename, 'FileType', 'text', 'Delimiter', '\t');
        
        if sum(strcmp(unique(string(protocol_table.trial_type)), 'Fdbck_corr')) ~= 0 || ...
                sum(strcmp(unique(string(protocol_table.trial_type)), 'Fdbck_err')) ~= 0
    
            dir_folder = [data_func(j).folder, '/', data_func(j).name, '/GLM_trial_errF_mask05'];  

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
                data(i).name, '_', data_func(j).name, '_noNV_SCCTBL_3DMCTS_topup_THP0_bvbabel.nii']); % Without smoothing
            multi_reg = [data_func(j).folder, '/', data_func(j).name, '/noise_preds_filt.txt'];

            scans = [];
            for k = 1:size(images,1)

                images_n = images(k).n;
                index = num2str(images_n(1));
                scan{1,1} = [images(k).fname, ',', index];
                scans = [scans; scan];

            end

            matlabbatch{ind}.spm.stats.fmri_spec.sess.scans = scans;

            other_cond = ["Instruction", "Fdbck_corr", "Fdbck_err", "Wrong_fdbck", "Change_rule"];

            % Conditions of interest: one regressor per trial
            c = 0;

            for t = 1:height(protocol_table)

                if ismember(string(protocol_table.Condition(t)), ["Correct_f", "Error_f"])

                    c = c + 1;

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).name = ...
                        strcat('resp_idx_', num2str(t));

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).onset = ...
                        protocol_table.Onset_time(t);

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).duration = ...
                        protocol_table.Duration(t);

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).tmod = 0;
                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).pmod = struct('name', {}, 'param', {}, 'poly', {});
                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).orth = 1;

                end
            end

            % Other conditions: one regressor per condition
            for k = 1:length(other_cond)

                idx = find(string(protocol_table.Condition) == other_cond(k));

                if ~isempty(idx)

                    c = c + 1;

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).name = char(other_cond(k));

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).onset = ...
                        protocol_table.Onset_time(idx).';

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).duration = ...
                        protocol_table.Duration(idx).';

                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).tmod = 0;
                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).pmod = struct('name', {}, 'param', {}, 'poly', {});
                    matlabbatch{ind}.spm.stats.fmri_spec.sess.cond(c).orth = 1;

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
end
