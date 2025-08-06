function [S] = Paradigm_MRI_errorFeedback(S,rect_diam)

% Usage: [S] = Paradigm_MRI(S)
%
% Inputs:
%   : S - struct containing very important info (screen, subject, colors,
%   textures, trigger, response box, etc)
%
% Outputs:
%   : S - struct containing time of start, end and trigger of the
%   stimulation, key presses and codes, user responses.
%
    %% 
    HideCursor();
    %% 
    % ============== Initialize Variables and clock ==============
    trial=1;
    block=1;
    S.NoiseTime = [];    
    tic
    % ============== Identify Key Codes ==============
    DrawFormattedText(S.window, 'Feedback', 'center', 'center', S.white);
    Screen('Flip',S.window);
    while toc < 3
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if keyCode(S.escKey) %If you click escape, the run finishes
            S.runTime=toc;
            sca;
            return;
        end
    end
    
    % LEFT HAND
    
    % Left Button of the Left Hand
    DrawFormattedText(S.window, 'Press the LEFT Button of the LEFT hand', 'center', 'center', S.white);
    Screen('Flip',S.window);
    pr = 1;
    while pr
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if length(find(keyCode==1)) > 0
            S.LBLHkeyCode = find(keyCode==1);
            pr = 0;
        end
    end
    KbEventFlush(); 

    % Right Button of the Left Hand
    DrawFormattedText(S.window, 'Press the RIGHT Button of the LEFT hand', 'center', 'center', S.white);
    Screen('Flip',S.window);
    pr = 1;
    while pr
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if length(find(keyCode==1)) > 0 && find(keyCode==1) ~= S.LBLHkeyCode
            S.RBLHkeyCode = find(keyCode==1);
            pr = 0;
        end
    end 
    KbEventFlush(); 
    
    % RIGHT HAND
    
    % Left Button of the Right Hand
    DrawFormattedText(S.window, 'Press the LEFT Button of the RIGHT hand', 'center', 'center', S.white);
    Screen('Flip',S.window);
    pr = 1;
    while pr
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if length(find(keyCode==1)) > 0 && find(keyCode==1) ~= S.LBLHkeyCode && find(keyCode==1) ~= S.RBLHkeyCode
            S.LBRHkeyCode = find(keyCode==1);
            pr = 0;
        end
    end 
    KbEventFlush();     
    
    % Right Button of the Right Hand
    DrawFormattedText(S.window, 'Press the RIGHT Button of the RIGHT hand', 'center', 'center', S.white);
    Screen('Flip',S.window);
    pr = 1;
    while pr
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if length(find(keyCode==1)) > 0 && find(keyCode==1) ~= S.LBLHkeyCode && ...
                find(keyCode==1) ~= S.RBLHkeyCode && find(keyCode==1) ~= S.LBRHkeyCode
            S.RBRHkeyCode = find(keyCode==1);
            pr = 0;
        end
    end 
    KbEventFlush();     
    
    clear pr

    %% 
    % ============== Get Ready Presentation ==============
    % -- Wait for Trigger
    if S.TRIGGER   
        HideCursor();
        DrawFormattedText(S.window, 'Get ready...', 'center', 'center', S.white);
        Screen('Flip',S.window);
        disp('[runT] Waiting for trigger...')
        trigger = 0;
        while trigger==0
            [keyIsDown,clickTime,keyCode]= KbCheck;
            if keyCode(S.triggerKey(1)) || keyCode(S.triggerKey(2))
                S.run_initTime = toc;
                disp('[runT] Trigger Received.')
                KbEventFlush();
                trigger = 1;
            end
        end
    else
        S.run_initTime = toc;
        DrawFormattedText(S.window, 'Get ready...', 'center', 'center', S.white);
        Screen('Flip',S.window);
    end 
    while toc-S.run_initTime < S.readyTime/4
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if keyCode(S.escKey) %If you click escape, the run finishes
            S.runTime=toc;
            sca;
            return;
        end
    end
    while toc-S.run_initTime < S.readyTime % Rectangle/Diamond schematic
        if rect_diam == 1
            Screen('DrawTexture',S.window,S.Textures(24,1),[],S.textureRect,0);
        else
            Screen('DrawTexture',S.window,S.Textures(25,1),[],S.textureRect,0);
        end
        Screen('Flip',S.window);
        
    end
    %% 
    % ============== Initiate Paradigm Cicle ==============
    while trial < S.NrTrials
    HideCursor();
        for rep = 1:S.NrReps(block)
            HideCursor();
            picNr= S.instMatRand(trial+rep-1);
            faceNr = S.face(trial+rep-1);
            click = 0;
            tClick = 0;
            preClick = 0;
            tPreClick = 0;
            postClick = 0;
            tPostClick = 0;
            fdbck = 22;
            % ============ Gap Presentation ============
            gapShownTime= toc;
            if rep == 1 || trial+rep-1 == 25 % if rep ~= 1, the stimulus maintains from the last phase (inter-condition gap 2)
                Screen('FillRect',S.window,S.black);
                Screen('DrawLines',S.window,S.allCoords,S.crossWidthPix,S.crossColor);
                Screen('Flip',S.window,0,1);
            end
            while toc-gapShownTime < S.gapTime
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
            % ============ Instruction Presentation ============
            instShownTime= toc;
            Screen('DrawTexture',S.window,S.Textures(picNr,faceNr),[],S.textureRect,0);
            Screen('Flip',S.window);
            if (picNr >= 1 && picNr <= 4) || (picNr >= 13 && picNr <= 16)
                if rect_diam == 1
                    targetShown= 1; % Right hand
                else
                    targetShown= 2; % Left hand
                end
            else
                if rect_diam == 1
                    targetShown= 2; % Left hand
                else
                    targetShown= 1; % Right hand
                end
            end
    %         ============ Click detection (INSTRUCTION) ============
            while toc-instShownTime < S.instructionTime
                %Detection of clicks
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.LBLHkeyCode) 
                    preClick = [preClick 1];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.RBLHkeyCode)
                    preClick = [preClick 2];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.LBRHkeyCode)
                    preClick = [preClick 3];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.RBRHkeyCode)
                    preClick = [preClick 4];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
             % ============ Inter Condition Gap Presentation ============
            interCondShownTime= toc;
            Screen('DrawLines',S.window,S.allCoords,S.crossWidthPix,S.crossColor);
            Screen('Flip',S.window);
            while toc-interCondShownTime < S.interCondTime1(trial+rep-1)
                %Detection of clicks
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.LBLHkeyCode) 
                    preClick = [preClick 1];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.RBLHkeyCode)
                    preClick = [preClick 2];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.LBRHkeyCode)
                    preClick = [preClick 3];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.RBRHkeyCode)
                    preClick = [preClick 4];
                    tPreClick = [tPreClick toc];
                elseif keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
            % ============== Action Cycle ==============
            tAction= toc;
            Screen('Flip',S.window,0,1);
            while toc-tAction < S.actionTime
                %Detection of clicks
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.LBLHkeyCode) 
                    click = [click 1];
                    tClick = [tClick toc];
                elseif keyCode(S.RBLHkeyCode)
                    click = [click 2];
                    tClick = [tClick toc];
                elseif keyCode(S.LBRHkeyCode)
                    click = [click 3];
                    tClick = [tClick toc];
                elseif keyCode(S.RBRHkeyCode)
                    click = [click 4];
                    tClick = [tClick toc];
                elseif keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
             % ============ Inter Condition Gap 2 Presentation ============
            interCond2ShownTime= toc;
            Screen('DrawLines',S.window,S.allCoords,S.crossWidthPix,S.crossColor);
            Screen('Flip',S.window,0,1);
            while toc-interCond2ShownTime < S.interCondTime2_fdbck(trial+rep-1)
                %Detection of clicks
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.LBLHkeyCode) 
                    postClick = [postClick 1];
                    tPostClick = [tPostClick toc];
                elseif keyCode(S.RBLHkeyCode)
                    postClick = [postClick 2];
                    tPostClick = [tPostClick toc];
                elseif keyCode(S.LBRHkeyCode)
                    postClick = [postClick 3];
                    tPostClick = [tPostClick toc];
                elseif keyCode(S.RBRHkeyCode)
                    postClick = [postClick 4];
                    tPostClick = [tPostClick toc];
                elseif keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
            % ============ Actions to Perform ============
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
            %============ Evaluate Correct KeyPress ============
            if length(preClick) > 1 || (length(click)>1 && click(2) ~= keyToPress) || ...
                    (length(postClick)>1 && postClick(2) ~= keyToPress) ||...
                    (keyToPress~=0 && length(click)==1) || (length(postClick)>1 && length(click)==1)
                fdbck = 23; % Error
            elseif length(click)>2
                if abs(sum(diff(click(2:end))))>0
                    fdbck = 23; % Error
                elseif length(postClick)>2
                    if abs(sum(diff(postClick(2:end))))>0
                        fdbck = 23; % Error
                    end   
                end
            else
                fdbck = 22; % Correct
            end
            % ============ Feedback ============
            feedbackTime = toc;
            Screen('DrawTexture',S.window,S.Textures(fdbck,1),[],S.textureRect,0);
            Screen('Flip',S.window);
            while toc-feedbackTime < S.feedbackTime
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
             % ============ Final gap ============
            finalGapTime= toc;
            Screen('DrawLines',S.window,S.allCoords,S.crossWidthPix,S.crossColor);
            if trial+rep-1 ~= 16 && trial+rep-1 ~= 32
                Screen('Flip',S.window,0,1);
            else
                Screen('Flip',S.window);
            end
            while toc-finalGapTime < S.finalGapTime(trial+rep-1)
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
            trial_endTime = toc;
            % ============ CHANGE OF RULE: RECTANGLE/DIAMOND ============
            if trial+rep-1 == 24
                if rect_diam == 1
                    S.changeRuleTime = toc;
                    Screen('DrawTexture',S.window,S.Textures(25,1),[],S.textureRect,0);
                    Screen('Flip',S.window);
                    while toc-S.changeRuleTime < 7
                        [keyIsDown,clickTime,keyCode]= KbCheck;
                        if keyCode(S.escKey) %If you click escape, the run finishes
                            S.runTime=toc;
                            sca;
                            return;
                        end
                    end
                    rect_diam = 2;
                else
                    S.changeRuleTime = toc;
                    Screen('DrawTexture',S.window,S.Textures(24,1),[],S.textureRect,0);
                    Screen('Flip',S.window);
                    while toc-S.changeRuleTime < 7
                        [keyIsDown,clickTime,keyCode]= KbCheck;
                        if keyCode(S.escKey) %If you click escape, the run finishes
                            S.runTime=toc;
                            sca;
                            return;
                        end
                    end
                    rect_diam = 1;
                end
            end
            % ============ SAVE Trial Data ============
            S.dataMat(1,trial+rep-1)= picNr;
            S.dataMat(2,trial+rep-1)= 0; %respNr;
            S.dataMat(3,trial+rep-1)= gapShownTime;
            S.dataMat(4,trial+rep-1)= instShownTime;
            S.dataMat(5,trial+rep-1)= interCondShownTime;
            S.dataMat(6,trial+rep-1)= tAction;
            S.dataMat(7,trial+rep-1)= interCond2ShownTime;
            S.dataMat(8,trial+rep-1)= feedbackTime;
            S.dataMat(9,trial+rep-1)= finalGapTime;            
            S.dataMat(10,trial+rep-1)= trial_endTime;
            S.dataMat(11,trial+rep-1)= 0; %catchTrialShownTime
            S.dataMat(12,trial+rep-1)= keyToPress;
            S.dataMat(13,trial+rep-1)= fdbck;
            S.dataMat(14,trial+rep-1)= faceNr;
            
            S.clicks(1:length(click), trial+rep-1) = click;
            S.tClicks(1:length(tClick), trial+rep-1) = tClick;
            S.preClicks(1:length(preClick), trial+rep-1) = preClick;
            S.tPreClicks(1:length(tPreClick), trial+rep-1) = tPreClick;
            S.postClicks(1:length(postClick), trial+rep-1) = postClick;
            S.tPostClicks(1:length(tPostClick), trial+rep-1) = tPostClick;

        end
        %Pause - Noise
        S.NoiseTime = [S.NoiseTime toc];
        Screen('DrawTexture',S.window,S.Textures(17,1),[],S.textureWhiteNoise,0);
        Screen('DrawLines',S.window,S.allCoords,S.crossWidthPix,S.crossColor);
        Screen('Flip',S.window);
        while toc-S.NoiseTime(length(S.NoiseTime))<S.whiteNoiseTime(block)
            if keyCode(S.escKey) %If you click escape, the run finishes
                S.runTime=toc;
                sca;
                return;
            end
        end
        block = block+1;
        trial = trial+rep;
    end
    % ============ Finish ============
    S.runFinalTime = toc;
    DrawFormattedText(S.window, 'Experiment Finished \n\n Press "Esc" Key To Exit',...
    'center', 'center', S.white);
    Screen('Flip', S.window);
    WaitSecs(0.5);
    KbStrokeWait;
    sca;
    S.runTime=toc;
    S.runTimeMin= S.runTime/60;
    [keyIsDown,clickTime,keyCode]= KbCheck;
    if keyCode(S.escKey)
        sca;
        return;
    end
end