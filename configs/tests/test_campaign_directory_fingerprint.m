function test_campaign_directory_fingerprint()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

root = tempname;
mkdir(root);

cleanup = onCleanup(@()rmdir(root,'s'));

A = fullfile(root,'A');
B = fullfile(root,'B');

mkdir(A);
mkdir(B);

mkdir(fullfile(A,'nested'));
mkdir(fullfile(B,'nested'));

localWrite(fullfile(A,'a.bin'),'abc');
localWrite(fullfile(A,'nested','b.bin'),'def');

% Reverse creation order deliberately.
localWrite(fullfile(B,'nested','b.bin'),'def');
localWrite(fullfile(B,'a.bin'),'abc');

[dA,tA] = sc_campaignDirectoryFingerprint(A);
[dB,tB] = sc_campaignDirectoryFingerprint(B);

assert(dA==dB);
assert(isequaln(tA,tB));
assert(strlength(dA)==64);

disp('PASS 1: Independent directory identity');

%% Repeated fingerprint

[dRepeat,tRepeat] = sc_campaignDirectoryFingerprint(A);

assert(dA==dRepeat);
assert(isequaln(tA,tRepeat));

disp('PASS 2: Deterministic fingerprint');

%% Modified content

localWrite(fullfile(B,'a.bin'),'abd');

dModified = sc_campaignDirectoryFingerprint(B);

assert(dModified~=dA);

disp('PASS 3: Modified file detected');

localWrite(fullfile(B,'a.bin'),'abc');

%% Added file

localWrite(fullfile(B,'additional.bin'),'extra');

dAdded = sc_campaignDirectoryFingerprint(B);

assert(dAdded~=dA);

delete(fullfile(B,'additional.bin'));

disp('PASS 4: Added file detected');

%% Deleted file

delete(fullfile(B,'nested','b.bin'));

dDeleted = sc_campaignDirectoryFingerprint(B);

assert(dDeleted~=dA);

disp('PASS 5: Removed file detected');

%% Restore directory

localWrite(fullfile(B,'nested','b.bin'),'def');

assert(sc_campaignDirectoryFingerprint(B)==dA);

disp('PASS 6: Restored directory identity');

%% Manifest integration

recordRoot = fullfile(root,'records');
mkdir(recordRoot);

paths = struct();
paths.fieldtrip = A;

T = sc_campaignResources(paths,recordRoot,true);

assert(height(T)==1);
assert(T.sha256==dA);
assert(T.status=="fingerprinted");
assert(T.bytes==6);

assert(isfile(fullfile( ...
    recordRoot,'resource_fieldtrip_inventory.csv')));

disp('PASS 7: Directory manifest persisted');

disp('ALL DIRECTORY FINGERPRINT TESTS PASSED');

end

function localWrite(p,content)

fid = fopen(p,'wb');

assert(fid>=0);

guard = onCleanup(@()fclose(fid));

fwrite(fid,uint8(content),'uint8');

end
