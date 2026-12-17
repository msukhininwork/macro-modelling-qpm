%% 6. Check: a 1 pp policy rate shock, Georgia vs Ukraine, against the IMF estimate
% IMF (Selected Issues 2024): +100 bp lowers inflation by about 0.8 pp, peak after about 8 quarters
cd(fileparts(mfilename('fullpath')));
load('results/model.mat');            % m, p: Georgia

pua = p;                              % Ukraine, class 09 numbers
pua.ss_dl_cpi_tar = 5; pua.ss_dl_gdp_tnd = 4; pua.ss_dl_reer_tnd = -1; pua.ss_prem_uip = 5;
pua.ss_i_w = 3; pua.ss_dl_cpiw = 3; pua.ss_r_cb_ref_tnd = 4; pua.rho_i = 0.8; pua.b_reer = 0.2;
mua = sstate(solve(assign(m, pua)));

T = 1:20;
d0 = zerodb(m, T);   d0.res_i_pol(1) = 1;   s_ge = simulate(m, d0, T, 'deviation', true);
d0 = zerodb(mua, T); d0.res_i_pol(1) = 1;   s_ua = simulate(mua, d0, T, 'deviation', true);

vars = {'d4l_cpi', 'i_pol', 'l_gdp_gap', 'l_uah_usd'};
ttl  = {'Inflation y-o-y, pp', 'Policy rate, pp', 'Output gap, %', 'GEL or UAH per USD, %'};
figure('Name', 'Rate shock +1 pp: Georgia vs Ukraine');
for k = 1:4
    subplot(2,2,k); plot(T, [s_ge.(vars{k})(T), s_ua.(vars{k})(T)], 'LineWidth', 2); grid on; title(ttl{k});
end
legend('Georgia', 'Ukraine', 'Location', 'southeast');

[pk, q] = min(s_ge.d4l_cpi(T)); [pk2, q2] = min(s_ua.d4l_cpi(T));
fprintf('Inflation trough: Georgia %.2f pp in quarter %d, Ukraine %.2f pp in quarter %d, IMF about -0.8 pp after about 8 quarters\n', pk, q, pk2, q2);
