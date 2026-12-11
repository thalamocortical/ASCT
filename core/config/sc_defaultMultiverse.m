function mv = sc_defaultMultiverse()

mv = struct();

mv.enabled = false;
mv.id = "singleverse_default";

%% Baseline analysis values
%
% These describe a resolved/default analysis. They are NOT automatically
% exported as multiverse changes relative to an existing ExSetup.

mv.analysis = struct();

mv.analysis.localization = struct();
mv.analysis.localization.norm = "cov";
mv.analysis.localization.lambda = 0.1;
mv.analysis.localization.noiseLev = 6;
mv.analysis.localization.depthWeight = 0.5;

mv.analysis.reconstruction = struct();
mv.analysis.reconstruction.method = "pca";

mv.analysis.connectivity = struct();
mv.analysis.connectivity.mvarOrd = 5;
mv.analysis.connectivity.varNorm = false;
mv.analysis.connectivity.removeERP = false;
mv.analysis.connectivity.chanSel = "1-";

mv.analysis.preprocessing = struct();
mv.analysis.preprocessing.bandHz = [];
mv.analysis.preprocessing.resampleTo = [];

%% Multiverse factors
%
% Empty means "do not vary this parameter".
% Only non-empty factors are exported to the existing ASCT multiverse engine.

mv.factors = struct();

mv.factors.localization = struct();
mv.factors.localization.norm = strings(0,1);
mv.factors.localization.lambda = [];
mv.factors.localization.noiseLev = [];
mv.factors.localization.depthWeight = [];

mv.factors.reconstruction = struct();
mv.factors.reconstruction.method = strings(0,1);

mv.factors.connectivity = struct();
mv.factors.connectivity.mvarOrd = [];
mv.factors.connectivity.varNorm = [];
mv.factors.connectivity.removeERP = [];
mv.factors.connectivity.chanSel = strings(0,1);

mv.factors.preprocessing = struct();
mv.factors.preprocessing.bandHz = {};
mv.factors.preprocessing.resampleTo = [];

mv.policy = struct();
mv.policy.cartesianProduct = true;
mv.policy.maxRuns = 256;

end
