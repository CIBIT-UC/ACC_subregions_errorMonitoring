clear all; clc
%% 

data = dir('F:/ACCsubregions_data/sub-*'); 
vois_dir = 'F:/ACCsubregions_data/ROIs/Atlas/';

% Yale Atlas
CG_A_voi = [vois_dir, 'Yale/ACC/CG_A.nii'];
CG_B_voi = [vois_dir, 'Yale/ACC/CG_B.nii'];
CG_C_voi = [vois_dir, 'Yale/ACC/CG_C.nii'];
CG_D_voi = [vois_dir, 'Yale/ACC/CG_D.nii'];
CG_E_voi = [vois_dir, 'Yale/ACC/CG_E.nii'];
CG_F_voi = [vois_dir, 'Yale/ACC/CG_F.nii'];
CG_G_voi = [vois_dir, 'Yale/ACC/CG_G.nii'];
CG_H_voi = [vois_dir, 'Yale/ACC/CG_H.nii'];
CG_I_voi = [vois_dir, 'Yale/ACC/CG_I.nii'];
CG_J_voi = [vois_dir, 'Yale/ACC/CG_J.nii'];

vois_names = ["CG_A" "CG_B" "CG_C" "CG_D" "CG_E" "CG_F" "CG_G" "CG_H" "CG_I" "CG_J"];
vois = [CG_A_voi; CG_B_voi; CG_C_voi; CG_D_voi; CG_E_voi; CG_F_voi; CG_G_voi; ...
    CG_H_voi; CG_I_voi; CG_J_voi];

happy_green = [1,2,5,6];
happy_red = [9,10,13,14];
sad_green = [3,4,7,8];
sad_red = [11,12,15,16];

age = [33 29 29 26 26 27 21 18 21 27];
gender = ["m" "f" "f" "m" "m" "f" "f" "m" "m" "f"];

mixed_model = {};
idx = 1;
%% 

