function experiments = sc_expandMultiverse(scenario, mv, runCfg)
%SC_EXPANDMULTIVERSE Expand new MultiverseConfig into resolved experiments.
%
% mv.analysis contains baseline/default values.
% mv.factors contains only parameters that are intentionally varied.
%
% Empty factor -> use one baseline value.
% Non-empty factor -> enumerate all supplied choices.

if nargin < 1 || isempty(scenario)
    scenario = sc_defaultScenario();
end

if nargin < 2 || isempty(mv)
    mv = sc_defaultMultiverse();
end

if nargin < 3 || isempty(runCfg)
    runCfg = sc_defaultRun();
end

defs = {
    'localization',   'norm',        false
    'localization',   'lambda',      false
    'localization',   'noiseLev',    false
    'localization',   'depthWeight', false
    'reconstruction', 'method',      false
    'connectivity',   'mvarOrd',     false
    'connectivity',   'varNorm',     false
    'connectivity',   'removeERP',   false
    'connectivity',   'chanSel',     false
    'preprocessing',  'bandHz',      true
    'preprocessing',  'resampleTo',  false
};

nDefs = size(defs,1);
choiceSets = cell(nDefs,1);

for j = 1:nDefs

    group = defs{j,1};
    name = defs{j,2};
    pairedNumeric = defs{j,3};

    factorValues = mv.factors.(group).(name);
    baseValue = mv.analysis.(group).(name);

    choiceSets{j} = makeChoices( ...
        factorValues, ...
        baseValue, ...
        pairedNumeric, ...
        group + "." + name);
end

counts = cellfun(@numel,choiceSets);
nRuns = prod(double(counts));

assert(isfinite(nRuns) && nRuns >= 1, ...
    "ASCT:Experiment:InvalidGrid", ...
    "Multiverse expansion produced an invalid number of runs.");

if nRuns > mv.policy.maxRuns

    error( ...
        "ASCT:Multiverse:MaxRunsExceeded", ...
        "Requested %d runs, exceeding maxRuns=%d.", ...
        nRuns, ...
        mv.policy.maxRuns);
end

for idx = 1:nRuns

    resolvedMv = mv;

    for j = 1:nDefs

        group = defs{j,1};
        name = defs{j,2};
        pairedNumeric = defs{j,3};

        originalFactor = mv.factors.(group).(name);

        % Empty means this dimension uses mv.analysis and was not
        % intentionally varied. Preserve that semantic in resolvedMv.
        if isempty(originalFactor)
            continue;
        end

        previous = prod(double(counts(1:j-1)));

        if isempty(previous)
            previous = 1;
        end

        choiceIndex = ...
            mod(floor((idx-1)/previous),counts(j)) + 1;

        value = choiceSets{j}{choiceIndex};

        if iscell(originalFactor) || pairedNumeric
            resolvedMv.factors.(group).(name) = {value};
        else
            resolvedMv.factors.(group).(name) = value;
        end
    end

    experiment = sc_resolveExperiment( ...
        scenario, ...
        resolvedMv, ...
        runCfg);

    experiment.id = string(scenario.id) + ...
        "__run" + string(sprintf('%04d',idx));

    experiment.multiverse.parentId = string(mv.id);
    experiment.multiverse.index = idx;
    experiment.multiverse.totalRuns = nRuns;

    if idx == 1
        experiments = experiment;
    else
        experiments(idx) = experiment;
    end
end

end


function choices = makeChoices(values,baseValue,pairedNumeric,name)

if isempty(values)
    choices = {baseValue};
    return;
end

if pairedNumeric

    if iscell(values)
        choices = values(:)';

    elseif isnumeric(values) && ...
            isreal(values) && ...
            isequal(size(values),[1 2])

        choices = {values};

    else
        error( ...
            "ASCT:Experiment:InvalidPairedFactor", ...
            "%s must contain [low high] pairs.", ...
            name);
    end

    return;
end

if iscell(values)

    choices = values(:)';

elseif isstring(values)

    choices = cell(1,numel(values));

    for k = 1:numel(values)
        choices{k} = values(k);
    end

elseif isnumeric(values) || islogical(values)

    assert(isvector(values), ...
        "ASCT:Experiment:InvalidFactor", ...
        "%s must be a vector of choices.", ...
        name);

    choices = num2cell(values(:)');

elseif ischar(values)

    choices = {values};

else

    error( ...
        "ASCT:Experiment:InvalidFactor", ...
        "Unsupported value type for %s.", ...
        name);
end

end
