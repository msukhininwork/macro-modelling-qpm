%% Blockade of the Greater Odesa ports: dates and shock sizes (used by a05 and a06)
% Base (a05) = NBU base (Inflation Report, October 2026): ports blocked until mid-2027,
%              so the blockade shocks are in the base in 2027Q1-Q2 (2026Q4 is already in
%              the data, partial: its blockade effects come through the filter).
% Scenario (a06) = the same base + the blockade continues in 2027Q3-Q4.
% The same shocks hit every quarter of the blockade. Change sizes only here.
S = struct();
S.baseBlockade  = qq(2027,1):qq(2027,2);  % in the base: first half of 2027, as in the NBU base
S.extraBlockade = qq(2027,3):qq(2027,4);  % only in the scenario: half a year longer
S.gapTarget = -1.8;   % output gap in a half-year blockade, pp: NBU -0.9% of annual GDP = (x+x+0+0)/4
S.gdpShock  = -1.0;   % starting value; rescaled to hit gapTarget when calibrate = true
S.calibrate = true;
S.premShock = 1.5;    % risk premium, pp a year, each quarter of the blockade (role C: size from H2 2026)
S.foodShock = 1.8;    % cost shock to food inflation, pp a year (role C, docs/scenario.md): bread +21% y-o-y while
                      % wheat fell, so logistics and energy costs; sized so that inflation in 2027Q4 is
                      % +0.5...0.7 pp vs base (NBU: +0.7 for all 2026 attacks, an upper bound)
S.oilShock  = 0;      % optional: real oil price gap, % (attacks on refineries, world prices)
