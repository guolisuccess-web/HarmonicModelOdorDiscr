clc;
close all;
clear all;

gasNameEng = {'Ethanol','Butanol','Hexanol','Ethyl acetate','Butyl acetate','Ethyl caproate'};
testIdName = {'expri1st','expri2nd','expri3rd','expri4th','expri5th','expri6th'};
commonDirName = '.\RawDataOdorDiscr\GitDataHarmonicModel\MultiSensorFreq';

linArr = ["-k","-b","-m","-r","-g","-c","--k","--b","--m","--r","--g","--c","k-+","b:","m:","r:","g:","c:","k:","b-+","m-+","r-+","g-+","c-+","k-x","b-x","g-x","c-x","m-x","r-x","-.k","-.b","-.g","-.c","-.m","-.r"];
sensorType = {'TGS822-1','TGS822-2','TGS822-3','TGS2600-1','TGS2600-2','TGS2600-3','TGS2600-4','TGS2618-1','TGS2618-2','TGS2618-3','TGS2618-4','TGS2620-1','TGS2620-2','TGS2620-3','TGS2620-4'};
diffFreq = {'ul_sin25.txt','ul_sin50.txt','ul_sin100.txt','ul_sin200.txt','ul_sin500.txt'};
periodSeries = [25,50,100,200,500];
freqSeries = {'0.04Hz','0.02Hz','0.01Hz','0.005Hz','0.002Hz','0Hz'};
temSeries = {'2V5V','3V5V','4V5V','4.5V5V'};
bestHarmoNumMat = [8,8,8,7,7,7,7,10,10,10,10,7,7,7,7;
                    8,8,8,7,7,7,7,11,11,11,11,7,7,7,7;
                    15,15,15,10,10,10,10,15,15,15,15,10,10,10,10;
                    19,19,19,15,15,15,15,16,16,16,16,15,15,15,15;
                    22,22,22,28,28,28,28,33,33,33,33,33,33,33,33];
maxHarmoNum = max(bestHarmoNumMat(5,:))+1;

f1 = figure
oriSigFig = 1;
waveletSig = 1;
harmonicSig = 1;
fftSig = 0;

FsOri = 244;
Ts = 1/FsOri;
R0 = 510; %千欧
RL = 22;  %千欧

