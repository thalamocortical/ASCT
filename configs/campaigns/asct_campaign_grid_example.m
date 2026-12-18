function cfg = asct_campaign_grid_example(paths)
%ASCT_CAMPAIGN_GRID_EXAMPLE Two scenarios and six variants.

cfg = asct_campaign_template(paths);

cfg.id = "asct_campaign_grid_example";
cfg.outputName = cfg.id;
cfg.run.id = cfg.id;

cfg.scenarios = {@S201,@S202};

cfg.multiverse.id = cfg.id;
cfg.multiverse.enabled = true;

cfg.multiverse.factors.connectivity.mvarOrd = [3 5 7];

cfg.multiverse.factors.connectivity.varNorm = [false true];

cfg.multiverse.policy.maxRuns = 6;

end
