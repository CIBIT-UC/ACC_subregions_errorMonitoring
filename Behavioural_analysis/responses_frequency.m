
%% ================= RESPONSE FREQUENCIES =================
clear; clc;

dir_files = 'F:\ACCsubregions_data\';

participants = 2:11;

response_types = {
    'Anticipated indecision'
    'Anticipated correct'
    'Anticipated error'
    'Indecision'
    'Correct'
    'Error'
    'Late indecision'
    'Late correct'
    'Late error'
    'No response'
};

% Rows = participants; columns = response types
freq = zeros(length(participants), length(response_types));
%% 
for s = 1:length(participants)

    if participants(s) < 10
        sub = sprintf('P0%d', participants(s));
    else
        sub = sprintf('P%d', participants(s));
    end

    if participants(s) == 10
        runs = 1:5;
    else
        runs = 1:6;
    end

    all_responses = {};

    for r = runs

        file = fullfile(dir_files, sub, 'protocol', ...
            sprintf('Responses_R%d.mat', r));

        if ~isfile(file)
            continue;
        end

        data = load(file, 'response_table');

        all_responses = [all_responses; ...
            cellstr(data.response_table.Result)];

    end

    total_responses = length(all_responses);

    for k = 1:length(response_types)
        freq(s,k) = sum(strcmp(all_responses, response_types{k})) ...
                    / total_responses * 100;
    end

end

%% Group mean and SEM

mean_freq = mean(freq, 1);
sem_freq = std(freq, 0, 1) ./ sqrt(size(freq, 1));

Results = table(response_types, mean_freq', sem_freq', ...
    'VariableNames', {'ResponseType', 'MeanFrequency', 'SEM'});

disp(Results);

writetable(Results, fullfile(dir_files, ...
    'Response_Frequencies_Group.xlsx'));
