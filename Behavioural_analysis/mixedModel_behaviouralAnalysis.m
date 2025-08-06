%% 
% =================== BEHAVIORAL ANALYSIS: MIXED MODEL ====================

% Mixed model to study the impact of the run, instruction and condition on the
% error rate (for the response and feedback conditions)

%% 
clc; clear all; close all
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
        sub = strcat('P0',num2str(s));
    else
        sub = strcat('P',num2str(s));
    end
    
    if s~=10
        runs = [1:6];
    else
        runs = [1:5];
    end
    
    for r=runs
    
        protocol = load(strcat("F:\ACC_subregions\Data\", sub, ...
            "\protocol\protocol_R", mat2str(r), ".mat"));
        protocol = protocol.prt_table;
        
        if sum(protocol.Condition=="Obs_corr" | protocol.Condition=="Obs_err")==0
            
            for i=1:4  
            
                mixed_model{idx,1} = sub;  % Participant
                mixed_model{idx,2} = r;                         % Run

                if sum(protocol.Condition=="Fdbck_corr" | protocol.Condition=="Fdbck_err") == 0
                    mixed_model{idx,3} = "Response";            % Condition
                    N_corr = sum(ismember(protocol.Instruction,inst(i,:)) & protocol.Condition == "Correct");
                    N_err = sum(ismember(protocol.Instruction,inst(i,:)) & protocol.Condition == "Error");
                else
                    mixed_model{idx,3} = "Feedback";            % Condition
                    N_corr = sum(ismember(protocol.Instruction,inst(i,:)) & protocol.Condition == "Fdbck_corr");
                    N_err = sum(ismember(protocol.Instruction,inst(i,:)) & protocol.Condition == "Fdbck_err");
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
    strcat('F:\ACC_subregions\Data\mixedModel_behaviouralData.xls'));
