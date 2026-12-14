%% beta_analysis.m
% - PSC (Pernet): sc = beta * SF / constant * 100
% - Voxel selection: tSNR >= tsnr_min and min voxel number per subregion and run;
% Requirements: SPM12.

clear all; clc

%% ===== CONFIGURATION =====
root      = 'F:/ACCsubregions_data/';
vois_dir  = 'F:/ACCsubregions_data/ROIs/Atlas/';
glm_name  = 'GLM_trial_mask05';
tag       = 'pernet_mask05_tsnr20';                        % output file suffix
tsnr_dir  = fullfile(root, 'tsnrMaps_output', 'tsnr');   % mapas tSNR (nao dependem do GLM)
tsnr_min  = 20;     % -Inf = no criteria
min_vox   = 10;     % min voxel number per subregion and run
sub_idx   = [];     % [] = all;

if ~exist(tsnr_dir, 'dir'), mkdir(tsnr_dir); end
data = dir(fullfile(root, 'P*'));
data = data([data.isdir]);
if isempty(sub_idx), sub_idx = 1:numel(data); end

%% Yale atlas
vois_names = ["CG_A" "CG_B" "CG_C" "CG_D" "CG_E" "CG_F" "CG_G" "CG_H" "CG_I" "CG_J"];
nV = numel(vois_names);
vois = arrayfun(@(n) fullfile(vois_dir, 'Yale', 'ACC', [char(n) '.nii']), ...
    vois_names, 'UniformOutput', false);

