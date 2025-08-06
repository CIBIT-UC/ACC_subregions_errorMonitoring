%%  ====================== EDA data processing: LMM ========================

clc; clear all; close all;
%% 
age = [0 33 29 29 26 26 27 21 18 21 27];
gender = ["none" "m" "f" "f" "m" "m" "f" "f" "m" "m" "f"];

happy_green = [1,2,5,6];
happy_red = [9,10,13,14];
sad_green = [3,4,7,8];
sad_red = [11,12,15,16];

inst_name = ["happy_green" "happy_red" "sad_green" "sad_red"];
inst = [happy_green; happy_red; sad_green; sad_red];
%% 
idx = 1;
ii=1;
for s=2:11
    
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
    
    for r=1%runs
        
        events = readtable(strcat('F:\ACC_subregions\Data\', sub, '\MRI\nifti\func\run', num2str(r), ...
            '\physio_data\events_05_6_all_conds.csv'));
        events_scr = events(find(events.EDA_SCR==1),:);
        events_scr = events_scr(find(events_scr.Condition~="Other"),:);
        
        protocol = load(strcat("F:\ACC_subregions\Data\", sub, ...
            "\protocol\protocol_R", mat2str(r), ".mat"));
        protocol = protocol.prt_table;
        
        conditions = string(unique(events.Condition));
        
        if sum(contains(conditions, ["Correct","Error"]))
            run_cond = "Response";
            protocol = ...
                protocol(protocol.Condition=="Error" | protocol.Condition=="Correct",:);
        elseif sum(contains(conditions, ["Fdbck_corr","Fdbck_corr"]))
            run_cond = "Feedback";
            protocol = ...
                protocol(protocol.Condition=="Fdbck_err" | protocol.Condition=="Fdbck_corr",:);
        elseif sum(contains(conditions, ["Obs_corr","Obs_corr"]))
            run_cond = "Observation";
            protocol = ...
                protocol(protocol.Condition=="Obs_err" | protocol.Condition=="Obs_corr",:);
        end
        
        scr_freq{ii, 1} = sub;
        scr_freq{ii,2} = r;
        scr_freq{ii,3} = run_cond;
        scr_freq{ii,4} = "Correct";
        scr_freq{ii,5} = (sum((events.Condition=="Correct" | ...
            events.Condition=="Fdbck_corr" | events.Condition=="Obs_corr") & ...
            events.EDA_SCR==1))/sum(events.Condition=="Correct" | ...
            events.Condition=="Fdbck_corr" | events.Condition=="Obs_corr");
        scr_freq{ii,6} = age(s);
        scr_freq{ii,7} = gender(s);
        
        scr_freq{ii+1, 1} = sub;
        scr_freq{ii+1,2} = r;
        scr_freq{ii+1,3} = run_cond;
        scr_freq{ii+1,4} = "Error";
        scr_freq{ii+1,5} = (sum((events.Condition=="Error" | ...
            events.Condition=="Fdbck_err" | events.Condition=="Obs_err") & ...
            events.EDA_SCR==1))/sum(events.Condition=="Error" | ...
            events.Condition=="Fdbck_err" | events.Condition=="Obs_err");
        scr_freq{ii+1,6} = age(s);
        scr_freq{ii+1,7} = gender(s);
        
        ii=ii+2;
        
        instruction_new = strings(height(protocol), 1);
        
        for p=1:height(protocol)
            for i = 1:4
                if ismember(protocol.Instruction(p),inst(i,:))
                    instruction_new(p) = inst_name(i);
                end
            end
        end
        
        protocol.Instruction_new = instruction_new;
        
        for e=1:height(events_scr)
            
            lmm{idx,1} = sub;
            lmm{idx,2} = r;
            lmm{idx,3} = run_cond;
            lmm{idx,4} = protocol.Instruction_new(e);

            if string(events_scr.Condition(e)) == "Correct" || ...
                    string(events_scr.Condition(e)) == "Fdbck_corr" || ...
                    string(events_scr.Condition(e)) == "Obs_corr"

                lmm{idx,5} = "Correct";

            elseif string(events_scr.Condition(e)) == "Error" || ...
                    string(events_scr.Condition(e)) == "Fdbck_err" || ...
                    string(events_scr.Condition(e)) == "Obs_err"

                lmm{idx,5} = "Error";

            end

            lmm{idx,6} = events_scr.SCR_Peak_Amplitude(e);

            lmm{idx,7} = age(s);
            lmm{idx,8} = gender(s);

            idx = idx+1;
        end

    end
    
end  
%% Save file
lmm_table = array2table(lmm, 'VariableNames', ...
    {'Participant', 'Run', 'Condition', 'Instruction', 'Performance', 'SCR_amp', 'Age', 'Gender'});

writetable(lmm_table, 'F:\ACC_subregions\Data\results\EDA_SCR_amplitudes_05_6_all_conds.xls');
%% 
scr_freq_table = array2table(scr_freq, 'VariableNames', ...
    {'Participant', 'Run', 'Condition', 'Performance', 'SCR_freq', 'Age', 'Gender'});

writetable(scr_freq_table, 'F:\ACC_subregions\Data\results\EDA_SCR_frequency_05_6_all_conds.xls');
