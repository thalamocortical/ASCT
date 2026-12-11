addpath(genpath("core"));
addpath(genpath("configs"));

scenario = S033();
mv = sc_defaultMultiverse();
run = sc_defaultRun();

exp = sc_resolveExperiment(scenario, mv, run);

sc_validateExperiment(exp);

disp(exp);
