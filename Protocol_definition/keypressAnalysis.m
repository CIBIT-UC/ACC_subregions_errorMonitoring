%% 
% ================= KEYPRESS ANALYSIS =================

%%
clear all; close all; clc;
dir_files = 'F:\ACC_subregions\Data\'; 

catchT_errorRate = [];

ct_obsCorr_errorRate = [];
ct_obsErr_errorRate = [];
ct_obsCorr_len = [];
ct_obsErr_len = [];
ct_obsCorr_corr = [];
ct_obsErr_corr = [];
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
    
    catch_trials = [];
    ct_obsCorr = [];
    ct_obsErr = [];

    for r =runs
        
        response = {};
        no_resp=0;
        
        nrun = strcat('R',num2str(r));
        triggers = load(strcat(dir_files, sub, '\Mat\', sub, '_', nrun, '.mat'));
        triggers = triggers.Output;
        rect_diam = triggers.rect_losang;
        
        if triggers.runType ~= 3
            
            click = triggers.clicks;
            preClick = triggers.preClicks;
            postClick = triggers.postClicks;
            
            start_time = triggers.run_initTime;
            
            tPreClicks = triggers.tPreClicks;
            tClicks = triggers.tClicks;
            tPostClicks = triggers.tPostClicks;
            
            tPreClicks(tPreClicks~=0) = tPreClicks(tPreClicks~=0) - start_time;
            tClicks(tClicks~=0) = tClicks(tClicks~=0) - start_time;
            tPostClicks(tPostClicks~=0) = tPostClicks(tPostClicks~=0) - start_time;
            
            for t=1:length(triggers.dataMat)
                
                preClick_trial = preClick(:,t);
                preClick_trial = preClick_trial(preClick_trial~=0);
                preClick_trial = unique(preClick_trial);
                
                click_trial = click(:,t);
                click_trial = click_trial(click_trial~=0);
                click_trial = unique(click_trial);
                
                postClick_trial = postClick(:,t);
                postClick_trial = postClick_trial(postClick_trial~=0);
                postClick_trial = unique(postClick_trial);
                
                allClicks_trial = unique([preClick_trial; click_trial; postClick_trial]);
                
                if triggers.runType == 1
                
                    picNr = triggers.dataMat(1,t);
                    
                    if (picNr >= 1 && picNr <= 4) || (picNr >= 13 && picNr <= 16)
                        if (rect_diam == 1 && t<25) || (rect_diam == 2 && t>24)
                            targetShown= 1; % Right hand
                        else
                            targetShown= 2; % Left hand
                        end
                    else
                        if (rect_diam == 1 && t<25) || (rect_diam == 2 && t>24)
                            targetShown= 2; % Left hand
                        else
                            targetShown= 1; % Right hand
                        end
                    end

                    if picNr== 1 || picNr== 4 || picNr== 5 || picNr== 8 || picNr== 10 || ...
                            picNr== 11 || picNr== 14 || picNr== 15
                        if targetShown== 1
                            keyToPress= 3;
                        else
                            keyToPress= 1;
                        end
                    elseif targetShown== 1
                        keyToPress= 4;
                    else
                        keyToPress= 2;
                    end
                    
                else
                    keyToPress = triggers.dataMat(12,t);
                end
                    
                % Anticipated
                if length(preClick_trial) > 0 
                    
                    if length(preClick_trial) > 1 || length(allClicks_trial) > 1
                        response{t,1} = {'Anticipated indecision'};
                    elseif preClick_trial == keyToPress
                        response{t,1} = {'Anticipated correct'};
                    else
                        response{t,1} = {'Anticipated error'};
                    end
                    response{t,2} = tPreClicks(find(tPreClicks(:,t)~=0,1),t);
                    
                elseif length(click_trial) > 0
                    
                    if length(click_trial) > 1 || length(allClicks_trial) > 1
                        response{t,1} = {'Indecision'};
                    elseif click_trial == keyToPress
                        response{t,1} = {'Correct'};
                    else
                        response{t,1} = {'Error'};
                    end
                    response{t,2} = tClicks(find(tClicks(:,t)~=0,1),t);
                    
                elseif length(postClick_trial) > 0 
                    
                    if length(postClick_trial) > 1
                        response{t,1} = {'Late indecision'};
                    elseif postClick_trial == keyToPress
                        response{t,1} = {'Late correct'};
                    else
                        response{t,1} = {'Late error'};
                    end
                    response{t,2} = tPostClicks(find(tPostClicks(:,t)~=0,1),t);
                    
                else
                    
                    response{t,1} = {'No response'};
                    no_resp = 1;
                    
                end
                
                if triggers.runType == 2
                    
                    if triggers.dataMat(13,t) == 22
                        response{t,3} = "Correct";
                    else
                        response{t,3} = "Error";
                    end
                    
                    if (response{t,1} == "Correct" && response{t,1} ~= response{t,3}) || ...
                            (response{t,1} ~= "Correct" && response{t,3} == "Correct")
                        
                        fprintf("ERROR!!!!!!!!!!!!!!!!!!!!!!!!")
                    end
                    
                end
                    
            end
            
            if no_resp == 1
                rt = [];

                for t=1:length(response)
                    if ~isempty(response{t,2}) 
                        rt = [rt, response{t,2} - triggers.dataMat(4,t)];
                    end
                end

                for t=1:length(response)
                    if isempty(response{t,2}) 
                        response{t,2} = triggers.dataMat(4,t) + mean(rt);
                    end
                end
            end
            
            if triggers.runType == 1
                response_table = cell2table(response, "VariableNames", ["Result", "Reaction_time"]);
                if r<4
                    Nerr_noFdbck{s,1} = sub;
                    Nerr_noFdbck{s,2} = sum(response_table.Result~="Correct");
                else
                    Nerr_noFdbck{s,3} = sum(response_table.Result~="Correct");
                end
            elseif triggers.runType == 2
                response_table = cell2table(response, "VariableNames", ["Result", "Reaction_time", "Feedback"]);
                if r<4
                    Nerr_fdbck{s,1} = sub;
                    Nerr_fdbck{s,2} = sum(response_table.Result~="Correct");
                else
                    Nerr_fdbck{s,3} = sum(response_table.Result~="Correct");
                end
            end
            
            % Save file

            if ~exist(strcat(dir_files, sub, '\protocol\'))
               mkdir(strcat(dir_files, sub, '\protocol\'))
            end
    
            save(strcat(dir_files, sub, '\protocol\Responses_', nrun, '.mat'), 'response_table');
        
        else % OBSERVATION RUNS - Catch trials

            for t=1:length(triggers.dataMat)
                
                if (rect_diam == 1 && t<25) || (rect_diam == 2 && t>24)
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
                
                if triggers.dataMat(11,t) ~= 0
                    
                    click = triggers.clicks;
                    click_trial = click(:,t);
                    click_trial = click_trial(click_trial~=0);
                    click_trial = unique(click_trial);
                    
                    if length(click_trial) == 1
                                        
                        if (((ismember(triggers.dataMat(1,t), resp_18) && triggers.dataMat(2,t) == 18) || ...
                            (ismember(triggers.dataMat(1,t), resp_19) && triggers.dataMat(2,t) == 19) || ...
                            (ismember(triggers.dataMat(1,t), resp_20) && triggers.dataMat(2,t) == 20) || ...
                            (ismember(triggers.dataMat(1,t), resp_21) && triggers.dataMat(2,t) == 21)) && ...
                            click_trial == 1) || ...
                            (((ismember(triggers.dataMat(1,t), resp_18) && triggers.dataMat(2,t) ~= 18) || ...
                            (ismember(triggers.dataMat(1,t), resp_19) && triggers.dataMat(2,t) ~= 19) || ...
                            (ismember(triggers.dataMat(1,t), resp_20) && triggers.dataMat(2,t) ~= 20) || ...
                            (ismember(triggers.dataMat(1,t), resp_21) && triggers.dataMat(2,t) ~= 21)) && ...
                            click_trial == 2)

                            catch_trials = [catch_trials, "Correct"];

                            if ((ismember(triggers.dataMat(1,t), resp_18) && triggers.dataMat(2,t) == 18) || ...
                            (ismember(triggers.dataMat(1,t), resp_19) && triggers.dataMat(2,t) == 19) || ...
                            (ismember(triggers.dataMat(1,t), resp_20) && triggers.dataMat(2,t) == 20) || ...
                            (ismember(triggers.dataMat(1,t), resp_21) && triggers.dataMat(2,t) == 21)) && ...
                            click_trial == 1
                                ct_obsCorr = [ct_obsCorr, "Correct"];
                            else
                                ct_obsErr = [ct_obsErr, "Correct"];
                            end
                            
                        else
                            catch_trials = [catch_trials, "Error"];

                        end   
                    else
                        catch_trials = [catch_trials, "Error"];

                        if ((ismember(triggers.dataMat(1,t), resp_18) && triggers.dataMat(2,t) == 18) || ...
                        (ismember(triggers.dataMat(1,t), resp_19) && triggers.dataMat(2,t) == 19) || ...
                        (ismember(triggers.dataMat(1,t), resp_20) && triggers.dataMat(2,t) == 20) || ...
                        (ismember(triggers.dataMat(1,t), resp_21) && triggers.dataMat(2,t) == 21)) && ...
                        click_trial == 2
                            ct_obsCorr = [ct_obsCorr, "Error"];
                        else
                            ct_obsErr = [ct_obsErr, "Error"];                      
                        end
                    end

                else
                    catch_trials = [catch_trials, "Error"];
                    
                    if (ismember(triggers.dataMat(1,t), resp_18) && triggers.dataMat(2,t) == 18) || ...
                        (ismember(triggers.dataMat(1,t), resp_19) && triggers.dataMat(2,t) == 19) || ...
                        (ismember(triggers.dataMat(1,t), resp_20) && triggers.dataMat(2,t) == 20) || ...
                        (ismember(triggers.dataMat(1,t), resp_21) && triggers.dataMat(2,t) == 21)
                    
                        ct_obsCorr = [ct_obsCorr, "Error"];
                    else
                        ct_obsErr = [ct_obsErr, "Error"];  
                    end
                end
            end
        end
    end
    catchT_errorRate = [catchT_errorRate sum(catch_trials == "Error")/length(catch_trials)];
    
    ct_obsCorr_errorRate = [ct_obsCorr_errorRate sum(ct_obsCorr == "Error")/length(ct_obsCorr)];
    ct_obsErr_errorRate = [ct_obsErr_errorRate sum(ct_obsErr == "Error")/length(ct_obsErr)];
    
    ct_obsCorr_len = [ct_obsCorr_len length(ct_obsCorr)];
    ct_obsErr_len = [ct_obsErr_len length(ct_obsErr)];
    
    ct_obsCorr_corr = [ct_obsCorr_corr sum(ct_obsCorr == "Correct")];
    ct_obsErr_corr = [ct_obsErr_corr sum(ct_obsErr == "Correct")];
end


