function sc_validateExperiment(experiment)

assert(isstruct(experiment), ...
    "ResolvedExperiment must be a struct.");

assert(isfield(experiment,"scenario"), ...
    "Missing scenario.");

assert(isfield(experiment,"analysis"), ...
    "Missing analysis.");

assert(isfield(experiment,"run"), ...
    "Missing run.");

scenario = experiment.scenario;

if scenario.enabled

    assert(strlength(string(scenario.id)) > 0, ...
        "Scenario id cannot be empty.");

    assert(isfield(scenario,"roi") && isfield(scenario.roi,"items"), ...
        "Scenario has no ROI definition.");

    rois = scenario.roi.items;

    assert(~isempty(rois), ...
        "Enabled scenario must contain at least one ROI.");

    roiIds = [rois.id];

    assert(numel(unique(roiIds)) == numel(roiIds), ...
        "ROI ids must be unique.");

    for k = 1:numel(rois)

        assert(isnumeric(rois(k).pos) && numel(rois(k).pos) == 3, ...
            "Each ROI position must contain exactly three coordinates.");

        assert(all(isfinite(rois(k).pos)), ...
            "ROI coordinates must be finite.");

    end

    assert(isfield(scenario,"connectivity") && ...
           isfield(scenario.connectivity,"edges"), ...
        "Scenario has no connectivity definition.");

    edges = scenario.connectivity.edges;

    % ScenarioConfig currently supports two equivalent edge representations:
    %
    %   struct array:
    %       struct("from",1,"to",2,"delayMs",50,"weight",0.1)
    %
    %   numeric matrix:
    %       [fromROI toROI delayMs weight]
    %
    % Normalize the numeric representation locally so the validation logic
    % below has one canonical form without mutating ScenarioConfig.

    if isnumeric(edges)

        assert(isempty(edges) || ...
               (ismatrix(edges) && size(edges,2) == 4), ...
            "Numeric connectivity.edges must be an N-by-4 matrix: " + ...
            "[fromROI toROI delayMs weight].");

        assert(all(isfinite(edges(:))), ...
            "Numeric connectivity.edges must contain only finite values.");

        edgeMatrix = edges;

        edges = repmat( ...
            struct( ...
                'from', [], ...
                'to', [], ...
                'delayMs', [], ...
                'weight', []), ...
            size(edgeMatrix,1), ...
            1);

        for edgeIndex = 1:size(edgeMatrix,1)

            edges(edgeIndex).from = edgeMatrix(edgeIndex,1);
            edges(edgeIndex).to = edgeMatrix(edgeIndex,2);
            edges(edgeIndex).delayMs = edgeMatrix(edgeIndex,3);
            edges(edgeIndex).weight = edgeMatrix(edgeIndex,4);

        end

    else

        assert(isstruct(edges), ...
            "connectivity.edges must be a struct array or an N-by-4 numeric matrix.");

    end

    for k = 1:numel(edges)

        assert(ismember(edges(k).from, roiIds), ...
            "Connectivity edge references unknown source ROI.");

        assert(ismember(edges(k).to, roiIds), ...
            "Connectivity edge references unknown target ROI.");

        assert(edges(k).from ~= edges(k).to, ...
            "Self-connections are not supported in this scenario representation.");

        assert(isfinite(edges(k).delayMs) && edges(k).delayMs >= 0, ...
            "Connection delayMs must be finite and non-negative.");

        assert(isfinite(edges(k).weight) && edges(k).weight >= 0, ...
            "Connection weight must be finite and non-negative.");

    end

    if ~isempty(edges)

        for roiId = roiIds

            incoming = [edges([edges.to] == roiId).weight];

            if ~isempty(incoming) && sum(incoming) > 1
                warning( ...
                    "ASCT:Scenario:IncomingWeightAboveOne", ...
                    "Incoming connection weights for ROI %d sum to %.3f.", ...
                    roiId, sum(incoming));
            end

        end

    end

    assert(isnumeric(scenario.signal.fs) && ...
           isscalar(scenario.signal.fs) && ...
           isfinite(scenario.signal.fs) && ...
           scenario.signal.fs > 0, ...
        "scenario.signal.fs must be a positive scalar.");

    shuffleMode = scenario.noise.sensor.residual.shuffleMode;

    assert(ismember(shuffleMode,[0 1 2]), ...
        "Residual-noise shuffleMode must be 0, 1 or 2.");

end

runCfg = experiment.run;

assert(runCfg.pipeline.startStage <= runCfg.pipeline.endStage, ...
    "startStage must not be greater than endStage.");

assert(runCfg.execution.maxWorkers >= 1, ...
    "maxWorkers must be at least one.");

disp("Experiment configuration valid.");

end
