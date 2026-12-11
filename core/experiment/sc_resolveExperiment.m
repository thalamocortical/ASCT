function exp = sc_resolveExperiment(scenario, mv, run)

if nargin < 1 || isempty(scenario)
    scenario = sc_defaultScenario();
end

if nargin < 2 || isempty(mv)
    mv = sc_defaultMultiverse();
end

if nargin < 3 || isempty(run)
    run = sc_defaultRun();
end

exp = struct();

exp.scenario = scenario;
exp.multiverse = mv;
exp.run = run;

exp.analysis = struct();

exp.analysis.localization = struct();
exp.analysis.localization.norm = mv.factors.localization.norm{1};
exp.analysis.localization.lambda = mv.factors.localization.lambda(1);
exp.analysis.localization.noiseLev = mv.factors.localization.noiseLev(1);
exp.analysis.localization.depthWeight = mv.factors.localization.depthWeight(1);

exp.analysis.reconstruction = struct();
exp.analysis.reconstruction.method = mv.factors.reconstruction.method{1};

exp.analysis.connectivity = struct();
exp.analysis.connectivity.mvarOrd = mv.factors.connectivity.mvarOrd(1);
exp.analysis.connectivity.varNorm = mv.factors.connectivity.varNorm(1);
exp.analysis.connectivity.removeERP = mv.factors.connectivity.removeERP(1);
exp.analysis.connectivity.chanSel = mv.factors.connectivity.chanSel{1};

exp.id = string(scenario.id) + "__run001";

exp.provenance = struct();
exp.provenance.createdAt = datetime("now");
exp.provenance.matlabVersion = version;

exp.status = "planned";

end
