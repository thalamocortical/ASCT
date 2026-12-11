addpath(genpath('core'));
addpath(genpath('configs'));

scenario = S033();
mv = sc_defaultMultiverse();
runCfg = sc_defaultRun();

exp = sc_resolveExperiment(scenario, mv, runCfg);

sc_validateExperiment(exp);

disp('=== EXPERIMENT ID ===');
disp(exp.id);

disp('=== SCENARIO ===');
disp(exp.scenario);

disp('=== ANALYSIS ===');
disp(exp.analysis);

disp('=== RUN ===');
disp(exp.run);

disp('CONFIG TEST PASSED');
