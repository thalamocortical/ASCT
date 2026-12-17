function test_campaign_runtime_path()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

originalPath = path;
guard = onCleanup(@()path(originalPath));

addpath(fullfile(repo,'core','runner'));
addpath(fullfile(repo,'configs','campaigns'));

paths = asct_fossil_environment(tempdir);

fake = tempname;
mkdir(fake);

cleanupFake = onCleanup(@()localCleanup(fake));

fid = fopen(fullfile(fake,'multar1m.m'),'w');

assert(fid>=0);

fprintf(fid,[ ...
    'function multar1m(varargin)\n' ...
    'error(''TEST:WrongMMULTAR'',''Wrong MMULTAR'');\n' ...
    'end\n']);

fclose(fid);

addpath(fake,'-begin');

assert(strcmp(which('multar1m'), ...
    fullfile(fake,'multar1m.m')));

disp('PASS 1: Deliberate shadowing established');

dirtyPath = path;

localInitializeAndCheck(repo,paths,fake);

assert(strcmp(path,dirtyPath));

disp('PASS 2: Isolated runtime path restored');

try

    localFailAfterInitialization(repo,paths);

catch ME

    assert(strcmp(ME.identifier,'TEST:ForcedFailure'));

end

assert(strcmp(path,dirtyPath));

disp('PASS 3: Runtime path restored after failure');

disp('ALL RUNTIME PATH TESTS PASSED');

end

function localInitializeAndCheck(repo,paths,fake)

old = path;
guard = onCleanup(@()path(old));

info = sc_campaignRuntimePath(repo,paths);

assert(info.passed);

assert(strcmp(which('multar1m'), ...
    fullfile(repo,'core','external','mmultar','multar1m.m')));

assert(~any(info.path==string(fake)));

disp('PASS: Shadowing removed successfully');

end

function localFailAfterInitialization(repo,paths)

old = path;
guard = onCleanup(@()path(old));

sc_campaignRuntimePath(repo,paths);

error('TEST:ForcedFailure','Intentional test failure');

end

function localCleanup(fake)

if contains([pathsep path pathsep], ...
        [pathsep fake pathsep])

    rmpath(fake);

end

if isfolder(fake)
    rmdir(fake,'s');
end

end
