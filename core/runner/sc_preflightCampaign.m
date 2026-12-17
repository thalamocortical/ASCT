function info = sc_preflightCampaign(cfg,anatomyRoot,requireICA)

if nargin<3
    requireICA = cfg.baseline.startStage<=6 && ...
                 cfg.baseline.endStage>=6;
end
% Validate simulation campaign inputs before any output is created.
% This function does not modify inputs or create output directories.

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

assert(usejava('jvm'), ...
    'ASCT:Preflight:JavaRequired', ...
    'A JVM is required for canonical path validation.');

assert(isstruct(cfg.paths) && isscalar(cfg.paths));

info = struct();

%% Required input files

original = localCanonical(cfg.paths.originalSignals);
template = localCanonical(cfg.paths.simTemplateDataset);

localReadableFile(original);
localReadableFile(template);

vars = whos('-file',char(original));

assert(all(ismember({'sigx','sigy','sigz'},{vars.name})), ...
    'ASCT:Preflight:MissingSignals', ...
    'Original signals must contain sigx, sigy and sigz.');

%% Anatomy

anatomyRoot = localCanonical(anatomyRoot);

assert(isfolder(anatomyRoot), ...
    'ASCT:Preflight:MissingAnatomy', ...
    'Anatomy root does not exist: %s',anatomyRoot);

info.anatomy = sc_validateSimulationAnatomy( ...
    anatomyRoot,string(cfg.simulation.subject));

requiredAnatomy = {
    'sourcemodel_indiv_acpc.mat'
    'headmodel_indiv_acpc.mat'
    'mri_acpc.mat'
    'mri_acpc_seg.mat'
};

for k = 1:numel(requiredAnatomy)

    localReadableFile(fullfile( ...
        info.anatomy.scFolder,requiredAnatomy{k}));

end

%% FieldTrip

fieldtrip = localCanonical(cfg.paths.fieldtrip);

assert(isfolder(fieldtrip), ...
    'ASCT:Preflight:MissingFieldTrip', ...
    'FieldTrip directory does not exist: %s',fieldtrip);

localReadableFile(fullfile(fieldtrip,'ft_defaults.m'));

%% Output directories

keys = {'scanRoot','campaignRoot','archiveRoot'};

outputs = strings(numel(keys),1);

for k = 1:numel(keys)

    outputs(k) = localCanonical(cfg.paths.(keys{k}));

end

protected = [
    original
    template
    anatomyRoot
    fieldtrip
    localCanonical(repo)
];

for k = 1:numel(outputs)

    for j = 1:numel(protected)

        assert(~localOverlap(outputs(k),protected(j)), ...
            'ASCT:Preflight:InputOutputOverlap', ...
            'Output overlaps a protected path: %s | %s', ...
            outputs(k),protected(j));

    end

    for j = 1:k-1

        assert(~localOverlap(outputs(k),outputs(j)), ...
            'ASCT:Preflight:OutputOverlap', ...
            'Output directories overlap: %s | %s', ...
            outputs(k),outputs(j));

    end

    localWritableAncestor(outputs(k));

end

%% Basic campaign contract

assert(iscell(cfg.scenarios) && ~isempty(cfg.scenarios), ...
    'ASCT:Preflight:EmptyScenarios', ...
    'At least one scenario is required.');

assert(all(cellfun(@(x)isa(x,'function_handle'), ...
    cfg.scenarios(:))), ...
    'ASCT:Preflight:InvalidScenarios', ...
    'Scenarios must be function handles.');

info.icaClassificationModel = ...
    sc_resolveCampaignICA(cfg.paths,requireICA);

if strlength(info.icaClassificationModel)>0
    for k = 1:numel(outputs)
        assert(~localOverlap(outputs(k), ...
            info.icaClassificationModel), ...
            'ASCT:Preflight:InputOutputOverlap', ...
            'Output overlaps ICA model.');
    end
end

info.originalSignals = original;
info.simTemplateDataset = template;
info.fieldtrip = fieldtrip;
info.outputRoots = outputs;
info.matlabVersion = string(version);
info.matlabRelease = string(version('-release'));
info.passed = true;

fprintf('ASCT PREFLIGHT PASSED\n');

end

function p = localCanonical(value)

p = string(value);

assert(isscalar(p) && ~ismissing(p) && strlength(p)>0, ...
    'ASCT:Preflight:InvalidPath', ...
    'Path must be a nonempty text scalar.');

j = java.io.File(char(p));

assert(j.isAbsolute(), ...
    'ASCT:Preflight:RelativePath', ...
    'Absolute path required: %s',p);

p = string(char(j.getCanonicalPath()));

end

function localReadableFile(p)

assert(isfile(p), ...
    'ASCT:Preflight:MissingInput', ...
    'Input file does not exist: %s',p);

[fid,msg] = fopen(char(p),'r');

assert(fid>=0, ...
    'ASCT:Preflight:UnreadableInput', ...
    'Cannot read %s: %s',p,msg);

fclose(fid);

end

function tf = localOverlap(a,b)

if ispc
    a = lower(a);
    b = lower(b);
end

tf = localContainsPath(a,b) || localContainsPath(b,a);

end

function tf = localContainsPath(parent,child)

if ~endsWith(parent,filesep)
    prefix = parent + filesep;
else
    prefix = parent;
end

tf = parent==child || startsWith(child,prefix);

end

function localWritableAncestor(p)

j = java.io.File(char(p));

while ~j.exists()

    j = j.getParentFile();

    assert(~isempty(j), ...
        'ASCT:Preflight:MissingOutputAncestor', ...
        'Cannot resolve output parent: %s',p);

end

assert(j.isDirectory(), ...
    'ASCT:Preflight:InvalidOutput', ...
    'Output parent is not a directory: %s',p);

assert(j.canWrite() && j.canExecute(), ...
    'ASCT:Preflight:OutputNotWritable', ...
    'Output parent is not writable: %s', ...
    char(j.getPath()));

end