roi_xyz = cell(1, nV);   % voxel coordinates
for v = 1:nV
    Vr = spm_vol(vois{v});
    Yr = spm_read_vols(Vr);
    [i1, i2, i3] = ind2sub(size(Yr), find(Yr > 0));
    roi_xyz{v} = Vr.mat * [i1(:)'; i2(:)'; i3(:)'; ones(1, numel(i1))];
end

progreen = [1,2,5,6];
prored = [9,10,13,14];
antigreen = [3,4,7,8];
antired = [11,12,15,16];

age = [33 29 29 26 26 27 21 18 21 27];
gender = ["m" "f" "f" "m" "m" "f" "f" "m" "m" "f"];
assert(numel(data) == numel(age), 'Number of participants != Number of ages');

mixed_model = {};
Excl = {};                                   % Excluded run x parcel
SF_cache = containers.Map('KeyType', 'double', 'ValueType', 'double');

%% Main cycle
for i = sub_idx

    fprintf('%s\n', data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/nifti/func/run*']);

    if data_func(end).name == "run_PA"
        runs = [1:size(data_func,1)-1];
    else
        runs = [1:size(data_func,1)];
    end

    for j = runs

        disp(data_func(j).name);
        spm_folder = [data_func(j).folder, '/', data_func(j).name, '/', glm_name];

        if ~exist(strcat(spm_folder, '/SPM.mat'), 'file')
            warning('Sem SPM.mat: %s %s', data(i).name, data_func(j).name); continue
        end

        % Load SPM file
        SPM = load(strcat(spm_folder, '/SPM.mat'));
        SPM = SPM.SPM;

        % Load protocol 
        protocol = load([data(i).folder, '/', data(i).name, '/protocol/protocol_R', ...
            data_func(j).name(4:end), '.mat']);
        protocol = protocol.prt_table;

        protocol_dir = strcat(data(i).folder, '/', data(i).name,"/beh/");
        protocol_file = dir(fullfile(protocol_dir, strcat("*run-0",num2str(r),"_events.tsv")));
        protocol_filename = strcat(protocol_file.folder,"\",protocol_file.name);
        protocol = readtable(protocol_filename, 'FileType', 'text', 'Delimiter', '\t');

        trials  = find(contains(SPM.xX.name, "resp_idx_"));
        names_U = cellfun(@(c) c{1}, {SPM.Sess(1).U.name}, 'UniformOutput', false);

        % Constant (Last column)
        nB = numel(SPM.xX.name);
        assert(contains(SPM.xX.name{nB}, 'constant'), 'Constant is not in last column');
        beta_file_base = fullfile(spm_folder, sprintf('beta_%04d.nii', nB));

        % tSNR (preprocessed data; computed once per run)
        func_file = fullfile(data_func(j).folder, data_func(j).name, ...
            [data(i).name '_' data_func(j).name '_noNV_SCCTBL_3DMCTS_topup_THP0_bvbabel.nii']);
        tsnr_file = fullfile(tsnr_dir, [data(i).name '_' data_func(j).name '_tsnr.nii']);
        if ~exist(tsnr_file, 'file'), compute_tsnr(func_file, tsnr_file); end

        Vb    = spm_vol(beta_file_base);
        const = spm_read_vols(Vb);
        ts    = spm_read_vols(spm_vol(tsnr_file));
        assert(isequal(size(const), size(ts)), 'Grelhas diferentes: %s %s', ...
            data(i).name, data_func(j).name);

        % Voxel selection
        lin = cell(1, nV);  selv = cell(1, nV);
        vois_base = nan(1, nV);  n_used = zeros(1, nV);  excl = false(1, nV);
        for v = 1:nV
            lin{v} = roi_to_linear(roi_xyz{v}, Vb);
            cv = const(lin{v});  tv = ts(lin{v});
            sel = isfinite(cv) & isfinite(tv) & (tv >= tsnr_min);
            selv{v} = sel;  n_used(v) = sum(sel);
            excl(v) = n_used(v) < min_vox;
            if ~excl(v), vois_base(v) = mean(cv(sel)); end
            if excl(v)
                Excl(end+1,:) = {data(i).name, data_func(j).name, vois_names(v), n_used(v)}; %#ok<SAGROW>
            end
        end

        for t = trials

            % Trial index, regexp
            cond_name = char(SPM.xX.name(t));
            tok = regexp(cond_name, 'resp_idx_(\d+)\*', 'tokens', 'once');
            assert(~isempty(tok), 'Nome inesperado: %s', cond_name);
            ntrial = str2double(tok{1});

            % Check: regressor onset matches the protocol timeline onset
            u = find(strcmp(names_U, sprintf('resp_idx_%d', ntrial)));
            assert(numel(u) == 1 && abs(SPM.Sess(1).U(u).ons(1) - protocol.Onset_time(ntrial)) < 1e-3, ...
                'Onset nao coincide: %s %s trial %d', data(i).name, data_func(j).name, ntrial);

            [performance, condition, ok] = classify_event(protocol.Condition(ntrial));
            if ~ok
                error('Trial %d (%s %s) com tipo nao elegivel: %s', ntrial, ...
                    data(i).name, data_func(j).name, string(protocol.Condition(ntrial)));
            end

            stim = protocol{ntrial,4};
            if     ismember(stim, progreen),  inst = "Pro_green";
            elseif ismember(stim, prored),    inst = "Pro_red";
            elseif ismember(stim, antigreen), inst = "Anti_green";
            elseif ismember(stim, antired),   inst = "Anti_red";
            else,  error('Instrucao %d desconhecida', stim);
            end

            % Pernet scaling factor (reference trial peak, normalized by duration)
            d = protocol.Duration(ntrial);
            if ~isKey(SF_cache, d)
                SF_cache(d) = max(conv(ref_event(d, SPM.xBF.dt), SPM.xBF.bf(:,1)));
            end
            SF = SF_cache(d);

            beta_file = fullfile(spm_folder, sprintf('beta_%04d.nii', t));
            bt = spm_read_vols(spm_vol(beta_file));

            for v = 1:nV
                if excl(v)
                    beta = NaN;
                else
                    vals = bt(lin{v});
                    beta = mean(vals(selv{v}), 'omitnan');
                end
                mixed_model(end+1,:) = {data(i).name, j, inst, performance, condition, ...
                    vois_names(v), beta*SF/vois_base(v)*100, age(i), gender(i), ...
                    beta/vois_base(v)*100, SF, n_used(v)}; %#ok<SAGROW>
            end
        end
    end
end

%% Create and save table
mixed_model_table = cell2table(mixed_model, 'VariableNames', ...
    {'Participant'; 'Run'; 'Instruction'; 'Performance'; 'Condition'; 'VOI'; 'sc'; ...
     'age'; 'gender'; 'sc_old'; 'SF'; 'n_vox_used'});

fprintf('\nRows with sc NaN: %d de %d\n', sum(isnan(mixed_model_table.sc)), height(mixed_model_table));
fprintf('Excluded run x subregion (tsnr_min=%g, min_vox=%d): %d\n', tsnr_min, min_vox, size(Excl,1));
if ~isempty(Excl)
    disp(cell2table(Excl, 'VariableNames', {'Participant','Run','VOI','n_used'}))
end

writetable(mixed_model_table, ...
    fullfile(root, ['mixed_model_acc_subregions_' tag '.xlsx']));

%% ---------- Local functions ----------
function [perf, cond, ok] = classify_event(ctype)
ok = true;
switch string(ctype)
    case "Correct",    perf = "Correct"; cond = "Response";
    case "Error",      perf = "Error";   cond = "Response";
    case "Obs_corr",   perf = "Correct"; cond = "Observation";
    case "Obs_err",    perf = "Error";   cond = "Observation";
    case "Fdbck_corr", perf = "Correct"; cond = "Feedback";
    case "Fdbck_err",  perf = "Error";   cond = "Feedback";
    otherwise,         perf = "";        cond = "";  ok = false;
end
end

function ev = ref_event(d, dt)
% Reference event in microtime, using the SPM convention validated by the test:
%  duration 0: impulse with amplitude 1/dt; duration > 0: boxcar spanning
%  round(d/dt)+1 bins, with amplitude 1.
if d == 0
    ev = 1/dt;
else
    ev = ones(round(d/dt) + 1, 1);
end
end

function lin = roi_to_linear(xyz_h, Vref)
ijk = Vref.mat \ xyz_h;
ijk = round(ijk(1:3,:));
ok  = all(ijk >= 1, 1) & ijk(1,:) <= Vref.dim(1) & ijk(2,:) <= Vref.dim(2) & ijk(3,:) <= Vref.dim(3);
lin = sub2ind(Vref.dim, ijk(1,ok), ijk(2,ok), ijk(3,ok));
lin = lin(:);
end

function compute_tsnr(func_file, out_file)
V = spm_vol(func_file);
n = numel(V);
s  = zeros(V(1).dim);
ss = zeros(V(1).dim);
for k = 1:n
    y = spm_read_vols(V(k));
    s  = s + y;
    ss = ss + y.^2;
end
mu = s / n;
sd = sqrt(max((ss - s.^2 / n) / (n - 1), 0));
tsnr = mu ./ sd;
tsnr(~isfinite(tsnr)) = NaN;
Vo = V(1);
Vo.fname = out_file; Vo.dt = [16 0]; Vo.pinfo = [1;0;0]; Vo.n = [1 1];
Vo.descrip = 'tSNR (mean/SD over time)';
if isfield(Vo, 'private'), Vo = rmfield(Vo, 'private'); end
spm_write_vol(Vo, tsnr);
end
