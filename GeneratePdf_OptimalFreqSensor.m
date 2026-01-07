clear all;
close all;
clc;

currentFolder = pwd;
addpath(genpath(currentFolder));

freq_set = [0.002, 0.005, 0.01, 0.02, 0.04];
sensor_set = ["TGS2600","TGS2618","TGS2620","TGS822"];

acc = zeros(4,5);
auc = zeros(4,5);
ap = zeros(4,5);
aucMat = [];
aucArr = zeros(2,6);
apMat = [];
accScenario1 = [];

existSum = 0;
noneSum = 0;
labelIdenti = [-1 1];

existArr = [];
figCnt = 0;
comDir = './generate_pdf_mat';  %harmonic_detect_6VOC, fft_detect_6VOC,fft_wrap_detect_6VOC
dirComm = dir(comDir);
dirComm(1:2) = [];
sceCnt = 0;
normFlag = 0;
targetFeat = {'fft_wrap','fft_wrap','wavelet','harmonic'};   %
scene = {[1:9],[69:79,103:113],[2:7],[1:68]};  %[1:68],

bestCmdArr = {['-t 2 -h 0 -c 0.1'],['-t 2 -h 0 -c 10']};
allRptAuc = zeros(30,10); 

for i = 1:length(targetFeat)
    subdir = [comDir,'/',targetFeat{i},'/butanol']; % each of 6 VOCs can be detected
    load([subdir,'/freq.mat'], "freq");
    load([subdir,'/cons.mat'], "cons");
    load([subdir,'/sensors.mat'],"sensors");
    load([subdir,'/features.mat'],"features");
    load([subdir,'/labels.mat'],"labels");
    load([subdir,'/dataSeg.mat'],"dataSeg");

    for j=1:1  % 0.002 Hz
        for sensorInd=2:2  % TGS2618
            sceCnt = sceCnt + 1;
            for  repeatInd = 1:1 %0
        %% 每一个类，都来区分训练集和测试集
            trainData = [];
            trainLabel = [];
            testData = [];
            testLabel = [];
            trainPosiLen = 0;
            trainNegaLen = 0;
            testLenArr = [];
            for labelInd = 1:2
                index_f = freq==freq_set(j);
                index_s = sensors==sensorInd;
                index_l = labels==labelIdenti(labelInd);
                index_seg = ismember(dataSeg,[1:7,8,10,12,14,16,18,20,22,24,26,28]);  

                indexExist = index_l & index_s & index_f & index_seg;
                existNum = sum(indexExist);
                existSum = existSum + existNum;
                existArr = [existArr existNum];

                conExist = cons(indexExist);
                labelExist = labels(indexExist);
                freqExist = freq(indexExist);
                sensorExist = sensors(indexExist);
                featureExist = features(indexExist); 
                [trainExistCell,testExistCell] = InitRandomSample(repeatInd,featureExist,0.3);
                trainExist = cell2mat(trainExistCell);
                testExist = cell2mat(testExistCell);

                trainData = [trainData;trainExist];            
                trainExistLen = size(trainExist,1);
                trainExistLabel = labelIdenti(labelInd) * ones(trainExistLen,1);
                trainLabel = [trainLabel;trainExistLabel];
                if labelIdenti(labelInd) == 1
                    trainPosiLen = trainExistLen;
                else
                    trainNegaLen = trainExistLen;
                end

                testData = [testData;testExist];
                testExistLen = size(testExist,1);
                testLenArr = [testLenArr testExistLen];
                testExistLabel = labelIdenti(labelInd) * ones(testExistLen,1);
                testLabel = [testLabel;testExistLabel];
            end
        %% 权重文件                
            train_weight = ones(length(trainLabel),1);
            for trainInd = (trainNegaLen+1):(trainNegaLen+trainPosiLen)
                train_weight(trainInd) = round(trainNegaLen/trainPosiLen);
            end
        %% 模型训练 
           if i == 4
               trainDataTmp = trainData;
               trainDataTmp(:,1:34) = log10(trainData(:,1:34)+realmin('double'));                
               train_data = trainDataTmp(:,scene{i});  

               testDataTmp = testData;
               testDataTmp(:,1:34) = log10(testData(:,1:34)+realmin('double'));
               test_data = testDataTmp(:,scene{i}); 
           else
               train_data = trainData(:,scene{i});
               test_data = testData(:,scene{i}); 
           end

            if i == 1 || i == 2
                cmd = bestCmdArr{1};
            else
                cmd = bestCmdArr{2};
            end

            model = svmtrain(train_weight,trainLabel,train_data,cmd);
            [predicted_label,accuracy, prob_estimates] = svmpredict(testLabel,test_data,model);
            acc(sensorInd,j) = accuracy(1);

            [auc(sensorInd,j),stack_x,stack_y] = plotroc(testLabel,test_data,model);
            numExpected = length(find(testLabel==1));                
            allRptAuc(sceCnt,repeatInd) = auc(sensorInd,j);
          %% 画图 
        %    没有物质为蓝色，有物质为橙色
            figure
            [f,xi] = ksdensity(prob_estimates(1:length(testLabel)-numExpected));                
            plot(xi,f,'LineWidth',2)
            hold on
            [f1,xi1] = ksdensity(prob_estimates(length(testLabel)-numExpected+1:length(testLabel))); 
            plot(xi1,f1,'LineWidth',2)
            xlabel('s')
            ylabel('PDF')
            set(gca,'Fontname','Times New Roman','fontsize',20)
            legend('negative','positive')
            %ylim([0,16000])
            end  
        end
    end
    accScenario1 = [accScenario1 acc(1,1)];
    apMat = [apMat;ap];
    aucMat = [aucMat;auc];

    freq = [];
    cons = [];
    sensors = [];
    features = [];
    labels = [];
    sensor_seq = [];
end

aveAuc = mean(allRptAuc,2);
stdAuc = std(allRptAuc,0,2);