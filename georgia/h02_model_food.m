%% 2. Georgia model with the food block: two numbers, solve, steady state check
% Run main_georgia.m (g00-g05) and h01_food_data.m first
cd(fileparts(mfilename('fullpath')));
load('results/model.mat');                

m_food = Model.fromFile('models/ge_model_food.model', 'linear', true);


% c_food: Ukraine used 0.10. Scale it by the food share in the CPI basket.
c_food_ua = 0.10;     % Ukraine
share_ge  = 0.34;     % food and non alcoholic beverages in Georgian CPI: about 34%. Source: geostat.ge, Inflation Rate in Georgia, December 2025
share_ua  = 0.40;    
p_food = p;
p_food.ss_dl_rfood_tnd = 0;                             
p_food.c_food          = round(c_food_ua * share_ge / share_ua, 3);

m_food = assign(m_food, p_food);

% The shock standard deviations 
std_trend_food = 0.35;   % food trend moves slowly, like the other trends. 
m_food = assign(m_food, 'std_res_dl_gdp_tnd', 0.35, 'std_res_r_cb_ref_tnd', 0.35, 'std_res_dl_reer_tnd', 0.35, ...
                        'std_res_dl_rfood_tnd', std_trend_food);

m_food = solve(m_food);
m_food = sstate(m_food);
checkSteady(m_food);

% 3. Before vs after: the old steady state must not move, the new block must be consistent
s1 = get(m, 'sstateLevel'); s2 = get(m_food, 'sstateLevel');
list = {'dl_cpi', 'i_pol', 'r_cb_ref_tnd', 'dl_uah_usd', 'dl_reer_tnd', 'l_gdp_gap'};
disp(table(cellfun(@(v) s1.(v), list)', cellfun(@(v) s2.(v), list)', 'RowNames', list', 'VariableNames', {'Before', 'After'}));
fprintf('New block: dl_rfood_tnd = %.1f, dl_pfood = %.1f, l_rfood_gap = %.1f  (expected 0, %.0f, 0)\n', ...
    s2.dl_rfood_tnd, s2.dl_pfood, s2.l_rfood_gap, p.ss_dl_cpiw);
fprintf('c_food for Georgia = %.3f\n', p_food.c_food);

save('results/model_food.mat', 'm_food', 'p_food');
