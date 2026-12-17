%% 1. Georgia: add world food prices (USD) to the World databank
% Input:  data/food_usd.csv  (World Bank Pink Sheet, Food index, USD, 2010 = 100, quarterly average, 2010Q1-2026Q3)
cd(fileparts(mfilename('fullpath')));
load('results/data.mat');                 

% 1. Read the file: a date column and a price column
t = readtable('data/food_usd.csv');
if ~isdatetime(t.date), t.date = datetime(t.date); end
disp(head(t, 3)); disp(tail(t, 3));      

% 2. Calendar dates -> IRIS quarters -> a time series
dates = qq(year(t.date), quarter(t.date));
food  = Series(dates, t.food_index_2010_100);


d.L_PFOOD = 100*log(food);


rngH = firstHist:lastHist;
figure('Name', 'World food prices');
subplot(1,2,1); plot(rngH, food(rngH), 'LineWidth', 2); grid on; title('Food prices, USD, 2010 = 100');
subplot(1,2,2); plot(rngH, d.L_PFOOD(rngH) - d.L_CPIW(rngH), 'LineWidth', 2); grid on; title('Real food price (USD price / US CPI), 100*log');

save('results/data_food.mat', 'd', 'firstHist', 'lastHist');