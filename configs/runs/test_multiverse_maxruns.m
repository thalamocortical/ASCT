thisFile = mfilename('fullpath');
repoRoot = fileparts(fileparts(fileparts(thisFile)));

addpath(genpath(fullfile(repoRoot,'core')));
addpath(genpath(fullfile(repoRoot,'configs')));

scenario = S033();

mv = sc_defaultMultiverse();

mv.enabled = true;

mv.factors.localization.lambda = [0.01 0.1 1];
mv.factors.connectivity.mvarOrd = [2 5 10];
mv.factors.connectivity.varNorm = [false true];

mv.policy.maxRuns = 10;

runCfg = sc_defaultRun();

caughtExpectedError = false;

try

    sc_expandMultiverse( ...
        scenario, ...
        mv, ...
        runCfg);

catch ME

    if strcmp( ...
            ME.identifier, ...
            'ASCT:Multiverse:MaxRunsExceeded')

        caughtExpectedError = true;

    else
        rethrow(ME);
    end

end

assert(caughtExpectedError, ...
    "Expected maxRuns protection to raise an error.");

disp("MULTIVERSE MAXRUNS TEST PASSED");

