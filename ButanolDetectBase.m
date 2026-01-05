clear all;
close all;
clc;

currentFolder = pwd;
addpath(genpath(currentFolder));

con_set = [0, 2, 5, 10, 20, 45, 80, 160, 240, 320,360,400];
freq_set = [0.002, 0.005, 0.01, 0.02, 0.04];
sensor_set = ["TGS2600","TGS2618","TGS2620","TGS822"];


aucArr = zeros(2,6);

scene = {[69:79,103:113],[2:7],[69:136],[1:34],[35:68],[1:68]};   %所有浓度,[69:102],[103:136],[1:34],[35:68],

existSum = 0;
noneSum = 0;
labelIdenti = [-1 1];

legendName = {'f-Re','f-Im','f-Mag','f-Ph','f-UPh','h-UPh'};
legLen = length(legendName);
linArr = {'black','#D95319','green','cyan','blue','red','magenta','#EDB120','#77AC30','#0072BD','#7E2F8E'};


f1 = figure;
f2 = figure;
f3 = figure;
existArr = [];
figCnt = 0;

subdirArr = {'./four_scenes_mat/wavelet','./four_scenes_mat/fft_wrap_phase_butanol','./four_scenes_mat/fft_wrap_phase_butanol',...
    './four_scenes_mat/harmonic_wrap_phase_butanol','./four_scenes_mat/harmonic_detect_butanol'};

bestCmdArr = {['-t 2 -h 0 -c 0.1'],['-t 2 -h 0 -c 10']};    % SVM 

repeatNum = 10;
allRptAuc = zeros(16,repeatNum);  
allRptF1 = zeros(16,repeatNum);
allRptPrecision = zeros(16,repeatNum);
allRptRecall =  zeros(16,repeatNum);
allRptAcc = zeros(16,repeatNum);
precisionArr = [];
recallArr = [];
F1Arr = [];
accCalArr = [];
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
        if subdirInd == 3 && sceneInd < 3
            continue
        end
        if subdirInd == 4 && sceneInd < 3
           continue 
        end
        if subdirInd == 5 && sceneInd < 5
           continue 
        end        
        
        sceCnt = sceCnt + 1;
        aucConArr = [];
        conArr = [];
        for repeatInd = 1:repeatNum
            for  conInd = 2:2  %小浓度
        %% 每一个类，都来区分训练集和测试集
                trainData = [];
                trainLabel = [];
                testData = [];
                testLabel = [];
                trainPosiLen = 0;
                trainNegaLen = 0;
                testLenArr = [];
               for labelInd = 1:2
                    if labelIdenti(labelInd) == -1 
                        index_c = ismember(cons,con_set(1:end));   
                    else
                        index_c = ismember(cons,con_set(conInd:end));   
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
                %% 各种归一化方法
%                 minTrain = min(min(train_data_sel));
%                 maxTrain = max(max(train_data_sel));
%                 meanTrain = mean(train_data_sel,'all');
%                 train_data = (train_data_sel - meanTrain) ./ (maxTrain - minTrain);
%                 test_data = (test_data_sel - meanTrain) ./ (maxTrain - minTrain);
                
                %L2Norm = sqrt(sum(train_data_nonorm.^2,2));
                %train_data = train_data_nonorm ./ L2Norm;
                %[train_data,meanTrain,stdTrain] = NormalizeSample(train_data_nonorm);                
                %train_data = [trainDataTmp(:,1:7) trainDataTmp(:,35:41)];
                                              
                %L2NormTest = sqrt(sum(test_data_nonorm.^2,2));
                %test_data = test_data_nonorm./L2NormTest;
                %[test_data,meanTest,stdTest] = NormalizeSample(test_data_nonorm);
                %test_data = (test_data_nonorm - meanTrain) ./ stdTrain;
                %test_data = [testDataTmp(:,1:7) testDataTmp(:,35:41)];

                %%  模型训练、测试
                if sceCnt == 2 || sceCnt == 3 || sceCnt == 4
                    cmd = bestCmdArr{1};
                else
                    cmd = bestCmdArr{2};
                end
                %cmd = ['-t 2 -h 0 -c 0.1'];
                model = svmtrain(train_weight,trainLabel,train_data,cmd);                
                [predicted_label,accuracy, prob_estimates] = svmpredict(testLabel,test_data,model);
                acc = accuracy(1);

                [auc,stack_x,stack_y] = plotroc(testLabel,test_data,model);
                numExpected = length(find(testLabel==1));

                aucConArr = [aucConArr auc];
                conArr = [conArr con_set(conInd)];
                allRptAuc(sceCnt,repeatInd) = auc;
                
                tp = sum((predicted_label == 1) & (testLabel == 1));
                fp = sum((predicted_label == 1) & (testLabel == -1));
                fn = sum((predicted_label == -1) & (testLabel == 1));
                tn = sum((predicted_label == -1) & (testLabel == -1));

                precision = tp / (tp + fp);
                recall = tp / (tp + fn);
                F1 = (2 * precision * recall) / (precision + recall);
                accCal = (tp+tn) / (tp + fp + fn + tn);
                
                allRptF1(sceCnt,repeatInd) = F1;        
                allRptPrecision(sceCnt,repeatInd) = precision;
                allRptRecall(sceCnt,repeatInd) =  recall;
                allRptAcc(sceCnt,repeatInd) = acc;
                
            end            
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