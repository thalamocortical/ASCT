clearvars

scriptDir = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(scriptDir));
addpath(genpath(fullfile(repo,'core')));

fprintf('\n=== SIMULATION EXECUTION CONTRACT TEST ===\n');

%% Critical production functions must resolve from this checkout.
critical = [ ...
    "sc_6_SOURCE_LOC_ICA"
    "sc_7_SIG_RECON"
    "sc_create_simdata"
    "sc_simulationAnatomyPath"
];
repoCore = string(fullfile(repo,'core'));
for k = 1:numel(critical)
    resolved = string(which(char(critical(k))));
    assert(startsWith(resolved,repoCore), ...
        '%s resolves outside this checkout: %s',critical(k),resolved);
end

%% Simulations must bypass interactive MRI realignment.
sc6 = fileread(fullfile(repo,'core','pipelineSC','sc_6_SOURCE_LOC_ICA.m'));
assert(contains(sc6,'if rc.load <= 7 && ~isSimulation'));
assert(contains(sc6,'sc_simulationAnatomyPath'));

%% Execution-relevant simulation files must not embed server paths.
portableFiles = [ ...
    "core/simulation/sc_create_simdata.m"
    "core/sc_preproc_meg_itab.m"
    "core/pipelineSC/sc_6_SOURCE_LOC_ICA.m"
    "core/pipelineSC/sc_7_SIG_RECON.m"
    "core/pipelineSC/sc_7_SIG_RECONnorm.m"
];
for k = 1:numel(portableFiles)
    src = fileread(fullfile(repo,portableFiles(k)));
    assert(~contains(src,'/mnt/devv'), ...
        'Server-specific path remains in %s',portableFiles(k));
end

%% Anatomy path contract is testable without FieldTrip.
tmp = string(tempname);
subject = "TEST_SUBJECT";
scdir = fullfile(tmp,subject,"SC");
mkdir(scdir);
cleanup = onCleanup(@() rmdir(tmp,'s'));

required = [ ...
    "sourcemodel_indiv_acpc.mat"
    "headmodel_indiv_acpc.mat"
    "mri_acpc.mat"
    "mri_acpc_seg.mat"
];
for k = 1:numel(required)
    fid = fopen(fullfile(scdir,required(k)),'w');
    fclose(fid);
end

rc = struct('simulationAnatomyRoot',tmp);
resolved = string(sc_simulationAnatomyPath(rc,subject));
assert(resolved == scdir);

fprintf('SIMULATION EXECUTION CONTRACT TEST PASSED\n');
