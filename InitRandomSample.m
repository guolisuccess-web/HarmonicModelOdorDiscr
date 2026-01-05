function [trainData,testData] = InitRandomSample(initSeed,data,testPercent)
%同一个label, 把输入数据分成训练数据和测试数据
    dataLen = length(data);
    allSerial = (linspace(1,dataLen,dataLen))';
    testRatio = floor(testPercent * dataLen);
    s = RandStream('mlfg6331_64','Seed',initSeed); 
    testSerial = randsample(s,dataLen,testRatio);
    trainSerial = setdiff(allSerial,testSerial);
    
    testData = data(testSerial);
    trainData = data(trainSerial);
end

