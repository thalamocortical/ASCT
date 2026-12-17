function [staged,resource] = sc_campaignStageICA( ...
    source,expectedSHA256,recordRoot)

source = string(source);
expectedSHA256 = lower(string(expectedSHA256));

staged = "";

resource = struct();

if strlength(source)==0
    return
end

assert(isfile(source));

actualSHA256 = sc_campaignFileSHA256(source);

assert(actualSHA256==expectedSHA256, ...
    'ASCT:Resources:SourceChecksumMismatch', ...
    'ICA model checksum mismatch.');

destinationRoot = fullfile(recordRoot,'MODELS');

if ~isfolder(destinationRoot)
    mkdir(destinationRoot);
end

[~,name,extension] = fileparts(source);

staged = string(fullfile( ...
    destinationRoot,name+extension));

assert(~isfile(staged), ...
    'ASCT:Resources:StagingCollision', ...
    'ICA staging destination already exists.');

[ok,msg] = copyfile(source,staged);

assert(ok,'ASCT:Resources:CopyFailed','%s',msg);

stagedSHA256 = sc_campaignFileSHA256(staged);

assert(stagedSHA256==actualSHA256, ...
    'ASCT:Resources:StagedChecksumMismatch', ...
    'Staged ICA model differs from source.');

resource.source = source;
resource.staged = staged;
resource.sha256 = actualSHA256;

save(fullfile(recordRoot,'ica_resource.mat'), ...
    'resource');

T = struct2table(resource);

writetable(T,fullfile(recordRoot,'ica_resource.csv'));

fprintf('ASCT ICA RESOURCE STAGED | %s\n',staged);

end
