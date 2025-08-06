 function [S] = initSettings(S)
%Initialise parameters for the error monitoring fmri protocol.
% Usage: [S] = initSettings(S);
%
% Inputs:
%   : S - struct containing very important info (subject, trigger, response box)
% Outputs:
%   : S - same as input, with a lot more info (screen, textures, colors,
%   timings, etc)

    PsychDefaultSetup(2);
    Screen('Preference', 'SkipSyncTests', 1);
    screens= Screen('Screens',1);
    S.screenNumber= max(screens);
    S.white=WhiteIndex(S.screenNumber);
    S.black=BlackIndex(S.screenNumber);
    S.grey= white/2;
    [S.window,S.windowRect]= PsychImaging('OpenWindow',S.screenNumber,S.black);
    HideCursor();
    [S.screenXpixels, S.screenYpixels]= Screen('WindowSize', S.window);
    [S.xCenter, S.yCenter]= RectCenter(S.windowRect);
    Screen('BlendFunction', S.window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    S.TR=1;
    S.dist = 99; % Distance from eye to screen in cm
    [S.width, height]=Screen('DisplaySize', S.window);
    S.width = S.width/10;
    
    % ============== Basic Settings ==============
    S.NrTrials= 48;
    S.face = Shuffle(repelem([1:4],12)); 
    S.NrReps = Shuffle([15,16,17]);
    S.readyTime= 9*S.TR;
    S.gapTime= 0.5*S.TR;
    S.instructionTime= 0.5*S.TR; 
    S.interCondTime1 = Shuffle(repelem([1,2,3]*S.TR,16));
    S.actionTime= 1*S.TR;
    S.interCondTime2 = Shuffle(repelem([1,2,3]*S.TR,16)); 
    S.interCondTime2_fdbck = Shuffle(repelem([1.5,2.5,3.5]*S.TR,16));
    S.whiteNoiseTime = Shuffle([10,11,12]*S.TR);
    S.feedbackTime = 0.5*S.TR;
    S.finalGapTime = Shuffle(repelem([1,2,3]*S.TR,16)); 
    S.catchTrialTime = 3*S.TR;
    S.catchTrials = randi([1 S.NrTrials],1,8);
    
    % ============== Import Textures ==============
    dir_fig = 'C:\toolbox\paradigm_fMRI\SocialErrorMonitoring\Paradigm - ACC subregions\Task\figures\';

    dir_rect_green = strcat(dir_fig, 'rect_green\');
    dir_rect_red = strcat(dir_fig, 'rect_red\');
    dir_diam_green = strcat(dir_fig, 'diam_green\');
    dir_diam_red = strcat(dir_fig, 'diam_red\');
    
    dir_rectGreen_happyLeft = strcat(dir_rect_green, 'happy_left\');
    dir_rectGreen_happyRight = strcat(dir_rect_green, 'happy_right\');
    dir_rectGreen_sadLeft = strcat(dir_rect_green, 'sad_left\');
    dir_rectGreen_sadRight = strcat(dir_rect_green, 'sad_right\');
    
    dir_rectRed_happyLeft = strcat(dir_rect_red, 'happy_left\');
    dir_rectRed_happyRight = strcat(dir_rect_red, 'happy_right\');
    dir_rectRed_sadLeft = strcat(dir_rect_red, 'sad_left\');
    dir_rectRed_sadRight = strcat(dir_rect_red, 'sad_right\');
    
    dir_diamGreen_happyLeft = strcat(dir_diam_green, 'happy_left\');
    dir_diamGreen_happyRight = strcat(dir_diam_green, 'happy_right\');
    dir_diamGreen_sadLeft = strcat(dir_diam_green, 'sad_left\');
    dir_diamGreen_sadRight = strcat(dir_diam_green, 'sad_right\');
    
    dir_diamRed_happyLeft = strcat(dir_diam_red, 'happy_left\');
    dir_diamRed_happyRight = strcat(dir_diam_red, 'happy_right\');
    dir_diamRed_sadLeft = strcat(dir_diam_red, 'sad_left\');
    dir_diamRed_sadRight = strcat(dir_diam_red, 'sad_right\');
    
    whiteNoise = imread(char(dir_fig + "white-noise.jpg"));
    
    rightClick_leftHand = imread(char(dir_fig + "rightClick_leftHand.tif"));
    leftClick_leftHand = imread(char(dir_fig + "leftClick_leftHand.tif"));
    rightClick_rightHand = imread(char(dir_fig + "rightClick_rightHand.tif"));
    leftClick_rightHand = imread(char(dir_fig + "leftClick_rightHand.tif"));
    
    correct_fdbck = imread(char(dir_fig + "correct_v3.tif"));
    error_fdbck = imread(char(dir_fig + "error_v5.tif"));
    
    rect_right = imread(char(dir_fig + "rect_right_v2.tif"));
    rect_left = imread(char(dir_fig + "rect_left_v2.tif"));
    
    catchTrials = imread(char(dir_fig + "catch_trial_v4.tif"));
    
    % ============== Setup Textures ==============
    S.Textures= zeros(16,4);
    
    for f=1:length(S.Textures(1,:))
        
        rectGreen_happyLeft = imread(strcat(dir_rectGreen_happyLeft, 'fig', mat2str(f), '.png'));
        rectGreen_happyRight = imread(strcat(dir_rectGreen_happyRight, 'fig', mat2str(f), '.png'));
        rectGreen_sadLeft = imread(strcat(dir_rectGreen_sadLeft, 'fig', mat2str(f), '.png'));
        rectGreen_sadRight = imread(strcat(dir_rectGreen_sadRight, 'fig', mat2str(f), '.png'));
        
        rectRed_happyLeft = imread(strcat(dir_rectRed_happyLeft, 'fig', mat2str(f), '.png'));
        rectRed_happyRight = imread(strcat(dir_rectRed_happyRight, 'fig', mat2str(f), '.png'));
        rectRed_sadLeft = imread(strcat(dir_rectRed_sadLeft, 'fig', mat2str(f), '.png'));
        rectRed_sadRight = imread(strcat(dir_rectRed_sadRight, 'fig', mat2str(f), '.png'));
        
        diamGreen_happyLeft = imread(strcat(dir_diamGreen_happyLeft, 'fig', mat2str(f), '.png'));
        diamGreen_happyRight = imread(strcat(dir_diamGreen_happyRight, 'fig', mat2str(f), '.png'));
        diamGreen_sadLeft = imread(strcat(dir_diamGreen_sadLeft, 'fig', mat2str(f), '.png'));
        diamGreen_sadRight = imread(strcat(dir_diamGreen_sadRight, 'fig', mat2str(f), '.png'));
        
        diamRed_happyLeft = imread(strcat(dir_diamRed_happyLeft, 'fig', mat2str(f), '.png'));
        diamRed_happyRight = imread(strcat(dir_diamRed_happyRight, 'fig', mat2str(f), '.png'));
        diamRed_sadLeft = imread(strcat(dir_diamRed_sadLeft, 'fig', mat2str(f), '.png'));
        diamRed_sadRight = imread(strcat(dir_diamRed_sadRight, 'fig', mat2str(f), '.png'));
        
        S.Textures(1, f)= Screen('MakeTexture',S.window,rectGreen_happyLeft);
        S.Textures(2, f)= Screen('MakeTexture',S.window,rectGreen_happyRight);
        S.Textures(3, f)= Screen('MakeTexture',S.window,rectGreen_sadLeft);
        S.Textures(4, f)= Screen('MakeTexture',S.window,rectGreen_sadRight);
        
        S.Textures(5, f)= Screen('MakeTexture',S.window,diamGreen_happyLeft);
        S.Textures(6, f)= Screen('MakeTexture',S.window,diamGreen_happyRight);
        S.Textures(7, f)= Screen('MakeTexture',S.window,diamGreen_sadLeft);
        S.Textures(8, f)= Screen('MakeTexture',S.window,diamGreen_sadRight);
        
        S.Textures(9, f)= Screen('MakeTexture',S.window,rectRed_happyLeft);
        S.Textures(10, f)= Screen('MakeTexture',S.window,rectRed_happyRight);
        S.Textures(11, f)= Screen('MakeTexture',S.window,rectRed_sadLeft);
        S.Textures(12, f)= Screen('MakeTexture',S.window,rectRed_sadRight);
        
        S.Textures(13, f)= Screen('MakeTexture',S.window,diamRed_happyLeft);
        S.Textures(14, f)= Screen('MakeTexture',S.window,diamRed_happyRight);
        S.Textures(15, f)= Screen('MakeTexture',S.window,diamRed_sadLeft);
        S.Textures(16, f)= Screen('MakeTexture',S.window,diamRed_sadRight);
    end
    
    S.Textures(17,1)= Screen('MakeTexture',S.window,whiteNoise);
    
    S.Textures(18,1)= Screen('MakeTexture',S.window,rightClick_leftHand);
    S.Textures(19,1)= Screen('MakeTexture',S.window,leftClick_leftHand);
    S.Textures(20,1)= Screen('MakeTexture',S.window,rightClick_rightHand);
    S.Textures(21,1)= Screen('MakeTexture',S.window,leftClick_rightHand);
    
    S.Textures(22,1)= Screen('MakeTexture',S.window,correct_fdbck);
    S.Textures(23,1)= Screen('MakeTexture',S.window,error_fdbck);
    
    S.Textures(24,1)= Screen('MakeTexture',S.window,rect_right);
    S.Textures(25,1)= Screen('MakeTexture',S.window,rect_left);
    
    S.Textures(26,1)= Screen('MakeTexture',S.window,catchTrials);
    
    % ============== Design Image Rect ==============
    S.pixelsY=angle2pix(S,10);
    S.pixelsX=angle2pix(S,8.6);
    S.textureRect= CenterRectOnPointd([0 0 S.pixelsX S.pixelsY ],S.xCenter,S.yCenter); 
    S.textureWhiteNoise = CenterRectOnPointd([0 0 S.screenXpixels S.screenYpixels],S.xCenter,S.yCenter);
    
    % ============== Kb Keys to press ==============
    KbName('UnifyKeyNames');
    S.escKey= KbName('ESCAPE');
    S.cKey= KbName('c');
    S.vKey= KbName('v');
    S.triggerKey = [KbName('5') 53];
    
    % ============== Setup Cross Fixation ==============
    Screen('TextFont', S.window, 'Courier New');
    Screen('TextSize', S.window, 48);
    xCoords= [S.xCenter-S.screenXpixels/40 S.xCenter+S.screenXpixels/40 S.xCenter S.xCenter];
    yCoords= [S.yCenter S.yCenter S.yCenter-S.screenXpixels/40 S.yCenter+S.screenXpixels/40];
    S.allCoords= [xCoords; yCoords];
    S.crossWidthPix = 4;
    S.crossColor = [1 1 1];
    
    % ============== Randomise Instructions ==============

    inst_ord = [Shuffle([1:16]) Shuffle([1:16]) Shuffle([1:16])];
    S.instMatRand=inst_ord;
    
    % ============= Randomise Responses (for Observation run) =============
    
    corrResp = [21 20 20 21 19 18 18 19 18 19 19 18 20 21 21 20];
    corrResp2 = [19 18 18 19 21 20 20 21 20 21 21 20 18 19 19 18];
    responses = zeros(16,3);
    figs = [18:21];
    for i=1:16
        errResp = figs(figs~=corrResp(i));
        responses(i,:) = Shuffle([repelem(corrResp(i),2), randsample(errResp,1)]);
    end
    resp_ord = zeros(1,48);
    resp_ord2 = zeros(1,48);
    for i=1:16
        idx = find(inst_ord == i);
        for rep = 1:3
            idx_rep = idx(rep);
            resp_ord(idx_rep) = responses(i,rep);

            if resp_ord(idx_rep)==corrResp(i)
                resp_ord2(idx_rep) = corrResp2(i);
            else
                resp_ord2(idx_rep) = randsample(figs(figs~=corrResp2(i)),1);
            end
        end
    end
    S.respMatRand=resp_ord;
    S.respMatRand2=resp_ord2;
    
    % ============== Create dataMat ==============
    
    S.dataMat= nan(14,S.NrTrials);
    
    S.clicks = zeros(5,S.NrTrials);
    S.tClicks = zeros(5,S.NrTrials);
    S.preClicks = zeros(5,S.NrTrials);
    S.tPreClicks = zeros(5,S.NrTrials);
    S.postClicks = zeros(5,S.NrTrials);
    S.tPostClicks = zeros(5,S.NrTrials);
    
    S.changeRuleTime = 0;
    
end