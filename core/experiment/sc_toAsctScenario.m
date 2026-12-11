function legacy = sc_toAsctScenario(scenario)
%SC_TOASCTSCENARIO Translate ScenarioConfig to legacy ASCT simulation fields.
%
% Legacy simulation expects:
%   conn       - N x 4 [sourceROI targetROI delayMs mixingWeight]
%   loc.ROI    - ROI names and positions
%   noise parameters

assert(isstruct(scenario), ...
    "ASCT:Scenario:InvalidConfig", ...
    "ScenarioConfig must be a struct.");

assert(isfield(scenario,"id"), ...
    "ASCT:Scenario:MissingId", ...
    "ScenarioConfig.id is required.");

assert(isfield(scenario,"roi") && ...
       isstruct(scenario.roi) && ...
       isfield(scenario.roi,"items"), ...
    "ASCT:Scenario:MissingROI", ...
    "ScenarioConfig.roi.items is required.");

assert(isfield(scenario,"connectivity") && ...
       isstruct(scenario.connectivity) && ...
       isfield(scenario.connectivity,"edges"), ...
    "ASCT:Scenario:MissingConnectivity", ...
    "ScenarioConfig.connectivity.edges is required.");

items = scenario.roi.items;
nSources = numel(items);

assert(nSources >= 1, ...
    "ASCT:Scenario:EmptyROI", ...
    "At least one ROI is required.");

legacy = struct();
legacy.id = char(string(scenario.id));

if isfield(scenario,"name")
    legacy.name = char(string(scenario.name));
else
    legacy.name = legacy.id;
end

legacy.n_sources = nSources;

%% ROI geometry

legacy.loc = struct();
legacy.loc.ROI = repmat( ...
    struct("name","","pos",[]), ...
    1,nSources);

for k = 1:nSources

    assert(isfield(items(k),"name") && ...
           isfield(items(k),"pos"), ...
        "ASCT:Scenario:InvalidROI", ...
        "Each ROI requires name and pos.");

    pos = double(items(k).pos);

    assert(numel(pos) == 3 && all(isfinite(pos(:))), ...
        "ASCT:Scenario:InvalidROIPosition", ...
        "ROI %d position must contain three finite coordinates.",k);

    legacy.loc.ROI(k).name = char(string(items(k).name));
    legacy.loc.ROI(k).pos = reshape(pos,1,3);

end

%% Generative ground truth

edges = double(scenario.connectivity.edges);

if isempty(edges)
    edges = zeros(0,4);
end

assert(size(edges,2) == 4, ...
    "ASCT:Scenario:InvalidEdges", ...
    "connectivity.edges must be N-by-4 [source target delayMs weight].");

if ~isempty(edges)

    assert(all(isfinite(edges(:))), ...
        "ASCT:Scenario:InvalidEdges", ...
        "All edge values must be finite.");

    endpoints = edges(:,1:2);

    assert(all(endpoints(:) == fix(endpoints(:))) && ...
           all(endpoints(:) >= 1) && ...
           all(endpoints(:) <= nSources), ...
        "ASCT:Scenario:InvalidEndpoints", ...
        "Connectivity endpoints must reference existing ROI indices.");

    assert(all(edges(:,1) ~= edges(:,2)), ...
        "ASCT:Scenario:SelfConnection", ...
        "Self-connections are not supported.");

    assert(all(edges(:,3) >= 0), ...
        "ASCT:Scenario:InvalidDelay", ...
        "Edge delays must be non-negative.");

end

legacy.conn = edges;

%% Noise

legacy.parcelnoise = noiseValue(scenario,"parcelPercent",0);
legacy.residualnoise = noiseValue(scenario,"residualPercent",0);
legacy.residualshuffle = noiseValue(scenario,"residualShuffle",1);
legacy.whnoise = noiseValue(scenario,"whitePercent",0);
legacy.gaussnoise = noiseValue(scenario,"gaussianPercent",0);

assert(ismember(legacy.residualshuffle,[0 1 2]), ...
    "ASCT:Scenario:InvalidResidualShuffle", ...
    "noise.residualShuffle must be 0, 1 or 2.");

%% Reproducibility

legacy.randomSeed = [];

if isfield(scenario,"random") && ...
        isstruct(scenario.random) && ...
        isfield(scenario.random,"seed") && ...
        ~isempty(scenario.random.seed)

    seed = double(scenario.random.seed);

    assert(isscalar(seed) && ...
           isfinite(seed) && ...
           seed >= 0 && ...
           seed == fix(seed), ...
        "ASCT:Scenario:InvalidSeed", ...
        "random.seed must be a non-negative integer.");

    legacy.randomSeed = seed;

end

end


function value = noiseValue(scenario,name,defaultValue)

value = defaultValue;

if ~isfield(scenario,"noise") || ...
        ~isstruct(scenario.noise) || ...
        ~isfield(scenario.noise,name)
    return;
end

candidate = scenario.noise.(name);

if isempty(candidate)
    return;
end

candidate = double(candidate);

assert(isscalar(candidate) && ...
       isfinite(candidate) && ...
       candidate >= 0, ...
    "ASCT:Scenario:InvalidNoise", ...
    "noise.%s must be a finite non-negative scalar.",name);

value = candidate;

end
