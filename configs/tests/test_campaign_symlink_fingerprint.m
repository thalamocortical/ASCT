function test_campaign_symlink_fingerprint()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

root = tempname;
mkdir(root);

guard = onCleanup(@()rmdir(root,'s'));

fid = fopen(fullfile(root,'data.bin'),'wb');
assert(fid>=0);
fwrite(fid,uint8('abc'),'uint8');
fclose(fid);

old = pwd;
cwdGuard = onCleanup(@()cd(old));

cd(root);

assert(system('ln -s data.bin valid_link')==0);
assert(system('ln -s missing.bin broken_link')==0);
assert(system('ln -s . cyclic_link')==0);

cd(old);
clear cwdGuard

[d1,T] = sc_campaignDirectoryFingerprint(root);

assert(strlength(d1)==64);
assert(height(T)==4);

assert(T.kind(T.relativePath=="data.bin")=="file");

assert(T.kind(T.relativePath=="valid_link")=="symlink");

assert(T.kind(T.relativePath=="broken_link") ...
    =="broken_symlink");

assert(T.kind(T.relativePath=="cyclic_link")=="symlink");

assert(T.linkTarget(T.relativePath=="broken_link") ...
    =="missing.bin");

assert(T.linkTarget(T.relativePath=="cyclic_link")==".");
assert(sum(T.bytes)==3);

disp('PASS 1: Regular and symbolic entries classified');

[d2,T2] = sc_campaignDirectoryFingerprint(root);

assert(d1==d2);
assert(isequaln(T,T2));

disp('PASS 2: Symbolic link fingerprint deterministic');

% A cyclic link must not trigger recursive traversal.
assert(height(T2)==4);

disp('PASS 3: Cyclic directory link not traversed');

disp('ALL SYMLINK FINGERPRINT TESTS PASSED');

end
