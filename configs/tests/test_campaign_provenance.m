function test_campaign_provenance()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

root = tempname;

mkdir(root);

% Keep test records available until guards are finalized.

cfg = struct();

cfg.paths.campaignRoot = root;

cfg.paths.originalSignals = fullfile(root,'test_input.bin');

fid = fopen(cfg.paths.originalSignals,'wb');

assert(fid>=0);

fwrite(fid,uint8('abc'),'uint8');

fclose(fid);

cfg.baseline.useParallel = 0;

cfg.testParameter = 201;

oldDiary = get(0,'Diary');
oldDiaryFile = get(0,'DiaryFile');

before = rng;

[g1,r1] = sc_campaignProvenance(cfg,repo);

disp('PROVENANCE_TEST_MARKER');

assert(isfile(fullfile(r1,'configuration.mat')));
assert(isfile(fullfile(r1,'environment.mat')));
assert(isfile(fullfile(r1,'environment.txt')));
assert(isfile(fullfile(r1,'resources.csv')));
assert(isfile(fullfile(r1,'resources.mat')));

C = load(fullfile(r1,'configuration.mat'),'cfg');

assert(isequaln(C.cfg,cfg));

E = load(fullfile(r1,'environment.mat'));

assert(strlength(E.environment.gitRevision)==40);

assert(isequal(E.rngBefore,before));

R = load(fullfile(r1,'resources.mat'),'T');

assert(height(R.T)==1);
assert(R.T.bytes==3);
assert(R.T.status=="fingerprinted");

state = jsondecode(fileread( ...
    fullfile(r1,'execution_status.json')));

assert(strcmp(state.status,'RUNNING'));

sc_campaignMarkPassed(r1);

clear g1

assert(isfile(fullfile(r1,'execution_end.mat')));

assert(contains( ...
    fileread(fullfile(r1,'campaign.log')), ...
    'PROVENANCE_TEST_MARKER'));

assert(strcmp(get(0,'Diary'),oldDiary));

assert(strcmp(get(0,'DiaryFile'),oldDiaryFile));

disp('PASS 1: Complete execution snapshot');

disp('PASS 2: Campaign logging captured');

disp('PASS 3: Caller logging preferences restored');

[g2,r2] = sc_campaignProvenance(cfg,repo);

clear g2

assert(~strcmp(r1,r2));

disp('PASS 4: Independent execution records');

state1 = jsondecode(fileread( ...
    fullfile(r1,'execution_status.json')));

state2 = jsondecode(fileread( ...
    fullfile(r2,'execution_status.json')));

assert(strcmp(state1.status,'PASSED'));

assert(strcmp(state2.status,'NOT_COMPLETED'));

disp('PASS 5: Execution lifecycle persisted');

fprintf('Test records retained: %s\n',root);

disp('ALL CAMPAIGN PROVENANCE TESTS PASSED');

end
