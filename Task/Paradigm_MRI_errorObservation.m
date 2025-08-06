function [S] = Paradigm_MRI_errorObservation(S,rect_diam)

% Usage: [S] = Paradigm_MRI(S)
%
% Inputs:
%   : S - struct containing very important info (screen, subject, colors,
%   textures, trigger, response box, etc)
%
% Outputs:
%   : S - struct containing time of start, end and trigger of the
%   stimulation.
%
    %% 
    HideCursor();
    % ======= Initialize variables and clock =======
    trial=1;
    block=1;
    S.NoiseTime = [];
    tic
    %% 
    % ============== Identify Key Codes ==============
    
    DrawFormattedText(S.window, 'Observation', 'center', 'center', S.white);
    Screen('Flip',S.window);
    while toc < 3
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if keyCode(S.escKey) %If you click escape, the run finishes
            S.runTime=toc;
            sca;
            return;
        end
    end
     
    % Left Button
    DrawFormattedText(S.window, 'Press Left Button', 'center', 'center', S.white);
    Screen('Flip',S.window);
    pr = 1;
    while pr
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if length(find(keyCode==1)) > 0
            S.leftKeyCode = find(keyCode==1);
            pr = 0;
        end
    end
    KbEventFlush(); 

    % Right Button
    DrawFormattedText(S.window, 'Press Right Button', 'center', 'center', S.white);
    Screen('Flip',S.window);
    pr = 1;
    while pr
        [keyIsDown,clickTime,keyCode]= KbCheck;
        if length(find(keyCode==1)) > 0 && find(keyCode==1) ~= S.leftKeyCode
            S.rightKeyCode = find(keyCode==1);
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
            if rect_diam == 1
                respNr= S.respMatRand(trial+rep-1);
            else
                respNr= S.respMatRand2(trial+rep-1);
            end
            faceNr = S.face(trial+rep-1);
            click = 0;
            tClick = 0;
            % ============ Gap Presentation ============
            gapShownTime= toc;
            if rep == 1 || ismember(trial+rep-2,S.catchTrials) || trial+rep-1 == 25 % if rep ~= 1, the stimulus maintains from the last phase (inter-condition gap 2)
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
            while toc-instShownTime < S.instructionTime
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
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
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
            % ============== Action Cycle ==============
            tAction= toc;
            Screen('DrawTexture',S.window,S.Textures(respNr,1),[],S.textureRect,0);
            Screen('Flip',S.window);
            while toc-tAction < S.actionTime
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
             % ============ Inter Condition Gap 2 Presentation ============
            interCond2ShownTime= toc;
            Screen('DrawLines',S.window,S.allCoords,S.crossWidthPix,S.crossColor);
            Screen('Flip',S.window,0,1);
            while toc-interCond2ShownTime < S.interCondTime2(trial+rep-1)
                [keyIsDown,clickTime,keyCode]= KbCheck;
                if keyCode(S.escKey) %If you click escape, the run finishes
                    S.runTime=toc;
                    sca;
                    return;
                end
            end
            trial_endTime = toc;
            % ============ Catch Trials Presentation ============
            if ismember(trial+rep-1,S.catchTrials)
                catchTrialShownTime = toc;
                Screen('DrawTexture',S.window,S.Textures(26,1),[],S.textureRect,0);
                Screen('Flip',S.window);
                while toc-catchTrialShownTime < S.catchTrialTime
                    [keyIsDown,clickTime,keyCode]= KbCheck;
                    if keyCode(S.leftKeyCode) 
                        click = [click 1];
                        tClick = [tClick toc];
                    elseif keyCode(S.rightKeyCode)
                        click = [click 2];
                        tClick = [tClick toc];
                    elseif keyCode(S.escKey) %If you click escape, the run finishes
                        S.runTime=toc;
                        sca;
                        return;
                    end
                    if toc-catchTrialShownTime < S.catchTrialTime-0.07
                        pause(0.07)
                    end
                end
            end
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
            S.dataMat(2,trial+rep-1)= respNr;
            S.dataMat(3,trial+rep-1)= gapShownTime;
            S.dataMat(4,trial+rep-1)= instShownTime;
            S.dataMat(5,trial+rep-1)= interCondShownTime;
            S.dataMat(6,trial+rep-1)= tAction;
            S.dataMat(7,trial+rep-1)= interCond2ShownTime;
            S.dataMat(8,trial+rep-1)= 0;%feedbackTime;
            S.dataMat(9,trial+rep-1)= 0;%finalGapTime; 
            S.dataMat(10,trial+rep-1)= trial_endTime;
            if ismember(trial+rep-1,S.catchTrials)
                S.dataMat(11,trial+rep-1)= catchTrialShownTime;
            else
                S.dataMat(11,trial+rep-1)= 0;
            end
            S.dataMat(12,trial+rep-1)= 0; %keyToPress;
            S.dataMat(13,trial+rep-1)= 0; %fdbck;
            S.dataMat(14,trial+rep-1)= faceNr;
            
            S.clicks(1:length(click), trial+rep-1) = click;
            S.tClicks(1:length(tClick), trial+rep-1) = tClick;
            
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