%% coverage_analysis.m
% Extract ACC ROI coverage and tSNR metrics for each participant and run.
%
% Outputs:
%   - coverage_tsnr_per_ROI_run.csv: one row per participant, run and ACC subregion
%   - mask_coverage_frequency.nii: voxel-wise frequency across runs
%   - coverage.mat: the run-level coverage table
%
% A run is not excluded. The 'below_min_voxels' column only flags ROI/run
% combinations with fewer than min_vox voxels meeting the selection criteria.
% Requires SPM12 on the MATLAB path.

clear; clc

%% Configuration
root      = 'F:/ACCsubregions_data/';
vois_dir  = 'F:/ACCsubregions_data/ROIs/Atlas/';
glm_name  = 'GLM_trial_mask05';  % Existing GLM folder
out_name  = 'out_mask05_tSNR20';     % Output folder
tsnr_dir  = fullfile(root, 'tsnr_output', 'tsnr');
tsnr_min  = 20;  % Minimum tSNR for a voxel to be retained
min_vox   = 10;  % Flag ROI/run combinations with fewer than this number
sub_idx   = [];  % [] = all participants

out_dir = fullfile(root, out_name);
if ~exist(out_dir, 'dir'), mkdir(out_dir); end
if ~exist(tsnr_dir, 'dir'), mkdir(tsnr_dir); end

data = dir(fullfile(root, 'P*'));
data = data([data.isdir]);
if isempty(sub_idx), sub_idx = 1:numel(data); end

%% ACC ROIs (Yale atlas)
vois_names = ["CG_A" "CG_B" "CG_C" "CG_D" "CG_E" ...
              "CG_F" "CG_G" "CG_H" "CG_I" "CG_J"];
nV = numel(vois_names);
vois = arrayfun(@(n) fullfile(vois_dir, 'Yale', 'ACC', [char(n) '.nii']), ...
    vois_names, 'UniformOutput', false);

