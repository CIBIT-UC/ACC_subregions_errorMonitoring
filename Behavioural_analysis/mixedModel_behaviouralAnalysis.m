%% 
% =================== BEHAVIORAL ANALYSIS: MIXED MODEL ====================

% Mixed model to study the impact of the run, instruction and condition on the
% error rate (for the response and feedback conditions)

%% 
clc; clear all; close all
%% 
data_dir = "F:\ACCsubregions_data\";
%% 
happy_green = [1,2,5,6];
happy_red = [9,10,13,14];
sad_green = [3,4,7,8];
sad_red = [11,12,15,16];

inst_name = ["happy_green" "happy_red" "sad_green" "sad_red"];
inst = [happy_green; happy_red; sad_green; sad_red];

age = [0 33 29 29 26 26 27 21 18 21 27];
gender = ["none" "m" "f" "f" "m" "m" "f" "f" "m" "m" "f"];

idx = 1;

nerr=[];
ncorr=[];
%% 
for s = 2:11
    
    if s < 10
        sub = strcat('sub-0',num2str(s));
    else
        sub = strcat('sub-',num2str(s));
    end
    
    if s~=10
        runs = [1:6];
    else
        runs = [1:5];
    end
    
    for r=runs
        
        protocol_dir = strcat(data_dir,sub,"\beh\");
        protocol_file = dir(fullfile(protocol_dir, strcat("*run-0",num2str(r),"_events.tsv")));
        protocol_filename = strcat(protocol_file.folder,"\",protocol_file.name);
        protocol = readtable(protocol_filename, 'FileType', 'text', 'Delimiter', '\t');
        
        if sum(protocol.trial_type=="Obs_corr" | protocol.trial_type=="Obs_err")==0
            
            for i=1:4  
            
                mixed_model{idx,1} = sub;  % Participant
                mixed_model{idx,2} = r;                         % Run

                if sum(protocol.trial_type=="Fdbck_corr" | protocol.trial_type=="Fdbck_err") == 0
                    mixed_model{idx,3} = "Response";            % Condition
                    N_corr = sum(ismember(protocol.stimulus_type,inst(i,:)) & protocol.trial_type == "Correct");
                    N_err = sum(ismember(protocol.stimulus_type,inst(i,:)) & protocol.trial_type == "Error");
                else
                    mixed_model{idx,3} = "Feedback";            % Condition
                    N_corr = sum(ismember(protocol.stimulus_type,inst(i,:)) & protocol.trial_type == "Fdbck_corr");
                    N_err = sum(ismember(protocol.stimulus_type,inst(i,:)) & protocol.trial_type == "Fdbck_err");
                end

                mixed_model{idx,4} = inst_name(i);            % Instruction
                mixed_model{idx,5} = N_err/(N_err+N_corr);            % Error rate
                
                nerr = [nerr N_err];
                ncorr = [ncorr N_corr];
                
                mixed_model{idx,6} = age(s); 
                mixed_model{idx,7} = gender(s); 
                
                idx = idx+1;

            end
        end
    end
end
%% Save file
mixed_model_table = array2table(mixed_model, 'VariableNames', ...
    {'Participant', 'Run', 'Condition', 'Instruction', 'Error_rate', 'Age', 'Gender'});

writetable(mixed_model_table, ...
    strcat(data_dir,'mixedModel_behaviouralData.xls'));
    
