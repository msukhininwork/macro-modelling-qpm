%% 5. What does a +10% world food price shock do in Georgia? 
cd(fileparts(mfilename('fullpath')));
load('results/model_food.mat');           % m_food, p_food
T = 1:20;

% The same 10% shock to the real food price gap, c_food as set in h02 and with double pass-through
p2 = p_food; p2.c_food = 2*p_food.c_food;
m2 = sstate(solve(assign(m_food, p2)));

d0 = zerodb(m_food, T); d0.res_l_rfood_gap(1) = 10;
s1 = simulate(m_food, d0, T, 'deviation', true);
d0 = zerodb(m2, T);     d0.res_l_rfood_gap(1) = 10;
s2 = simulate(m2, d0, T, 'deviation', true);


vars = {'d4l_cpi', 'i_pol', 'l_gdp_gap', 'l_uah_usd'};
ttl  = {'Inflation y-o-y, pp', 'Policy rate, pp', 'Output gap, %', 'GEL/USD, % (+ = weaker lari)'};
figure('Name', 'A 10% food price shock, Georgia');
for k = 1:4
    subplot(2,2,k); plot(T, [s1.(vars{k})(T), s2.(vars{k})(T)], 'LineWidth', 2); grid on; title(ttl{k});
end
legend(sprintf('c\\_food = %.3f', p_food.c_food), sprintf('c\\_food = %.3f', p2.c_food), 'Location', 'southeast');


runs = {s1, s2}; names = {sprintf('c_food = %.3f', p_food.c_food), sprintf('c_food = %.3f', p2.c_food)};
fprintf('%-18s %10s %8s %10s %12s %14s\n', '', 'peak infl', 'quarter', 'peak rate', 'gap trough', 'strongest GEL');
for k = 1:2
    [pk, q] = max(runs{k}.d4l_cpi(T));
    fprintf('%-18s %10.2f %8d %10.2f %12.2f %14.2f\n', names{k}, pk, q, max(runs{k}.i_pol(T)), min(runs{k}.l_gdp_gap(T)), min(runs{k}.l_uah_usd(T)));
end
