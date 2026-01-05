clear all;
close all;
clc;

currentFolder = pwd;
addpath(genpath(currentFolder));

con_set = [0, 2, 5, 10, 20, 45, 80, 160, 240, 320,360,400];
freq_set = [0.002, 0.005, 0.01, 0.02, 0.04];
sensor_set = ["TGS2600","TGS2618","TGS2620","TGS822"];


aucArr = zeros(2,6);

scene = {[69:79,103:113],[2:7],[1:68]};   %所有浓度
existSum = 0;
noneSum = 0;
labelIdenti = [-1 1];

legendName = {'F--Re+Im','F--Mag','F--Ph','H--Re+Im','H--Mag','H--Ph','F--UPh','H--UPh'};
legLen = length(legendName);
linArr = {'black','#D95319','green','cyan','blue','red','magenta','#EDB120','#77AC30','#0072BD','#7E2F8E'};


f1 = figure;
f2 = figure;
f3 = figure;
existArr = [];
figCnt = 0;

subdirArr = {'./four_scenes_mat/wavelet','./four_scenes_mat/fft_wrap_phase_butanol','./four_scenes_mat/harmonic_detect_butanol'};
bestCmdArr = {['-t 2 -h 0 -c 0.1'],['-t 2 -h 0 -c 10']};  % -g 1

allRptAuc = zeros(8,10);  %所有浓度
allRptF1 = zeros(8,10);
allRptPrecision = zeros(8,10);
allRptRecall =  zeros(8,10);
allRptAcc = zeros(8,10);
sceCnt = 0;
for subdirInd = 1:length(subdirArr)
    subdir = subdirArr{subdirInd};
    load([subdir,'/freq.mat'], "freq");
    load([subdir,'/cons.mat'], "cons");
    load([subdir,'/sensors.mat'],"sensors");
    load([subdir,'/features.mat'],"features");
    load([subdir,'/labels.mat'],"labels");
    for sceneInd = 1:length(scene) 
        if subdirInd == 1 &&  sceneInd > 1    
            continue
        end
        if subdirInd == 2 && sceneInd > 2
            continue
        end
        if subdirInd >= 3 && sceneInd < 3
            continue
        end        
        sceCnt = sceCnt + 1;
        for repeatInd = 1:10
        %% 每一个类，都来区分训练集和测试集
            trainData = [];
            trainLabel = [];
            testData = [];
            testLabel = [];
            trainPosiLen = 0;
            trainNegaLen = 0;
            testLenArr = [];
            beginCon = 2;  %8, 5, 2，浓度起始
            endCon = 4;  %10, 7, 4，浓度结束
           for labelInd = 1:2
                if labelIdenti(labelInd) == -1 
                    index_c = ismember(cons,con_set(1:end));   
                else
                    index_c = ismember(cons,con_set(beginCon:endCon));   
                end
                index_l = labels==labelIdenti(labelInd);

                indexExist = index_c & index_l;  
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
            if subdirInd == 1
                train_data = trainData;
                test_data = testData;
            elseif subdirInd == 2
                   train_data = trainData(:,scene{sceneInd});
                   test_data = testData(:,scene{sceneInd}); 
            else
                trainDataTmp = trainData;
                trainDataTmp(:,1:34) = log10(trainData(:,1:34)+realmin('double'));                
                train_data = trainDataTmp(:,scene{sceneInd});  

                testDataTmp = testData;
                testDataTmp(:,1:34) = log10(testData(:,1:34)+realmin('double'));
                test_data = testDataTmp(:,scene{sceneInd}); 
            end

            if sceCnt == 2 || sceCnt == 3
                cmd = bestCmdArr{1};
            else
                cmd = bestCmdArr{2};
            end
            model = svmtrain(train_weight,trainLabel,train_data,cmd);
            [predicted_label,accuracy, prob_estimates] = svmpredict(testLabel,test_data,model);
            acc = accuracy(1);

            [auc,stack_x,stack_y] = plotroc(testLabel,test_data,model);
            numExpected = length(find(testLabel==1));
            
            tp = sum((predicted_label == 1) & (testLabel == 1));
            fp = sum((predicted_label == 1) & (testLabel == -1));
            fn = sum((predicted_label == -1) & (testLabel == 1));
            tn = sum((predicted_label == -1) & (testLabel == -1));
            precision = tp / (tp + fp);
            recall = tp / (tp + fn);
            F1 = (2 * precision * recall) / (precision + recall);

            allRptAuc(sceCnt,repeatInd) = auc;  
            allRptF1(sceCnt,repeatInd) = F1;   
            allRptPrecision(sceCnt,repeatInd) = precision;
            allRptRecall(sceCnt,repeatInd) =  recall;
            allRptAcc(sceCnt,repeatInd) = acc;
            
        end
    end   
    freq = [];
    cons = [];
    sensors = [];
    features = []; 
end

aveAuc = mean(allRptAuc,2);
stdAuc = std(allRptAuc,0,2);
aveF1 = mean(allRptF1,2);
stdF1 = std(allRptF1,0,2);