function test_campaign_ica_staging()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

root = tempname;
mkdir(root);

source = fullfile(root,'model.mat');

x = magic(5);

save(source,'x');

expected = sc_campaignFileSHA256(source);

A = fullfile(root,'A');
B = fullfile(root,'B');

mkdir(A);
mkdir(B);

[a,ra] = sc_campaignStageICA(source,expected,A);
[b,rb] = sc_campaignStageICA(source,expected,B);

assert(isfile(a) && isfile(b));
assert(a~=b);
assert(a~=string(source));

assert(sc_campaignFileSHA256(a)==expected);
assert(sc_campaignFileSHA256(b)==expected);

assert(ra.sha256==rb.sha256);

disp('PASS 1: Independent verified model copies');

try

    sc_campaignStageICA(source,expected,A);

    error('ASCT:Test:ExpectedRejection', ...
        'Expected staging collision rejection.');

catch ME

    assert(strcmp(ME.identifier, ...
        'ASCT:Resources:StagingCollision'));

end

disp('PASS 2: Staging collision rejected');

C = fullfile(root,'C');
mkdir(C);

try

    sc_campaignStageICA(source,repmat("0",1,1),C);

    error('ASCT:Test:ExpectedRejection', ...
        'Expected checksum rejection.');

catch ME

    assert(strcmp(ME.identifier, ...
        'ASCT:Resources:SourceChecksumMismatch'));

end

disp('PASS 3: Incorrect source checksum rejected');

x = zeros(5);

save(a,'x');

assert(sc_campaignFileSHA256(source)==expected);
assert(sc_campaignFileSHA256(b)==expected);
assert(sc_campaignFileSHA256(a)~=expected);

disp('PASS 4: Staged copy independent of source');

assert(isfile(fullfile(A,'ica_resource.csv')));
assert(isfile(fullfile(A,'ica_resource.mat')));

disp('PASS 5: Resource staging manifest persisted');

disp('ALL ICA STAGING TESTS PASSED');

end
