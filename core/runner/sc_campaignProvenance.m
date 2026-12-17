function [guard,recordRoot] = sc_campaignProvenance(cfg,repo)
% Create a unique campaign execution record.

repo = char(repo);

campaignRoot = char(cfg.paths.campaignRoot);

if ~isfolder(campaignRoot)
    mkdir(campaignRoot);
end

recordsRoot = fullfile(campaignRoot,'execution_records');

if ~isfolder(recordsRoot)
    mkdir(recordsRoot);
end

recordRoot = tempname(recordsRoot);

mkdir(recordRoot);

sc_campaignWriteStatus(recordRoot,"RUNNING");

%% Environment snapshot

environment = struct();

environment.matlabVersion = version;
environment.matlabRelease = version('-release');
environment.architecture = computer;
environment.repository = string(repo);
environment.hostname = string(getenv('HOSTNAME'));
environment.user = string(getenv('USER'));
environment.workingDirectory = string(pwd);
environment.matlabPath = string(path);
environment.tempDirectory = string(tempdir);
environment.preferenceDirectory = string(prefdir);
environment.toolboxes = ver;

environment.startTime = datetime( ...
    'now','TimeZone','UTC');

[gitCode,gitRevision] = system( ...
    sprintf('git -C "%s" rev-parse HEAD',repo));

assert(gitCode==0);

environment.gitRevision = string(strtrim(gitRevision));

[gitCode,gitStatus] = system( ...
    sprintf('git -C "%s" status --porcelain',repo));

assert(gitCode==0);

environment.gitDirty = ~isempty(strtrim(gitStatus));

environment.gitStatus = string(gitStatus);

rngBefore = rng;

save(fullfile(recordRoot,'configuration.mat'), ...
    'cfg','-v7.3');

save(fullfile(recordRoot,'environment.mat'), ...
    'environment','rngBefore','-v7.3');

%% Resource manifest

hashDirectories = false;

if isfield(cfg,'execution') && ...
        isfield(cfg.execution,'fingerprintDirectories')

    hashDirectories = ...
        cfg.execution.fingerprintDirectories;

end

sc_campaignResources( ...
    cfg.paths,recordRoot,hashDirectories);

%% Human-readable environment

fid = fopen(fullfile(recordRoot,'environment.txt'),'w');

assert(fid>=0);

fileGuard = onCleanup(@()fclose(fid));

fprintf(fid,'MATLAB: %s\n',environment.matlabVersion);
fprintf(fid,'Release: %s\n',environment.matlabRelease);
fprintf(fid,'Architecture: %s\n',environment.architecture);
fprintf(fid,'Git revision: %s\n',environment.gitRevision);
fprintf(fid,'Git dirty: %d\n',environment.gitDirty);
fprintf(fid,'Started: %s\n',string(environment.startTime));
fprintf(fid,'Repository: %s\n',repo);
fprintf(fid,'Workspace: %s\n',recordRoot);

clear fileGuard

%% Logging policy

previousDiary = get(0,'Diary');
previousDiaryFile = get(0,'DiaryFile');

guard = onCleanup(@()localFinalize( ...
    recordRoot,previousDiary,previousDiaryFile));

diary off
diary(fullfile(recordRoot,'campaign.log'));
diary on

fprintf('ASCT EXECUTION RECORD | %s\n',recordRoot);

fprintf('ASCT GIT REVISION | %s\n', ...
    environment.gitRevision);

end

function localFinalize(root,previousDiary,previousDiaryFile)

restoreGuard = onCleanup(@()localRestoreDiary( ...
    previousDiary,previousDiaryFile));

if ~isfolder(root)

    warning('ASCT:Provenance:MissingRecordRoot', ...
        'Cannot finalize missing execution record: %s',root);

    return

end

rngAfter = rng;

endTime = datetime('now','TimeZone','UTC');

save(fullfile(root,'execution_end.mat'), ...
    'rngAfter','endTime');

statusFile = fullfile(root,'execution_status.json');

if isfile(statusFile)

    state = jsondecode(fileread(statusFile));

    if strcmp(state.status,'RUNNING')

        sc_campaignWriteStatus(root,"NOT_COMPLETED");

    end

else

    sc_campaignWriteStatus(root,"NOT_COMPLETED");

end

fprintf('ASCT EXECUTION RECORD FINALIZED | %s\n',root);

end

function localRestoreDiary(previousDiary,previousDiaryFile)

diary off

set(0,'DiaryFile',previousDiaryFile);

if strcmp(previousDiary,'on')
    diary on
end

end
