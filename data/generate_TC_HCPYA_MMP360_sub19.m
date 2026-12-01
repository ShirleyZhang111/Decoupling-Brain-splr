% clear;
% addpath(genpath('functions'))
% addpath('/public/home/dtbrain/project/qcy/toolboxs/spm12');
% 
% label = ft_read_cifti('data/templates/MMP_mpmLR32k.dlabel.nii');
% label = label.indexmax;
% 
% Project = 'HCP-YA';
% 
% % rawData_path = '/public/mig_old_storage/home1/ISTBI_data/HCP/HCP_3T_Rest_Denoised/Unzip/';
% % Condition = 'rfMRI';
% % % Session_name =
% % Session = {'REST1'};
% 
% rawData_path = '/public/home/ISTBI_data/HCP_Task/';
% Condition = 'tfMRI';
% Session_name = {'Emotion','Gambling','Language','Motor','Relational','Social','Working_Memory'};
% Session = {'EMOTION','GAMBLING','LANGUAGE','MOTOR','RELATIONAL','SOCIAL','WM'};
% 
% PE = {'LR','RL'};
% 
% for se = 1:numel(Session)
%     for pe = 1
% 
%         Experiment = [Condition '_' Session{se} '_' PE{pe}];
% 
%         dataPath = [rawData_path Session_name{se} '/preproc/'];
%         File = dir(fullfile(dataPath));
%         SubjectList = cell(size(File));
%         for m = 1:length(File)
%             SubjectList{m}=File(m).name;
%         end
%         SubjectList(1:2)=[];
% 
%         TC = cell(size(SubjectList));
% 
%         for sub = length(SubjectList):-1:1
%             disp([Session{se} ' sub = ' num2str(sub)]);
%             if strcmp(Condition,'tfMRI')
%                 cifti_file = [dataPath SubjectList{sub} '/MNINonLinear/Results/' Experiment '/' Experiment '_Atlas_MSMAll.dtseries.nii'];
%             else
%                 cifti_file = [dataPath SubjectList{sub} '/MNINonLinear/Results/' Experiment '/' Experiment '_Atlas_hp2000_clean.dtseries.nii'];
%             end
%             if exist(cifti_file,'file')
%                 fMRI = ft_read_cifti(cifti_file);
%                 fMRI.dtseries = zscore(fMRI.dtseries,[],2);
% 
%                 idx = find(~isnan(fMRI.dtseries(:,1)));
%                 T = size(fMRI.dtseries,2);
%                 TR = 0.72;
% 
%                 h   = spm_hrf(TR);
%                 H   = fft(h, T);
%                 lam = 0.2;
%                 W   = conj(H)./(abs(H).^2+lam);
%                 fMRI.dtseries(idx,:) = real(ifft(fft(fMRI.dtseries(idx,:)').*W))';
%                 fMRI.dtseries = zscore(fMRI.dtseries,[],2);
% 
%                 TC_sub=[];
%                 for re = max(label):-1:1
%                     TC_sub(re,:) = mean(fMRI.dtseries(label==re,:),'omitnan');
%                 end
%                 for re = 19:-1:1
%                     TC_sub(max(label)+re,:) = mean(fMRI.dtseries(fMRI.brainstructure==re+2,:),'omitnan');
%                 end
%                 TC{sub} = TC_sub;
%             end
% 
%         end
%         SubjectList(cellfun(@isempty,TC))=[];
%         TC(cellfun(@isempty,TC))=[];
% 
%         save_path = 'results/HCP-YA_MMP360+sub19/';
%         if ~exist(save_path,'dir'); mkdir(save_path); end
%         save([save_path Project '_' Experiment '_TC_MMP360+sub19_deconHRF.mat'],'TC','-v7.3');
%         save([save_path Project '_' Experiment '_subjectList.mat'],'SubjectList','-v7.3');
%     end
% end
%%
% clear;
% addpath(genpath('functions'))
% 
% label = ft_read_cifti('data/templates/MMP_mpmLR32k.dlabel.nii');
% label = label.indexmax;
% 
% Project = 'HCP-YA';
% 
% rawData_path = '/public/mig_old_storage/home1/ISTBI_data/HCP/HCP_3T_Rest_Denoised/Unzip/';
% Condition = 'rfMRI';
% Session = {'REST1','REST2'};
% 
% PE = {'LR','RL'};
% 
% for se = 1
%     for pe = 1
% 
%         Experiment = [Condition '_' Session{se} '_' PE{pe}];
% 
%         File = dir(fullfile(rawData_path));
%         SubjectList = cell(size(File));
%         for m = 1:length(File)
%             SubjectList{m}=File(m).name;
%         end
%         SubjectList(1:2)=[];
% 
%         SubjectList = SubjectList(1:100);
% 
%         TC = cell(size(SubjectList));
% 
%         for sub = length(SubjectList):-1:1
%             disp([Session{se} ' sub = ' num2str(sub)]);
%             cifti_file = [rawData_path SubjectList{sub} '/MNINonLinear/Results/' Experiment '/' Experiment '_Atlas_hp2000_clean.dtseries.nii'];
%             if exist(cifti_file,'file')
%                 try
%                     fMRI = ft_read_cifti(cifti_file);
%                 catch
%                     continue
%                 end
%                 data = fMRI.dtseries;
%                 idx = find(~isnan(data(:,1)));
% 
%                 data(idx,:) = bandpass(data(idx,:).',[0.01 0.1],1./0.72)';
%                 data = zscore(data,[],2);
% 
% 
%                 T = size(data,2);
%                 TR = 0.72;
% 
%                 h   = spm_hrf(TR);
%                 H   = fft(h, T);
%                 lam = 0.2;
%                 W   = conj(H)./(abs(H).^2+lam);
%                 data(idx,:) = real(ifft(fft(data(idx,:)').*W))';
%                 data = zscore(data,[],2);
% 
%                 TC_sub=[];
%                 for re = max(label):-1:1
%                     TC_sub(re,:) = mean(data(label==re,:),'omitnan');
%                 end
%                 for re = 19:-1:1
%                     TC_sub(max(label)+re,:) = mean(data(fMRI.brainstructure==re+2,:),'omitnan');
%                 end
%                 TC{sub} = TC_sub;
%             end
%         end
%         SubjectList(cellfun(@isempty,TC))=[];
%         TC(cellfun(@isempty,TC))=[];
% 
%         save_path = 'results/HCP-YA_MMP360+sub19/';
%         if exist(save_path,'dir'); mkdir(save_path); end
%         save([save_path Project '_' Experiment '_TC_MMP360+sub19_filt_deconvHRF.mat'],'TC','-v7.3');
%         save([save_path Project '_' Experiment '_subjectList.mat'],'SubjectList','-v7.3');
%     end
% end
% %%
% clear;
% addpath(genpath('functions'))
% 
% label = ft_read_cifti('data/templates/MMP_mpmLR32k.dlabel.nii');
% label = label.indexmax;
% 
% Project = 'HCP-YA';
% 
% rawData_path = '/public/mig_old_storage/home1/ISTBI_data/HCP/HCP_3T_Rest_Denoised/Unzip/';
% Condition = 'rfMRI';
% Session = {'REST1','REST2'};
% 
% PE = {'LR','RL'};
% 
% for se = 1
%     for pe = 1
% 
%         Experiment = [Condition '_' Session{se} '_' PE{pe}];
% 
%         File = dir(fullfile(rawData_path));
%         SubjectList = cell(size(File));
%         for m = 1:length(File)
%             SubjectList{m}=File(m).name;
%         end
%         SubjectList(1:2)=[];
% 
%         SubjectList = SubjectList(1:100);
% 
%         TC = cell(size(SubjectList));
% 
%         for sub = length(SubjectList):-1:1
%             disp([Session{se} ' sub = ' num2str(sub)]);
%             cifti_file = [rawData_path SubjectList{sub} '/MNINonLinear/Results/' Experiment '/' Experiment '_Atlas_hp2000_clean.dtseries.nii'];
%             if exist(cifti_file,'file')
%                 try
%                     fMRI = ft_read_cifti(cifti_file);
%                 catch
%                     continue
%                 end
%                 data = fMRI.dtseries;
%                 idx = find(~isnan(data(:,1)));
% 
%                 % data(idx,:) = bandpass(data(idx,:).',[0.01 0.1],1./0.72)';
%                 data = zscore(data,[],2);
% 
% 
%                 T = size(data,2);
%                 TR = 0.72;
% 
%                 h   = spm_hrf(TR);
%                 H   = fft(h, T);
%                 lam = 0.2;
%                 W   = conj(H)./(abs(H).^2+lam);
%                 data(idx,:) = real(ifft(fft(data(idx,:)').*W))';
%                 data = zscore(data,[],2);
% 
%                 TC_sub=[];
%                 for re = max(label):-1:1
%                     TC_sub(re,:) = mean(data(label==re,:),'omitnan');
%                 end
%                 for re = 19:-1:1
%                     TC_sub(max(label)+re,:) = mean(data(fMRI.brainstructure==re+2,:),'omitnan');
%                 end
%                 TC{sub} = TC_sub;
%             end
%         end
%         SubjectList(cellfun(@isempty,TC))=[];
%         TC(cellfun(@isempty,TC))=[];
% 
%         save_path = 'results/HCP-YA_MMP360+sub19/';
%         if exist(save_path,'dir'); mkdir(save_path); end
%         save([save_path Project '_' Experiment '_TC_MMP360+sub19_deconvHRF.mat'],'TC','-v7.3');
%         save([save_path Project '_' Experiment '_subjectList.mat'],'SubjectList','-v7.3');
%     end
% end
% %%
% clear;
% addpath(genpath('functions'))
% 
% label = ft_read_cifti('data/templates/MMP_mpmLR32k.dlabel.nii');
% label = label.indexmax;
% 
% Project = 'HCP-YA';
% 
% rawData_path = '/public/mig_old_storage/home1/ISTBI_data/HCP/HCP_3T_Rest_Denoised/Unzip/';
% Condition = 'rfMRI';
% Session = {'REST1','REST2'};
% 
% PE = {'LR','RL'};
% 
% for se = 1
%     for pe = 1
% 
%         Experiment = [Condition '_' Session{se} '_' PE{pe}];
% 
%         File = dir(fullfile(rawData_path));
%         SubjectList = cell(size(File));
%         for m = 1:length(File)
%             SubjectList{m}=File(m).name;
%         end
%         SubjectList(1:2)=[];
% 
%         SubjectList = SubjectList(1:100);
% 
%         TC = cell(size(SubjectList));
% 
%         for sub = length(SubjectList):-1:1
%             disp([Session{se} ' sub = ' num2str(sub)]);
%             cifti_file = [rawData_path SubjectList{sub} '/MNINonLinear/Results/' Experiment '/' Experiment '_Atlas_hp2000_clean.dtseries.nii'];
%             if exist(cifti_file,'file')
%                 try
%                     fMRI = ft_read_cifti(cifti_file);
%                 catch
%                     continue
%                 end
%                 data = fMRI.dtseries;
%                 idx = find(~isnan(data(:,1)));
% 
%                 data(idx,:) = bandpass(data(idx,:).',[0.01 0.1],1./0.72)';
%                 data = zscore(data,[],2);
% 
% 
%                 T = size(data,2);
%                 TR = 0.72;
% 
%                 % h   = spm_hrf(TR);
%                 % H   = fft(h, T);
%                 % lam = 0.2;
%                 % W   = conj(H)./(abs(H).^2+lam);
%                 % data(idx,:) = real(ifft(fft(data(idx,:)').*W))';
%                 % data = zscore(data,[],2);
% 
%                 TC_sub=[];
%                 for re = max(label):-1:1
%                     TC_sub(re,:) = mean(data(label==re,:),'omitnan');
%                 end
%                 for re = 19:-1:1
%                     TC_sub(max(label)+re,:) = mean(data(fMRI.brainstructure==re+2,:),'omitnan');
%                 end
%                 TC{sub} = TC_sub;
%             end
%         end
%         SubjectList(cellfun(@isempty,TC))=[];
%         TC(cellfun(@isempty,TC))=[];
% 
%         save_path = 'results/HCP-YA_MMP360+sub19/';
%         if exist(save_path,'dir'); mkdir(save_path); end
%         save([save_path Project '_' Experiment '_TC_MMP360+sub19_filt.mat'],'TC','-v7.3');
%         save([save_path Project '_' Experiment '_subjectList.mat'],'SubjectList','-v7.3');
%     end
% end

%%
clear;
addpath(genpath('functions'))

label = ft_read_cifti('data/templates/MMP_mpmLR32k.dlabel.nii');
label = label.indexmax;

Project = 'HCP-YA';

rawData_path = '/public/mig_old_storage/home1/ISTBI_data/HCP/HCP_3T_Rest_Denoised/Unzip/';
Condition = 'rfMRI';
Session = {'REST1','REST2'};

PE = {'LR','RL'};

for se = 1
    for pe = 1

        Experiment = [Condition '_' Session{se} '_' PE{pe}];

        File = dir(fullfile(rawData_path));
        SubjectList = cell(size(File));
        for m = 1:length(File)
            SubjectList{m}=File(m).name;
        end
        SubjectList(1:2)=[];

        SubjectList = SubjectList(1:100);

        TC = cell(size(SubjectList));

        for sub = length(SubjectList):-1:1
            disp([Session{se} ' sub = ' num2str(sub)]);
            cifti_file = [rawData_path SubjectList{sub} '/MNINonLinear/Results/' Experiment '/' Experiment '_Atlas_hp2000_clean.dtseries.nii'];
            if exist(cifti_file,'file')
                try
                    fMRI = ft_read_cifti(cifti_file);
                catch
                    continue
                end
                data = fMRI.dtseries;
                idx = find(~isnan(data(:,1)));

                data(idx,:) = bandpass(data(idx,:).',[0.01 0.1],1./0.72)';
                data = zscore(data,[],2);

                
                T = size(data,2);
                TR = 0.72;

                TC_sub=[];
                for re = max(label):-1:1
                    TC_sub(re,:) = mean(data(label==re,:),'omitnan');
                end
                for re = 19:-1:1
                    TC_sub(max(label)+re,:) = mean(data(fMRI.brainstructure==re+2,:),'omitnan');
                end
                TC{sub} = TC_sub;
            end
        end
        SubjectList(cellfun(@isempty,TC))=[];
        TC(cellfun(@isempty,TC))=[];

        save_path = 'results/HCP-YA_MMP360+sub19/';
        if exist(save_path,'dir'); mkdir(save_path); end
        save([save_path Project '_' Experiment '_TC_MMP360+sub19_.mat'],'TC','-v7.3');
        save([save_path Project '_' Experiment '_subjectList.mat'],'SubjectList','-v7.3');
    end
end