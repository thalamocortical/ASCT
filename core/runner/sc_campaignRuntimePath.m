function info = sc_campaignRuntimePath(repo,paths,initialize)
% Initialize or audit the MATLAB path for an ASCT campaign.
% The caller owns restoration of its original MATLAB path.

if nargin<3
    initialize = true;
end

repo = localCanonical(repo);
ftRoot = localCanonical(paths.fieldtrip);
matRoot = localCanonical(matlabroot);

assert(isfolder(repo));
assert(isfile(fullfile(ftRoot,'ft_defaults.m')));

if initialize

    restoredefaultpath;

    % Remove site/user entries outside the MATLAB installation.
    entries = string(strsplit(path,pathsep));

    keep = false(size(entries));

    for k = 1:numel(entries)

        if isfolder(entries(k))
            keep(k) = localInside( ...
                localCanonical(entries(k)),matRoot);
        end

    end

    path(char(strjoin(entries(keep),pathsep)));

    addpath(genpath(fullfile(repo,'core')),'-begin');

    addpath(fullfile(repo,'configs','campaigns'));
    addpath(fullfile(repo,'configs','scenarios'));

    % FieldTrip must initialize its own subdirectories.
    addpath(char(ftRoot),'-begin');

    expected = localCanonical(fullfile(ftRoot,'ft_defaults.m'));

    assert(localCanonical(which('ft_defaults'))==expected, ...
        'ASCT:Runtime:FieldTripShadowed', ...
        'Unexpected ft_defaults implementation.');

    ft_defaults;

    if isfield(paths,'legacySimulationCode') && ...
            isfolder(paths.legacySimulationCode)

        addpath(char(paths.legacySimulationCode),'-end');

    end

    rehash;

end

%% Verify exact resolution of critical ASCT functions.

critical = {
    'sc_initAnalysis', ...
        'core/sc_initAnalysis.m'
    'sc_executeSetup', ...
        'core/runner/sc_executeSetup.m'
    'sc_runCampaign', ...
        'core/runner/sc_runCampaign.m'
    'sc_6_SOURCE_LOC_ICA', ...
        'core/pipelineSC/sc_6_SOURCE_LOC_ICA.m'
    'sc_7_SIG_RECON', ...
        'core/pipelineSC/sc_7_SIG_RECON.m'
    'sc_8_CONN', ...
        'core/pipelineSC/sc_8_CONN.m'
    'sc_create_simdata', ...
        'core/simulation/sc_create_simdata.m'
    'sc_buildSimulationSetup', ...
        'core/simulation/sc_buildSimulationSetup.m'
    'multar1m', ...
        'core/external/mmultar/multar1m.m'
    'mult_ar_calc', ...
        'core/external/mmultar/mult_ar_calc.m'
    'liczNDTF', ...
        'core/external/mmultar/liczNDTF.m'
};

for k = 1:size(critical,1)

    name = critical{k,1};

    actual = which(name);

    assert(~isempty(actual), ...
        'ASCT:Runtime:MissingFunction', ...
        'Missing function: %s',name);

    expected = localCanonical( ...
        fullfile(repo,critical{k,2}));

    assert(localCanonical(actual)==expected, ...
        'ASCT:Runtime:PathShadowing', ...
        '%s resolves to %s instead of %s', ...
        name,actual,expected);

end

%% Verify FieldTrip resolution.

ftFunctions = {
    'ft_defaults'
    'ft_preprocessing'
    'ft_read_header'
};

for k = 1:numel(ftFunctions)

    actual = which(ftFunctions{k});

    assert(~isempty(actual));

    assert(localInside(localCanonical(actual),ftRoot), ...
        'ASCT:Runtime:FieldTripShadowed', ...
        '%s resolves outside configured FieldTrip.', ...
        ftFunctions{k});

end

%% Record resolved libraries and alternatives.

names = [
    string(critical(:,1))
    string(ftFunctions(:))
    "fastica"
    "eeglab2fieldtrip"
    "multar_startup.mat"
];

resolved = strings(numel(names),1);
alternatives = cell(numel(names),1);
nImplementations = zeros(numel(names),1);

for k = 1:numel(names)

    resolved(k) = string(which(char(names(k))));

    hits = string(which(char(names(k)),'-all'));
    hits = hits(:);

    hits = hits(strlength(hits)>0);

    alternatives{k} = hits;
    nImplementations(k) = numel(hits);

end

info = struct();

info.repo = repo;
info.fieldtrip = ftRoot;
info.matlabVersion = string(version);
info.matlabRelease = string(version('-release'));
info.platform = string(computer);
info.toolboxes = ver;
info.path = string(strsplit(path,pathsep))';

info.functions = table( ...
    names,resolved,nImplementations,alternatives, ...
    'VariableNames',{'FunctionName','ResolvedPath', ...
    'ImplementationCount','Alternatives'});

info.passed = true;

disp(info.functions(:,1:3));

if initialize
    disp('ASCT RUNTIME PATH INITIALIZED');
else
    disp('ASCT RUNTIME PATH AUDIT PASSED');
end

end

function p = localCanonical(p)

j = java.io.File(char(p));

p = string(char(j.getCanonicalPath()));

end

function tf = localInside(p,root)

if ispc
    p = lower(p);
    root = lower(root);
end

tf = p==root || startsWith(p,root+filesep);

end
