function mv = sc_defaultMultiverse()

mv = struct();

mv.enabled = false;
mv.id = "singleverse_default";

mv.factors = struct();

mv.factors.localization = struct();
mv.factors.localization.norm = {"cov"};
mv.factors.localization.lambda = 0.1;
mv.factors.localization.noiseLev = 6;
mv.factors.localization.depthWeight = 0.5;

mv.factors.reconstruction = struct();
mv.factors.reconstruction.method = {"pca"};

mv.factors.connectivity = struct();
mv.factors.connectivity.mvarOrd = 5;
mv.factors.connectivity.varNorm = false;
mv.factors.connectivity.removeERP = false;
mv.factors.connectivity.chanSel = {"1-"};

mv.factors.preprocessing = struct();
mv.factors.preprocessing.bandHz = {};
mv.factors.preprocessing.resampleTo = [];

mv.policy = struct();
mv.policy.cartesianProduct = true;
mv.policy.maxRuns = Inf;

end