% Store ROI voxel coordinates in millimetres.
roi_xyz = cell(1, nV);
for v = 1:nV
    Vr = spm_vol(vois{v});
    Yr = spm_read_vols(Vr);
    [i1, i2, i3] = ind2sub(size(Yr), find(Yr > 0));
    roi_xyz{v} = Vr.mat * [i1(:)'; i2(:)'; i3(:)'; ones(1, numel(i1))];
end

%% Run-level accumulators
Cov = {};
mask_sum = [];
n_mask_runs = 0;
Vmask_ref = [];

%% Main loop
for i = sub_idx
    sub = data(i).name;
    fprintf('\n=== %s ===\n', sub);

    data_func = dir(fullfile(data(i).folder, sub, 'nifti', 'func', 'run*'));
    runs = find(~strcmp({data_func.name}, 'run_PA'));

    for j = runs
        run_name = data_func(j).name;
        spm_folder = fullfile(data_func(j).folder, run_name, glm_name);
        spm_file = fullfile(spm_folder, 'SPM.mat');
        if ~exist(spm_file, 'file')
            warning('Missing SPM.mat: %s %s', sub, run_name);
            continue
        end
        fprintf('%s\n', run_name);

        SPM = load(spm_file);
        SPM = SPM.SPM;

        % Locate the constant beta image used to identify valid GLM voxels.
        nB = numel(SPM.xX.name);
        assert(contains(SPM.xX.name{nB}, 'constant'), ...
            'The last design column is not the constant: %s %s', sub, run_name);
        beta_base = fullfile(spm_folder, sprintf('beta_%04d.nii', nB));

        % Load the GLM mask and tSNR map; compute the latter if necessary.
        mask_file = fullfile(spm_folder, 'mask.nii');
        func_file = fullfile(data_func(j).folder, run_name, ...
            [sub '_' run_name '_noNV_SCCTBL_3DMCTS_topup_THP0_bvbabel.nii']);
        tsnr_file = fullfile(tsnr_dir, [sub '_' run_name '_tsnr.nii']);
        if ~exist(tsnr_file, 'file')
            compute_tsnr(func_file, tsnr_file);
        end

        Vb = spm_vol(beta_base);
        const = spm_read_vols(Vb);
        mk = spm_read_vols(spm_vol(mask_file)) > 0;
        ts = spm_read_vols(spm_vol(tsnr_file));
        assert(isequal(size(const), size(mk), size(ts)), ...
            'Image dimensions do not match: %s %s', sub, run_name);

        % Calculate coverage and tSNR metrics for each ACC subregion.
        for v = 1:nV
            lin = roi_to_linear(roi_xyz{v}, Vb);
            cv = const(lin);
            tv = ts(lin);
            mv = mk(lin);

            n_roi = size(roi_xyz{v}, 2);
            n_in_mask = sum(mv);
            selected = isfinite(cv) & mv & isfinite(tv) & (tv >= tsnr_min);
            n_used = sum(selected);
            below_min_voxels = n_used < min_vox;

            tsnr_median_all = median(tv(isfinite(tv)));
            tsnr_median_used = median(tv(selected));

            Cov(end+1,:) = {sub, run_name, vois_names(v), n_roi, ...
                n_in_mask, n_in_mask / n_roi, n_used, n_used / n_roi, ...
                below_min_voxels, tsnr_median_all, tsnr_median_used}; %#ok<SAGROW>
        end

        % Accumulate the selected-voxel mask across runs.
        Vm = spm_vol(mask_file);
        if isempty(mask_sum)
            mask_sum = zeros(size(mk));
            Vmask_ref = Vm;
        end
        if isequal(size(mk), size(mask_sum))
            mask_sum = mask_sum + (mk & isfinite(const) & isfinite(ts) & (ts >= tsnr_min));
            n_mask_runs = n_mask_runs + 1;
        else
            warning('Mask dimensions differ; skipping frequency map for %s %s', sub, run_name);
        end
    end
end

%% Save coverage tables
C = cell2table(Cov, 'VariableNames', {'Participant', 'Run', 'VOI', ...
    'n_roi_vox', 'n_in_mask', 'coverage', 'n_used', 'coverage_used', ...
    'below_min_voxels', 'tsnr_median_all', 'tsnr_median_used'});

fprintf('\n=== Voxel selection: tSNR >= %g | minimum flagged voxel count = %d ===\n', ...
    tsnr_min, min_vox);
if ~isempty(C)
    fprintf('ROI/run combinations below %d voxels: %d of %d\n', ...
        min_vox, sum(C.below_min_voxels), height(C));
    disp(groupsummary(C, 'VOI', {'sum', 'median'}, ...
        {'below_min_voxels', 'n_used', 'coverage_used'}));
end

writetable(C, fullfile(out_dir, 'coverage_tsnr_per_ROI_run.csv'));
save(fullfile(out_dir, 'coverage.mat'), 'C');

if n_mask_runs > 0
    Vmask_ref.fname = fullfile(out_dir, 'mask_coverage_frequency.nii');
    Vmask_ref.dt = [16 0];
    Vmask_ref.pinfo = [1; 0; 0];
    Vmask_ref.n = [1 1];
    if isfield(Vmask_ref, 'private'), Vmask_ref = rmfield(Vmask_ref, 'private'); end
    spm_write_vol(Vmask_ref, mask_sum / n_mask_runs);
end

%% Local functions
function lin = roi_to_linear(xyz_h, Vref)
% Convert ROI coordinates to linear indices in the reference image grid.
ijk = Vref.mat \ xyz_h;
ijk = round(ijk(1:3,:));
ok = all(ijk >= 1, 1) & ...
    ijk(1,:) <= Vref.dim(1) & ...
    ijk(2,:) <= Vref.dim(2) & ...
    ijk(3,:) <= Vref.dim(3);
lin = sub2ind(Vref.dim, ijk(1,ok), ijk(2,ok), ijk(3,ok));
lin = lin(:);
end

function compute_tsnr(func_file, out_file)
% Compute temporal SNR as the mean divided by the standard deviation over time.
V = spm_vol(func_file);
n = numel(V);
s = zeros(V(1).dim);
ss = zeros(V(1).dim);
for k = 1:n
    y = spm_read_vols(V(k));
    s = s + y;
    ss = ss + y.^2;
end
mu = s / n;
sd = sqrt(max((ss - s.^2 / n) / (n - 1), 0));
tsnr = mu ./ sd;
tsnr(~isfinite(tsnr)) = NaN;
Vo = V(1);
Vo.fname = out_file;
Vo.dt = [16 0];
Vo.pinfo = [1; 0; 0];
Vo.n = [1 1];
Vo.descrip = 'tSNR (mean/SD over time)';
if isfield(Vo, 'private'), Vo = rmfield(Vo, 'private'); end
spm_write_vol(Vo, tsnr);
end
