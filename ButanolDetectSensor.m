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

legendName = {'Liu-DWT','Wozniak-Re+Im','Llobet-Mag','H-Mag+UPh'};
legLen = length(legendName);
linArr = {'#0072BD','#D95319','#A2142F','#77AC30','black','green','cyan','blue','red','magenta','#095319','#0072BD','#7E2F8E','#0DB120','#095319'};  

f1 = figure;
existArr = [];
figCnt = 0;
legenArr = [];
aveSenMat = [];
stdSenMat = [];
allSenRptMat = [];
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
        for sensorInd=1:4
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
                    index_s = sensors==sensorInd;
                    index_l = labels==labelIdenti(labelInd);

                    indexExist = index_l & index_s;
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
                
                aucRptArr = [aucRptArr auc];           
            end
                aucSenRptMat = [aucSenRptMat;aucRptArr];
                aveAuc = mean(aucRptArr);
                stdAuc = std(aucRptArr);
                aveSenAuc = [aveSenAuc aveAuc];
                stdSenAuc = [stdSenAuc stdAuc];                
        end
        
        allSenRptMat = [allSenRptMat;aucSenRptMat];
        aveSenMat = [aveSenMat;aveSenAuc];
        stdSenMat = [stdSenMat;stdSenAuc];
        figCnt = figCnt + 1;
        xArr = [1,2,3,4];
        figure(f1)
        h0 = errorbar(xArr,aveSenAuc,stdSenAuc,'o', 'MarkerSize', 5, 'MarkerFaceColor', linArr{figCnt}, 'MarkerEdgeColor', linArr{figCnt}, 'Color', linArr{figCnt}, 'LineStyle', '-','LineWidth',3);
        legenArr = [legenArr h0];
        xticks([1 2 3 4])
        xticklabels({'TGS2600','TGS2618','TGS2620','TGS822'})
        ylabel('AUC')
        xtickangle(45)        
        set(gca,'Fontname','Times New Roman','fontsize',24)
        ylim([0.7,1])
        hold on
    end
    freq = [];
    cons = [];
    sensors = [];
    features = [];
    labels = [];
    sensor_seq = [];
end

figure(f1)
legend(legenArr,legendName)
legend('Fontname','Times New Roman','fontsize',20,'NumColumns',2)

featNum = 4;
colorArr = {[0  0.4453  0.7383],[0.8500,0.3255,0.098],[0.6353,0.0784,0.1843],[0.4667,0.6745,0.1882]};
figure
for featInd = 0:3
    h1 = boxplot(allSenRptMat(featInd*featNum+1:featInd*featNum+4,:)','Colors',colorArr{featInd+1},'Widths',1.8,'Positions',[featInd*3+1:25:100]);    
    set(h1, 'LineWidth', 2);
    xticks([2 12 22 32])
    xticklabels({'TGS2600','TGS2618','TGS2620','TGS822'})
    ylabel('AUC')
    set(gca,'Fontname','Times New Roman','fontsize',24)
    hold on
    ylim([0.65,1])    
end
xticks([])
x_pos = [17,43,68]; % 虚线的 x 坐标位置
y_range = [0.65,1]; % 获取 y 轴范围
plot([x_pos(1), x_pos(1)], y_range, '--', 'Color', 'k');
plot([x_pos(2), x_pos(2)], y_range, '--', 'Color', 'k');
plot([x_pos(3), x_pos(3)], y_range, '--', 'Color', 'k');

