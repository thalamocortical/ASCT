function legacy = sc_toAsctMultiverse(mv, runCfg, baseSetup)
%SC_TOASCTMULTIVERSE Translate new configuration to existing ASCT engine.
%
% mv.analysis contains baseline/default resolved values.
% mv.factors contains only parameters that are intentionally varied.
%
% The existing ASCT multiverse engine consumes factors as changes relative
% to sourceAnalysis.

assert(isstruct(mv), "mv must be a struct.");
assert(isstruct(runCfg), "runCfg must be a struct.");
assert(isstruct(baseSetup), "baseSetup must be a struct.");

required = {'rc','filter','loc','con'};

for k = 1:numel(required)
    assert(isfield(baseSetup,required{k}), ...
        "baseSetup is missing field %s.", required{k});
end

assert(isfield(baseSetup.rc,'analysisName'), ...
    "baseSetup.rc.analysisName is required.");

legacy = struct();

if mv.enabled
    legacy.mode = 'multi';
else
    legacy.mode = 'single';
end

legacy.sourceAnalysis = char(string(baseSetup.rc.analysisName));

if isfield(runCfg,'input') && ...
        isfield(runCfg.input,'sourceAnalysis') && ...
        strlength(string(runCfg.input.sourceAnalysis)) > 0

    legacy.sourceAnalysis = ...
        char(string(runCfg.input.sourceAnalysis));
end

legacy.dryRun = logical(runCfg.execution.dryRun);

assert(isfinite(mv.policy.maxRuns) && ...
       isscalar(mv.policy.maxRuns) && ...
       mv.policy.maxRuns >= 1 && ...
       fix(mv.policy.maxRuns) == mv.policy.maxRuns, ...
    "mv.policy.maxRuns must be a positive finite integer.");

legacy.maxRuns = mv.policy.maxRuns;

legacy.cacheStages = logical(runCfg.cache.enabled);
legacy.resume = logical(runCfg.execution.resume);
legacy.retryFailed = logical(runCfg.execution.retryFailed);

legacy.strictArtifacts = ...
    logical(runCfg.validation.strictArtifacts);

legacy.strictLocalization = ...
    logical(runCfg.validation.strictLocalization);

legacy.runStatistics = ...
    runCfg.pipeline.endStage >= 11;

if strlength(string(runCfg.environment.fieldtripPath)) > 0
    legacy.fieldtripPath = ...
        char(string(runCfg.environment.fieldtripPath));
end

legacy.factors = struct();

if ~mv.enabled
    return;
end

%% preprocessing -> filter

if ~isempty(mv.factors.preprocessing.bandHz)
    legacy.factors.filter.bandHz = ...
        mv.factors.preprocessing.bandHz;
end

if ~isempty(mv.factors.preprocessing.resampleTo)
    legacy.factors.filter.resampleTo = ...
        mv.factors.preprocessing.resampleTo;
end

%% localization -> loc

copyIfPresent( ...
    'localization','norm','loc','norm');

copyIfPresent( ...
    'localization','lambda','loc','lambda');

copyIfPresent( ...
    'localization','noiseLev','loc','noiseLev');

copyIfPresent( ...
    'localization','depthWeight','loc','depthWeight');

%% reconstruction
%
% ASCT uses loc.recon, but the existing real-data multiverse grid does not
% expose loc.recon yet. Do not silently map it to STEP8.

if ~isempty(mv.factors.reconstruction.method)

    error( ...
        "ASCT:Experiment:UnsupportedReconstructionFactor", ...
        [ ...
        "reconstruction.method cannot yet be varied through the " ...
        "existing ASCT multiverse engine. It must become a STEP9 factor." ...
        ]);
end

%% connectivity -> con

copyIfPresent( ...
    'connectivity','mvarOrd','con','mvarOrd');

copyIfPresent( ...
    'connectivity','varNorm','con','varNorm');

copyIfPresent( ...
    'connectivity','removeERP','con','removeERP');

copyIfPresent( ...
    'connectivity','chanSel','con','chanSel');

if isempty(fieldnames(legacy.factors))
    legacy.mode = 'single';
end


    function copyIfPresent(newGroup,newField,oldGroup,oldField)

        value = mv.factors.(newGroup).(newField);

        if isempty(value)
            return;
        end

        legacy.factors.(oldGroup).(oldField) = value;

    end

end
