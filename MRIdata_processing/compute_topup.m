% Geometric Distortions Correction - compute topup 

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
        data_topup = [data_func(j).folder, '/', data_func(j).name, '/topup'];
        images_ap_pa = [data_topup, '/', data(i).name, '_' data_func(j).name, '_updown_phase.nii'];
        
        output_results = [data_topup, '/topup_results'];
        output_images = [data_topup, '/topup_images'];
 
        cmd=sprintf(['topup --imain=' images_ap_pa, ' --datain=', datain, ' --config=b0_conf.cnf', ' --out=', output_results, ' --iout=', output_images]);
        system(cmd);
        
    end
end
   