for i = 1:size(data,1)
    
    fprintf(data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/func/run*']);
    
    for j = runs
        
        disp (data_func(j).name);
        
        spm_folder = [data_func(j).folder, '/', data_func(j).name, '/GLM_trial'];
        
        if exist(strcat(spm_folder, '/SPM.mat'))
            
            % Load SPM file
            SPM = load(strcat(spm_folder, '/SPM.mat'));
            SPM = SPM.SPM;
            
            % Load protocol
            protocol_dir = strcat(data(i).folder, '/', data(i).name,"/beh/");
            protocol_file = dir(fullfile(protocol_dir, strcat("*run-0",num2str(r),"_events.tsv")));
            protocol_filename = strcat(protocol_file.folder,"\",protocol_file.name);
            protocol = readtable(protocol_filename, 'FileType', 'text', 'Delimiter', '\t');
            
            trials = find(contains(SPM.xX.name, "resp_idx_"));
            
            if length(SPM.xX.name) < 100
                beta_file_base = [spm_folder, '/beta_00', ...
                    num2str(length(SPM.xX.name)), '.nii'];
            else
                beta_file_base = [spm_folder, '/beta_0', ...
                    num2str(length(SPM.xX.name)), '.nii'];
            end
                        
            % Yale Atlas
            CG_A_base = mean(spm_summarise(beta_file_base, CG_A_voi));
            CG_B_base = mean(spm_summarise(beta_file_base, CG_B_voi));
            CG_C_base = mean(spm_summarise(beta_file_base, CG_C_voi));
            CG_D_base = mean(spm_summarise(beta_file_base, CG_D_voi));
            CG_E_base = mean(spm_summarise(beta_file_base, CG_E_voi));
            CG_F_base = mean(spm_summarise(beta_file_base, CG_F_voi));
            CG_G_base = mean(spm_summarise(beta_file_base, CG_G_voi));
            CG_H_base = mean(spm_summarise(beta_file_base, CG_H_voi));
            CG_I_base = mean(spm_summarise(beta_file_base, CG_I_voi));
            CG_J_base = mean(spm_summarise(beta_file_base, CG_J_voi));
            
            vois_base = [CG_A_base CG_B_base CG_C_base CG_D_base CG_E_base ...
                CG_F_base CG_G_base CG_H_base CG_I_base CG_J_base];

            for t = trials
                
                cond_name = char(SPM.xX.name(t));
                if length(str2num(cond_name(16:18))) == 0
                    if length(str2num(cond_name(16:17))) == 0
                        ntrial = str2num(cond_name(16));
                    else
                        ntrial = str2num(cond_name(16:17));
                    end
                else
                    ntrial = str2num(cond_name(16:18));
                end
                
                if ((sum(strcmp(unique(string(protocol.trial_type)), 'Fdbck_corr')) == 0 ...
                        && sum(strcmp(unique(string(protocol.trial_type)), 'Fdbck_err')) == 0) && ...
                        (protocol{ntrial,3} == "Correct" || protocol{ntrial,3} == "Error" || ...
                            protocol{ntrial,3} == "Obs_corr" || protocol{ntrial,3} == "Obs_err")) || ...
                            protocol{ntrial,3} == "Fdbck_corr" || protocol{ntrial,3} == "Fdbck_err"

                    if sum(ismember(happy_green, protocol{ntrial,4})) == 1
                        inst = "Happy_green";        % Instruction
                    elseif sum(ismember(happy_red, protocol{ntrial,4})) == 1
                        inst = "Happy_red";        
                    elseif sum(ismember(sad_green, protocol{ntrial,4})) == 1
                        inst = "Sad_green";        
                    elseif sum(ismember(sad_red, protocol{ntrial,4})) == 1
                        inst = "Sad_red";        
                    end
                    
                    if protocol{ntrial,3} == "Correct" || protocol{ntrial,3} == "Obs_corr" || ...
                            protocol{ntrial,3} == "Fdbck_corr"
                        performance = "Correct";
                    else
                        performance = "Error";
                    end
                    
                    if protocol{ntrial,3} == "Obs_corr" || protocol{ntrial,3} == "Obs_err"
                        condition = "Observation";
                    elseif protocol{ntrial,3} == "Fdbck_corr" || protocol{ntrial,3} == "Fdbck_err"
                        condition = "Feedback";
                    else
                        condition = "Response";
                    end

                    if t<10
                        beta_file = [spm_folder, '/beta_000', num2str(t), '.nii'];
                    else
                        beta_file = [spm_folder, '/beta_00', num2str(t), '.nii'];
                    end
                end
                
                for v = 1:length(vois(:,1))

                    mixed_model{idx,1} = data(i).name;        % Participant
                    mixed_model{idx,2} = j;                   % Run
                    mixed_model{idx,3} = inst;                % Instruction (Happy green, happy red, sad green, sad red)
                    mixed_model{idx,4} = performance;         % Performance (correct or error)
                    mixed_model{idx,5} = condition;           % Condition (Observation, feedback, response)
                    mixed_model{idx,6} = vois_names(v);       % VOI

                    beta = mean(spm_summarise(beta_file, vois(v,:)));
                    mixed_model{idx,7} = beta/vois_base(v)*100; % Signal change
                    
                    mixed_model{idx,8} = age(i);
                    mixed_model{idx,9} = gender(i);

                    idx = idx+1;
                end
            end
        end
    end
end

%% Create and save table

mixed_model_table = cell2table(mixed_model, 'VariableNames', ...
    {'Participant'; 'Run'; 'Instruction'; 'Performance'; 'Condition'; 'VOI'; 'sc'; 'age'; 'gender'});

writetable(mixed_model_table, ...
    '/DATAPOOL/ERRORMONITORING/ACC_subregions_BV_noNordic/mixed_model_acc_subregions.xlsx');
