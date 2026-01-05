clear all;
close all;
clc;

currentFolder = pwd;
addpath(genpath(currentFolder));

con_set = [0, 2, 5, 10, 20, 45, 80, 160, 240, 320];
freq_set = [0.002, 0.005, 0.01, 0.02, 0.04];
sensor_set = ["TGS2600","TGS2618","TGS2620","TGS822"];

scene = {[69:79,103:113],[2:7],[1:68]}; 
existSum = 0;
noneSum = 0;
labelIdenti = [-1 1];

%legendName = {'F-Re+Im','F-Mag','F-UPh','H-UPh'};
legendName = {'Liu-DWT','Wozniak-Re+Im','Llobet-Mag','H-Mag+UPh'};
legLen = length(legendName);
linArr = {'#0072BD','#D95319','#A2142F','#77AC30','black','green','cyan','blue','red','magenta','#095319','#0072BD','#7E2F8E','#0DB120','#015319','#0972BD'};  

f1 = figure;
existArr = [];
figCnt = 0;
legenArr = [];
aveSenMat = [];
stdSenMat = [];
allFreqRptMat = [];
sceCnt = 0;

bestCmdArr = {['-t 2 -h 0 -c 0.1'],['-t 2 -h 0 -c 10']};
subdirArr = {'./four_scenes_mat/wavelet','./four_scenes_mat/fft_wrap_phase_butanol','./four_scenes_mat/harmonic_detect_butanol'};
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
        
        sceCnt = sceCnt + 1;
        aveSenAuc = [];
        stdSenAuc = [];
        aucSenRptMat = [];
        for j=1:5
            aucRptArr = [];
            for  repeatInd = 1:10
            %% 每一个类，都来区分训练集和测试集
                trainData = [];
                trainLabel = [];
                testData = [];
                testLabel = [];
                trainPosiLen = 0;
                trainNegaLen = 0;
                testLenArr = [];
                for labelInd = 1:2
                    index_c = ismember(cons,con_set(1:end));   
                    index_f = freq==freq_set(j);
                    index_l = labels==labelIdenti(labelInd);

                    indexExist = index_l & index_f;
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
                
                aucRptArr = [aucRptArr auc];           
            end
                aucSenRptMat = [aucSenRptMat;aucRptArr];
                aveAuc = mean(aucRptArr);
                stdAuc = std(aucRptArr);
                aveSenAuc = [aveSenAuc aveAuc];
                stdSenAuc = [stdSenAuc stdAuc];                
        end
        allFreqRptMat = [allFreqRptMat;aucSenRptMat];
        aveSenMat = [aveSenMat;aveSenAuc];
        stdSenMat = [stdSenMat;stdSenAuc];
        figCnt = figCnt + 1;
%        xArr = [1,2,3,4,5];
        xArr = [0.002,0.005,0.01,0.02,0.04];
        figure(f1)
        h0 = errorbar(xArr,aveSenAuc,stdSenAuc,'o', 'MarkerSize', 5, 'MarkerFaceColor', linArr{figCnt}, 'MarkerEdgeColor', linArr{figCnt}, 'Color', linArr{figCnt}, 'LineStyle', '-','LineWidth',3);
        legenArr = [legenArr h0];
        xticks([0.002,0.005,0.01,0.02,0.04])
        xticklabels({'0.002','0.005','0.01','0.02','0.04'})
        ylabel('AUC')
%        xtickangle(45)        
        set(gca,'Fontname','Times New Roman','fontsize',20)
        ylim([0.7,1])
        set(gca, 'XScale', 'log');
        xlim([0.001, 0.1]);
        hold on
        
    end
    freq = [];
    cons = [];
    sensors = [];
    features = [];
    labels = [];
    sensor_seq = [];
end

%save('./matFile/allFreqRptMat_butanol.mat','allFreqRptMat')
figure(f1)
legend(legenArr,legendName)
legend('Fontname','Times New Roman','fontsize',20,'NumColumns',2)
%xticks([])
%set(gca, 'YTickLabel', [])
