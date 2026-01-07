function [dirSensorData] = SelectFilesByMatchStr(matchString,dirSensorData)
%UNTITLED 此处显示有关此函数的摘要
%   此处显示详细说明
i_cnt = 0;
lenMatch = length(matchString);
for i = 1:length(dirSensorData)
    i = i - i_cnt;
    name_temp = dirSensorData(i).name;
    % ********************************** %
    dateCorrect = regexp(name_temp,matchString);
    % ********************************** %
    if isempty(dateCorrect) 
        i_cnt = i_cnt + 1;
        dirSensorData(i) = [];
    else
        if dirSensorData(i).bytes < 50   %小于50byte的文件通常不是目标文件
            i_cnt = i_cnt + 1;
            dirSensorData(i) = [];
        else        
            dirSensorData(i).volume = str2num(name_temp(1:end-lenMatch));  %将最前面的数字作为volume
        end
    end
end

end

