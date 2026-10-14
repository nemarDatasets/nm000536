function X = ageCategory(data)
% This function takes age data and categorizes it based on three groups
% Group 1: 1-20
% Group 2: 21-40
% Group 3: 41-60

for i = 1:length(data)
    x = data(i,1);
    if 0 < x  && x<= 20
        data(i,1) = 1;
    end
    if 20 < x && x<= 40
        data(i,1) = 2;
    end
    if 40 < x && x<= 60
        data(i,1) = 3;
    end
end
X = data;