function [phaseUnwrapp] = phaseUnwrapping_sin500(phase)
%UNTITLED3 此处显示有关此函数的摘要
    allLen = length(phase);
    cnt = zeros(1,allLen);
    for j = 3:allLen
            if phase(j) - phase(j-1) >= pi
                cnt(j) = cnt(j-1) - 1;
            elseif abs(phase(j) - phase(j-1)) < pi
                cnt(j) = cnt(j-1);
            elseif phase(j) - phase(j-1) < (pi)
                cnt(j) = cnt(j-1) + 1;
            end
    end
    phaseUnwrapp = phase + 2 * pi * cnt;
end


