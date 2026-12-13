%% 0. Setup: put IRIS on the path and start it (run at the start of every MATLAB session)
% In MATLAB Online IRIS usually sits in the root of MATLAB Drive. If yours is elsewhere,
% add its folder to the list below.

if isempty(which('iris.startup'))
    candidates = { ...
        '/MATLAB Drive/IRIS-Toolbox-Release-20220720', ...
        fullfile(userpath, 'IRIS-Toolbox-Release-20220720')};
    for k = 1:numel(candidates)
        if exist(candidates{k}, 'dir')
            addpath(candidates{k});
            break
        end
    end
end
if isempty(which('iris.startup'))
    error('IRIS not found: add the IRIS folder to "candidates" in a00_setup.m');
end
iris.startup();
