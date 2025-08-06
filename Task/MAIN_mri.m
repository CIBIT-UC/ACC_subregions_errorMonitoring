%% MAIN
    clear all; clc; Screen('CloseAll'); 
%%
    S= struct();
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    subject = 10;
    if subject < 10
        S.SUBJECT = strcat('P0',mat2str(subject));
    else
        S.SUBJECT = strcat('P',mat2str(subject));
    end
    run = 6;
    S.RUN_ID = strcat('_R',mat2str(run));
    dir_path = 'C:\toolbox\paradigm_fMRI\SocialErrorMonitoring\Paradigm - ACC subregions\data';
    filename = [S.SUBJECT S.RUN_ID];
    
    % --- Trigger and Response box
    S.TRIGGER = 0; % MR trigger
    S.RSPBOX = 1; 

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Runs order
    
    runs_order = load("runsOrder.mat");
    runs_order = runs_order.runs_order(subject,:);
    rect_diam_order = load("rect_diam_order.mat");
    rect_diam_order = rect_diam_order.rect_diam_order_all(subject,:);
    
%% Initialize
    [S] = initSettings(S);
   
    Output = struct();
    Output.S = S;
    S.output_path = dir_path;  
    
    HideCursor();
    
%% RUN
    if runs_order(run) == 1
        Output = Paradigm_MRI_errorCommission(S, rect_diam_order(run));  
        Output.runType = 1;
    elseif runs_order(run) == 2
        Output= Paradigm_MRI_errorFeedback(S, rect_diam_order(run));
        Output.runType = 2;
    else
        Output= Paradigm_MRI_errorObservation(S, rect_diam_order(run));
        Output.runType = 3;
    end
    Output.rect_diam = rect_diam_order(run);

%% Save Data
    cd(dir_path);
    save(filename);
    