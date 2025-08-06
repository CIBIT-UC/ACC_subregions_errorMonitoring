% Geometric distortions correction - apply topup script

data = dir('/DATAPOOL/ERRORMONITORING/ACC_subregions/P*'); 
datain='/DATAPOOL/ERRORMONITORING/ACC_subregions/datain.txt';

%% 
for i = 1:10
    
    fprintf(data(i).name);
    data_func = dir([data(i).folder, '/', data(i).name, '/nifti/func/run*']);
    
    if i==10
        runs=[1:5];
    else
        runs=[1:6];
    end

    for j = runs
        
        fprintf(data_func(j).name);
            
        % Images after slice timing and motion correction 
        dir_topup = [data_func(j).folder, '/', data_func(j).name, '/topup'];
        data_func_nii = dir(fullfile(dir_topup, '*fmr.nii.gz'));
        images = [data_func_nii.folder, '/', data_func_nii.name];

        topup_results = [dir_topup, '/topup_results'];
        
        out_img_name = string(split(data_func_nii.name, '.'));
        out_img_name = char(out_img_name(1));
        output_images = [dir_topup, '/', out_img_name, '_topup.nii'];

        cmd_01=sprintf(['applytopup --imain=', images, ' ', '--datain=', datain, ' ', '--inindex=1 --topup=', topup_results, ' ', '--out=', output_images, ' ', '--method=jac']);
        system(cmd_01);
        gunzip([output_images, '.gz']);

    end
end
