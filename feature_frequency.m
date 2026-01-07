function feature = feature_frequency(absHarmo,phaseUnwrapp,realHarmo,imagHarmo,maxHarmoNum,mode)
%UNTITLED 此处显示有关此函数的摘要
%   此处显示详细说明
    if mode == 1
        harmoLen = length(absHarmo);
        zeroPad = zeros(1,maxHarmoNum-harmoLen);
        if harmoLen > maxHarmoNum
            absHarmo = absHarmo(1:maxHarmoNum);
            phaseUnwrapp = phaseUnwrapp(1:maxHarmoNum);
            realHarmo = realHarmo(1:maxHarmoNum);
            imagHarmo = imagHarmo(1:maxHarmoNum);
        end
        feature = [absHarmo',zeroPad,phaseUnwrapp,zeroPad,realHarmo',zeroPad,imagHarmo',zeroPad];
    end
    if mode == 2
        harmoLen = length(absHarmo);
        featureArr1 = [];
        featureArr2 = [];
        for i = 1:harmoLen            
            featureArr1 = [featureArr1 absHarmo(i) phaseUnwrapp(i)];
            featureArr2 = [featureArr2 realHarmo(i) imagHarmo(i)];
        end
        zeroPad = zeros(1,maxHarmoNum-harmoLen)*2;
        feature = [featureArr1,zeroPad,featureArr2,zeroPad];
    end
    if mode == 3
        harmoLen = length(absHarmo);
        zeroPad = zeros(1,maxHarmoNum-harmoLen);
        feature = [phaseUnwrapp,zeroPad];
    end
end

