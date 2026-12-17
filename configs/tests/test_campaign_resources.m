function test_campaign_resources()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

root = tempname;
mkdir(root);

cleanup = onCleanup(@()rmdir(root,'s'));

file = fullfile(root,'resource.bin');

fid = fopen(file,'wb');

assert(fid>=0);

fwrite(fid,uint8('abc'),'uint8');

fclose(fid);

paths = struct();

paths.originalSignals = file;
paths.fieldtrip = root;
paths.simTemplateDataset = fullfile(root,'missing.raw');

T = sc_campaignResources(paths,root);

assert(height(T)==3);

i = T.resource=="originalSignals";

expected = ...
    "ba7816bf8f01cfea414140de5dae2223" + ...
    "b00361a396177a9cb410ff61f20015ad";

assert(T.sha256(i)==expected);
assert(T.bytes(i)==3);

disp('PASS 1: Known SHA-256 test vector');

i = T.resource=="fieldtrip";

assert(T.kind(i)=="directory");
assert(T.status(i)=="path_recorded");

disp('PASS 2: Directory resource recorded');

i = T.resource=="simTemplateDataset";

assert(T.status(i)=="missing");

disp('PASS 3: Missing resource recorded');

fid = fopen(file,'ab');

assert(fid>=0);

fwrite(fid,uint8('d'),'uint8');

fclose(fid);

T2 = sc_campaignResources(paths,root);

i = T2.resource=="originalSignals";

assert(T2.sha256(i)~=expected);

disp('PASS 4: Resource mutation detected');

assert(isfile(fullfile(root,'resources.csv')));
assert(isfile(fullfile(root,'resources.mat')));

disp('PASS 5: Resource manifest persisted');

disp('ALL RESOURCE MANIFEST TESTS PASSED');

end
