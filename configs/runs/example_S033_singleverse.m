thisFile = mfilename('fullpath');
repoRoot = fileparts(fileparts(fileparts(thisFile)));

addpath(genpath(fullfile(repoRoot,'core')));
addpath(genpath(fullfile(repoRoot,'configs')));

scenario = S033();
mv = sc_defaultMultiverse();
runCfg = sc_defaultRun();

experiment = sc_resolveExperiment(scenario, mv, runCfg);

sc_validateExperiment(experiment);

disp(experiment);
