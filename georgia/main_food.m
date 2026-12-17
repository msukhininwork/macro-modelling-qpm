%% Role 2: the whole food chain in one go
% Run main_georgia.m first. Runs everything in order.
cd(fileparts(mfilename('fullpath')));
run('h01_food_data.m');
run('h02_model_food.m');
run('h03_forecast_food.m');
run('h04_irf_food.m');
