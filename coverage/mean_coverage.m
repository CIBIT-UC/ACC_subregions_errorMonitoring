clc;clear all;close all;
%% 
folder = "F:\ACCsubregions_data\out_mask05_tSNR20";
file = strcat(folder, "\coverage_tsnr_per_ROI_run.csv");

%% 
C = readtable(file);
VOIS = ["CG_A","CG_B","CG_C","CG_D","CG_E","CG_F","CG_G","CG_H","CG_I","CG_J"];
sem   = @(x) std(x,0,'omitnan') ./ sqrt(sum(~isnan(x)));
pmean = @(x,P) splitapply(@(a) mean(a,'omitnan'), x, findgroups(P));   % média por participante
out = {};
for v = 1:numel(VOIS)
    k  = string(C.VOI) == VOIS(v);          % todas as runs da subregião
    ku = k & ~C.excluded;                   % só as runs que entraram na análise
    cov_p = pmean(C.coverage_used(k),     string(C.Participant(k)));
    tsA_p = pmean(C.tsnr_median_all(k),   string(C.Participant(k)));
    tsU_p = pmean(C.tsnr_median_used(ku), string(C.Participant(ku)));
    out(end+1,:) = {VOIS(v), 100*mean(cov_p), 100*sem(cov_p), sum(C.excluded(k)), ...
        mean(tsA_p), sem(tsA_p), mean(tsU_p,'omitnan'), sem(tsU_p), numel(tsU_p)};
end
res = cell2table(out, 'VariableNames', {'VOI','cov_mean_pct','cov_SEM_pct','n_runs_excluded', ...
    'tsnr_all_mean','tsnr_all_SEM','tsnr_used_mean','tsnr_used_SEM','n_participants_tsnr'});
cov_table = groupsummary(C, 'VOI', {'median','min','max'}, 'coverage_used');
