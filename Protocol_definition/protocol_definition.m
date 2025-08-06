%% 
% ================= PROTOCOL DEFINITION =================

%%
clear all; close all; clc;
%% 
dir_files = 'F:\ACC_subregions\Data'; % Directoria

%% 
for s = 2:11
    
    if s < 10
        sub = strcat('P0',num2str(s));
    else
        sub = strcat('P',num2str(s));
    end
    
    if s ~= 1 && s ~= 10
        runs = [1:6];
    else
        runs = [1:5];
    end
    
    for r = runs
        
        nrun = strcat('R',num2str(r));
        triggers = load(strcat(dir_files, '\', sub, '\Mat\', sub, '_', nrun, '.mat'));
        triggers = triggers.Output;
        run_type = triggers.runType;
        rect_diam = triggers.rect_diam; %triggers.rect_losang;
        
        start_time = triggers.run_initTime;
        run_time = triggers.runFinalTime - start_time;
        baseline_times = triggers.NoiseTime - start_time;
        changeRule_time = triggers.changeRuleTime - start_time;
        triggers = triggers.dataMat;
        triggers(3:10,:) = triggers(3:10,:) - start_time;
        
        for t=1:length(triggers)
            if triggers(11,t)~=0
                triggers(11,t) = triggers(11,t) - start_time;
            end
        end
        
        ev=1;
        if run_type ~=3

            protocol = {};

            responses = load(strcat(dir_files, '\', sub, '\protocol\Responses_', nrun, '.mat'));  
            responses = responses.response_table;
            
            for i=1:height(responses)

                protocol{ev,1} = "Instruction";
                protocol{ev,2} = round(triggers(4,i),1);
                protocol{ev,3} = round(triggers(5,i) - triggers(4,i),1);
                protocol{ev,4} = triggers(1,i);
                ev = ev+1;

                if string(responses.Result(i)) == "Correct"
                    if run_type==1
                        protocol{ev,1} = "Correct";
                    else
                        protocol{ev,1} = "Correct_f";
                    end
                else
                    if run_type==1
                        protocol{ev,1} = "Error";
                    else
                        protocol{ev,1} = "Error_f";
                    end
                end 
                protocol{ev,2} = round(responses.Reaction_time(i),1);
                protocol{ev,3} = 0;
                protocol{ev,4} = triggers(1,i);
                ev = ev+1;
                
                if run_type==2
                    if string(responses.Feedback(i)) == "Correct"
                        protocol{ev,1} = "Fdbck_corr";
                    else
                        protocol{ev,1} = "Fdbck_err";
                    end
                    protocol{ev,2} = round(triggers(8,i),1);
                    protocol{ev,3} = round(triggers(9,i) - triggers(8,i),1);
                    protocol{ev,4} = triggers(1,i);
                    ev = ev+1;
                end
                
            end
            
        else
            
            protocol = {};
            
            for i=1:length(triggers)
                
                if (rect_diam == 1 && i<25) || (rect_diam == 2 && i>24)
                    resp_18 = [6,7,9,12];
                    resp_19 = [5,8,10,11];
                    resp_20 = [2,3,13,16];
                    resp_21 = [1,4,14,15];
                else
                    resp_18 = [2,3,13,16];
                    resp_19 = [1,4,14,15];
                    resp_20 = [6,7,9,12];
                    resp_21 = [5,8,10,11];
                end
                
                protocol{ev,1} = "Instruction";
                protocol{ev,2} = round(triggers(4,i),1);
                protocol{ev,3} = round(triggers(5,i) - triggers(4,i),1);
                protocol{ev,4} = triggers(1,i);
                ev = ev+1;

                if (ismember(triggers(1,i), resp_18) && triggers(2,i) == 18) || ...
                        (ismember(triggers(1,i), resp_19) && triggers(2,i) == 19) || ...
                        (ismember(triggers(1,i), resp_20) && triggers(2,i) == 20) || ...
                        (ismember(triggers(1,i), resp_21) && triggers(2,i) == 21)  
                    protocol{ev,1} = "Obs_corr";
                else
                    protocol{ev,1} = "Obs_err";
                end
                protocol{ev,2} = round(triggers(6,i),1);
                protocol{ev,3} = round(triggers(7,i) - triggers(6,i),1);
                protocol{ev,4} = triggers(1,i);
                ev = ev+1;
                
                % Catch trials
                if triggers(11,i) ~= 0
                    protocol{ev,1} = "Catch_trial";
                    protocol{ev,2} = round(triggers(11,i),1);
                    protocol{ev,3} = 3;
                    protocol{ev,4} = triggers(1,i);
                    ev = ev+1;
                end
                
            end

        end
        
        protocol{ev,1} = "Change_rule"; 
        protocol{ev,2} = round(changeRule_time,1);
        protocol{ev,3} = 7;
        protocol{ev,4} = 0;
        ev = ev+1;
        
        for i=1:length(baseline_times)
            protocol{ev,1} = "Baseline"; 
            protocol{ev,2} = round(baseline_times(i),1);
            if i ~= length(baseline_times)
                protocol{ev,3} = ...
                    round(((triggers(3,find(triggers(3,:)>baseline_times(i),1))) ...
                    - (baseline_times(i))),1);
                protocol{ev,4} = 0;
            else
                protocol{ev,3} = round((run_time - baseline_times(i)),1);
                protocol{ev,4} = 0;
            end
            ev = ev+1;
        end
        
        protocol_table = cell2table(protocol, "VariableNames",["Condition" "Onset_time" "Duration" "Instruction"]);
        
        if run_type==1
            writetable(protocol_table,strcat(dir_files, '\', sub, '/protocol/protocol_', nrun, '.csv'));
        elseif run_type==2
            writetable(protocol_table,strcat(dir_files, '\', sub, '/protocol/protocol_', nrun, '.csv'));
        else
            writetable(protocol_table,strcat(dir_files, '\', sub, '/protocol/protocol_', nrun, '.csv'));
        end
        
    end
end
