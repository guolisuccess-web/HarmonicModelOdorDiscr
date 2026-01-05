clear all;
close all;
clc;

currentFolder = pwd;
addpath(genpath(currentFolder));

class_set = ["ethanol","butanol","hexanol","ethyl acetate","butyl acetate","ethyl caproate"];
con_set = [0, 2, 5, 10, 20, 45, 80, 160, 240, 320];  % concentration
freq_set = [0.002, 0.005, 0.01, 0.02, 0.04];   % Frequency
sensor_set = ["TGS2600","TGS2618","TGS2620","TGS822"];  %sensor type
sensor_seq_set = ["1","2","3","4"];

data_folder = '.\feature\Dataset-I\feature_harmonic';  % 

data_dir = dir(data_folder);
data_dir(1:2) = [];
lenArr = [];
num_samples = length(data_dir);

for classId = 2:2  %,butanol, if classId = 1:length(class_set),each VOC is the positive sample in turn  
    labels = zeros(num_samples,1);
    labels_seg = cell(num_samples,1);
    features = cell(num_samples,1);
    cons = zeros(num_samples,1);
    freq = zeros(num_samples,1);
    sensors = zeros(num_samples,1);
    sensor_seq = zeros(num_samples,1);
    dataSeg = zeros(num_samples,1);
    for i = 1:num_samples
        filename = data_dir(i).name;
        tmp = strsplit(filename,'-');
        VOC_tmp = tmp{1};       
        concen_tmp = tmp{5};

        path_read = [data_dir(i).folder, '\',filename];
        feature_tmp = load(path_read);

        features{i} = feature_tmp.featureFre;
        lenArr = [lenArr length(features{i})];

        if strcmpi(VOC_tmp,class_set(classId))
            labels(i) = 1;
        else
            labels(i) = -1;
        end 

        if strcmpi(concen_tmp,num2str(con_set(1)))  % 为harmonic paper加的
            labels(i) = -1;
        end        

        sensor_tmp = tmp{2};
        for j = 1:4
            if strcmpi(sensor_tmp,sensor_set(j))
                sensors(i) = j;
            end
        end

        sensor_seq_tmp = tmp{3};
        for k = 1:4
            if strcmpi(sensor_seq_tmp,sensor_seq_set(k))
                sensor_seq(i) = k;
            end
        end

        cons(i) = str2num(concen_tmp);
        dataSeg(i) = str2num(tmp{4});

        freq_tmp = strsplit(tmp{6},'H');
        freq(i) = str2num(freq_tmp{1});    
        labels_seg{i} = labels(i)*ones(size(feature_tmp.featureFre,1),1);
    end

    mkdir('four_scenes_mat/harmonic_detect_butanol')
    subdir = 'four_scenes_mat/harmonic_detect_butanol';
    save(['./',subdir,'/freq.mat'], "freq");
    save(['./',subdir,'/cons.mat'], "cons");
    save(['./',subdir,'/sensors.mat'],"sensors");
    save(['./',subdir,'/features.mat'],"features");
    save(['./',subdir,'/label_seg.mat'], "labels_seg");
    save(['./',subdir,'/labels.mat'],"labels");
    save(['./',subdir,'/sensor_seq.mat'],"sensor_seq");
end