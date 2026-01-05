clear all;
close all;
clc;

currentFolder = pwd;
addpath(genpath(currentFolder));

class_set = ["ethanol","butanol", "hexanol", "ethyl acetate","butyl acetate","ethyl caproate"];
classShort = ["EtOH","BuOH", "HeOH", "ETAC","BUAC","ETCA","Base"];
con_set = [0, 2, 4, 6, 8, 10, 20, 30, 40, 45, 50, 60, 70, 80, 90, 100, 160, 240, 320];
freq_set = [0.002, 0.005, 0.01, 0.02, 0.04];
sensor_set = ["TGS2600","TGS2618","TGS2620","TGS822"];
scene = {[1:20],[69:79,103:113],[2:7],[1:68]}; 
titleName = {'FFT - Real+Imag','FFT - Unwrapped Phase','Harmonic - Real+Imag','Harmonic - Unwrapped Phase',};

acc = zeros(4,5);
auc = zeros(4,5);

subdirArr = {'./confusion_mat/wavelet','./confusion_mat/fft','./confusion_mat/fft','./confusion_mat/harmonic'};
bestCmdArr = {['-t 2 -h 0 -c 0.1'],['-t 2 -h 0 -c 10']};

existSum = 0;
noneSum = 0;
figCnt = 0;
existArr = [];
ACCMat = zeros(2,10);
sceCnt = 0;

for subdirInd = 1:length(subdirArr)
    subdir = subdirArr{subdirInd};
    load([subdir,'/freq.mat'], "freq");
    load([subdir,'/cons.mat'], "cons");
    load([subdir,'/sensors.mat'],"sensors");
    load([subdir,'/features.mat'],"features");
    load([subdir,'/labels.mat'],"labels");    
    load([subdir,'/dataSeg.mat'],"dataSeg");
%% 每一个类，都来区分训练集和测试集
    sceCnt = sceCnt + 1;
    j = 1;
    sensorInd = 2;
    for  repeatInd = 1:1
        trainData = [];
        trainLabel = [];
        testData = [];
        testLabel = [];
        testLenArr = [];
        for labelInd = 1:7
            index_f = freq==freq_set(j);
            index_s = sensors==sensorInd;
            index_l = labels==labelInd;
            index_seg = ismember(dataSeg,[1:7,8,10,12,14,16,18,20,22,24,26,28]); 

            indexExist = index_f & index_l & index_s & index_seg;
            conExist = cons(indexExist);
            existNum = sum(indexExist);
            existArr = [existArr existNum];
            existSum = existSum + existNum;

            featureExist = features(indexExist); 
            [trainExistCell,testExistCell] =  InitRandomSample(repeatInd,featureExist,0.3);
            trainExist = cell2mat(trainExistCell);
            testExist = cell2mat(testExistCell);

            trainData = [trainData;trainExist];            
            trainExistLen = size(trainExist,1);
            trainExistLabel = labelInd * ones(trainExistLen,1);
            trainLabel = [trainLabel;trainExistLabel];

            testData = [testData;testExist];
            testExistLen = size(testExist,1);
            testExistLabel = labelInd * ones(testExistLen,1);
            testLabel = [testLabel;testExistLabel];
            testLenArr = [testLenArr testExistLen];
        end
    %%
        if subdirInd == 4
           trainDataTmp = trainData;
           trainDataTmp(:,1:34) = log10(trainData(:,1:34)+realmin('double'));                
           train_data = trainDataTmp(:,scene{subdirInd});  

           testDataTmp = testData;
           testDataTmp(:,1:34) = log10(testData(:,1:34)+realmin('double'));
           test_data = testDataTmp(:,scene{subdirInd}); 
       else
           train_data = trainData(:,scene{subdirInd});
           test_data = testData(:,scene{subdirInd}); 
        end

        if subdirInd == 2 || subdirInd == 3
            cmd = bestCmdArr{1};
        else
            cmd = bestCmdArr{2};
        end

        train_weight = ones(length(trainLabel),1);
        model = svmtrain(train_weight,trainLabel,train_data,cmd);
        [predicted_label,accuracy, prob_estimates] = svmpredict(testLabel,test_data,model);
        ACCMat(sceCnt,repeatInd) = accuracy(1);

        xbins = [1,2,3,4,5,6,7];
        numClasses = length(xbins);
        confusionMat = [];
        histLen = 0;
        for classId = 1:length(xbins)
            classCntArr = hist(predicted_label(histLen+1:histLen+testLenArr(classId)),xbins); 
            classPercent = classCntArr./testLenArr(classId);
            confusionMat = [confusionMat classPercent'];
            histLen = histLen + testLenArr(classId);
        end

        figCnt = figCnt + 1;
        figure;
        imagesc(confusionMat,'AlphaData',1);
        %title(titleName{figCnt});
        xlabel('True Class');
        ylabel('Predicted Class');
        caxis([0 1]);
        colorbar;
        xticks(1:numClasses);
        yticks(1:numClasses);
        xticklabels(classShort);
        yticklabels(classShort);        
        set(gca,'Fontname','Times New Roman','fontsize',24)
        
        [row, col] = size(confusionMat);
        for i = 1:row
            if confusionMat(i, i) > 0.7
                text(i, i, sprintf('%.2f', confusionMat(i, i)), 'Color', 'black', 'HorizontalAlignment', 'center', 'FontSize', 17);
            else
                text(i, i, sprintf('%.2f', confusionMat(i, i)), 'Color', 'white', 'HorizontalAlignment', 'center', 'FontSize', 17);
            end
        end
    end
        
    freq = [];
    cons = [];
    sensors = [];
    features = [];
    labels = [];
end

aveAcc = mean(ACCMat,2);
stdAcc = std(ACCMat,0,2);