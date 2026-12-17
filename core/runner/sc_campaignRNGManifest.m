function T = sc_campaignRNGManifest(cfg,recordRoot)
% Record declared RNG policies without modifying random state.

n = numel(cfg.scenarios);

scenarioId = strings(n,1);
scenarioSeed = zeros(n,1);
campaignSeed = nan(n,1);
baselineSeed = nan(n,1);
generator = repmat("twister",n,1);
baselinePolicy = repmat("inherited",n,1);

for k = 1:n

    scenario = cfg.scenarios{k}();

    scenarioId(k) = string(scenario.id);

    assert(isfield(scenario,'random'));
    assert(isfield(scenario.random,'seed'));

    seed = scenario.random.seed;

    validateattributes(seed,{'numeric'}, ...
        {'scalar','integer','nonnegative','finite', ...
         '<=',double(intmax('uint32'))});

    scenarioSeed(k) = seed;

    if isfield(cfg.execution,'randomSeed') && ...
            ~isempty(cfg.execution.randomSeed)

        campaignSeed(k) = cfg.execution.randomSeed;

    end

    if isfield(cfg.execution,'baselineRandomSeed') && ...
            ~isempty(cfg.execution.baselineRandomSeed)

        baselineSeed(k) = cfg.execution.baselineRandomSeed;

        baselinePolicy(k) = "explicit";

    end

end

T = table(scenarioId,scenarioSeed,campaignSeed, ...
    baselineSeed,generator,baselinePolicy);

writetable(T,fullfile(recordRoot,'rng_manifest.csv'));

save(fullfile(recordRoot,'rng_manifest.mat'),'T');

fprintf('ASCT RNG MANIFEST | %d scenarios\n',height(T));

end