beginVOC = 1;
endVOC = 36;
for VOCInd = beginVOC:endVOC  
    gasNum = length(gasNameEng);
    gasId = mod(VOCInd,gasNum);
    if mod(VOCInd,gasNum) == 0
        gasId = gasNum;        
    end
    testId = ceil(VOCInd/gasNum);
    dirName = [commonDirName,'\',testIdName{testId},'\',gasNameEng{gasId}];

    dirSensorDataVOC = dir(dirName);
    dirSensorDataVOC(1:2) = [];
    targetGasEng = gasNameEng{gasId};
    
    freqArr = [];
    
    for freqInd = 1:5  %1:length(diffFreq)-1   
        matchString = diffFreq{freqInd}; 
        period = periodSeries(freqInd);       
        skipPeriod = 100; %跳过100s, 0.25 * period
        sinFreq = 1/period;
        freqArr = [freqArr sinFreq];

        dirSensorData = SelectFilesByRegExp(matchString, dirSensorDataVOC);  %不同浓度
        FileNum = length(dirSensorData);
        if FileNum == 0
            continue
        end

        skipPoints = skipPeriod*FsOri;
        targetSensor = [2,3,4,5,6,7,8,9,10,11,12,13,14,15,16]; 
        
        for sensorInd = 1:length(targetSensor)
            volumeArr = [];
            volumeStrArr = { };
            minHarmoIndArr = [];

            for i = 1:FileNum   %不同浓度
                bestHarmoNum = bestHarmoNumMat(freqInd,targetSensor(sensorInd)-1); 
            
                    filename = [dirSensorData(i).folder '\' dirSensorData(i).name];
                    data_mix = read_smell_data(filename);
                    concen = dirSensorData(i).volume/1.2;
                    volumeArr = [volumeArr concen];
                    volumeStrArr = [volumeStrArr;num2str(concen)];

                    input = data_mix(skipPoints:end,1);
                    [minInput,index] = min(input(1:period*FsOri));  %相位从最小值开始

                    dataCut = data_mix(skipPoints+index(1):end,:);  %相位都从0开始记录，把前几个周期的不稳定剔除                       
                    output1Vol = dataCut(2:end,targetSensor(sensorInd)); 
                    output1Res = 2 * output1Vol * R0 * RL ./ (5*R0 - output1Vol * RL - 2 * output1Vol * R0);  %电阻值
                    output1Conduct = 1./output1Res;  %电导率

                    downSampleRate = 122;
                    output1 = decimate(output1Conduct,downSampleRate);  

                    datalen = length(output1);
                    Fs = FsOri/downSampleRate;
                    time = linspace(0,datalen/Fs,datalen);                         
%% Raw signal
                    if oriSigFig == 1
                        figure(f1)
                        plot(time,output1,linArr(i),'DisplayName',num2str(concen),'LineWidth',1)  
                        xlabel('Time(s)')
                        ylabel('Conductance(mS)')  
                        title('The original output signal')  
                        title(targetGasEng)                        
                        hold on  
                        legend
                        set(gca,'Fontname','Times New Roman','fontsize',24)                                         
                    end                    
             %% Feature extraction
                if harmonicSig == 1
                    [ZaEstOutBest,aEstBestTwoSide] = HarmoCoef_LS(output1,datalen,bestHarmoNum,sinFreq,Fs);
                    aEstBest = aEstBestTwoSide(bestHarmoNum+1:end);
                    magHarmo = zeros(length(aEstBest),1);
                    harmoSeries = (0:length(aEstBest)-1)*sinFreq;  %*sinFreq

                    fit = goodnessOfFit(ZaEstOutBest,output1,'NRMSE');
					magHarmo(1) = aEstBest(1);
					magHarmo(2:end) = aEstBest(2:end)*2;              
					
					realHarmo = real(magHarmo);
					imagHarmo = imag(magHarmo);               
					absHarmo = abs(magHarmo);
					phase = (angle(magHarmo))';            
					phaseUnwrapp = phaseUnwrapping_sin500(phase);
					
					featureFre = feature_frequency(absHarmo,phaseUnwrapp,realHarmo,imagHarmo,maxHarmoNum,1); %提取频域特征有两种方式
					mkdir('feature\Dataset-I\feature_harmonic')
                    resultSaveName = ['.\feature\Dataset-I\feature_harmonic\',targetGasEng,'-',sensorType{sensorInd},'-',num2str(testId),'-',num2str(concen),'-',num2str(sinFreq),'Hz.mat'];
                    save(resultSaveName,'featureFre')   
                end
             
                if fftSig == 1
                    fftOri = fft(output1)/datalen;   
                    unitfFreq = Fs/datalen;
                    halflen = datalen/2;

                    [maxFft,maxInd] = max(abs(fftOri(2:halflen)));
                    fundaFreq = unitfFreq * maxInd;
                    freqArr = [maxInd+1];
                    for freqIndex = 2:bestHarmoNum
                        freqArr = [freqArr freqIndex*maxInd+1];
                    end
                    freqArr = [1 freqArr];
                    fftAbs = abs(fftOri(freqArr));
                    fftPhase = angle(fftOri(freqArr));
                    fftReal = real(fftOri(freqArr));
                    fftImag = imag(fftOri(freqArr));                
                    fftPhaseUnwrapp = phaseUnwrapping_sin500(fftPhase');
                    maxFftHarmoNum = maxHarmoNum;                                    

                    fftPhase = fftPhase';
                    featureFre = feature_frequency(fftAbs,fftPhaseUnwrapp,fftReal,fftImag,maxFftHarmoNum,1); %提取频域特征有两种方式
                    mkdir('feature\Dataset-I\feature_fft')
                    resultSaveName = ['.\feature\Dataset-I\feature_fft\',targetGasEng,'-',sensorType{sensorInd},'-',num2str(testId),'-',num2str(concen),'-',num2str(sinFreq),'Hz.mat'];
                    save(resultSaveName,'featureFre') 
                end
                
                if waveletSig == 1
                    level = 7; 
                    wavebase = 'db2'; 
                    [cDwt, lDwt] = wavedec(output1, level, wavebase);
                    [apLevel] = appcoef(cDwt,lDwt,wavebase,level);   %approximation coefficients
                    maxDwtLen = 20;
                    zeroPad = zeros(1,maxDwtLen-length(apLevel));
                    
                    featureFre = [apLevel' zeroPad]; 
                    mkdir('feature\Dataset-I\feature_wavelet')
                    resultSaveName = ['.\feature\Dataset-I\feature_wavelet\',targetGasEng,'-',sensorType{sensorInd},'-',num2str(testId),'-',num2str(concen),'-',num2str(sinFreq),'Hz.mat'];
                    save(resultSaveName,'featureFre')   
                end
            end             
        end
   end   
end
