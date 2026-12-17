function modelFile = sc_resolveCampaignICA(paths,required)
% Resolve and fingerprint the ICA classification resource.

modelFile = "";

if ~required
    return
end

assert(isfield(paths,'icaClassificationModel') && ...
       isfield(paths,'icaClassificationSHA256'), ...
       'ASCT:Resources:MissingICAConfig', ...
       'Explicit ICA model and SHA-256 are required.');

p = string(paths.icaClassificationModel);
expected = lower(string(paths.icaClassificationSHA256));

assert(isscalar(p) && ~ismissing(p) && strlength(p)>0);
assert(isscalar(expected) && ~ismissing(expected));

assert(~isempty(regexp(char(expected), ...
    '^[0-9a-f]{64}$','once')), ...
    'ASCT:Resources:InvalidICAHash', ...
    'Expected a SHA-256 hexadecimal digest.');

j = java.io.File(char(p));

assert(j.isAbsolute(), ...
    'ASCT:Resources:RelativeICAPath', ...
    'ICA model requires an absolute path.');

modelFile = string(char(j.getCanonicalPath()));

assert(isfile(modelFile), ...
    'ASCT:Resources:MissingICAModel', ...
    'Missing ICA model: %s',modelFile);

[fid,msg] = fopen(char(modelFile),'rb');

assert(fid>=0,'ASCT:Resources:UnreadableICA', ...
    'Cannot read model: %s',msg);

guard = onCleanup(@()fclose(fid));

md = java.security.MessageDigest.getInstance('SHA-256');

while ~feof(fid)
    bytes = fread(fid,1024*1024,'*uint8');

    if ~isempty(bytes)
        md.update(typecast(bytes(:),'int8'));
    end
end

digest = typecast(md.digest(),'uint8');
actual = lower(string(reshape(dec2hex(digest,2).',1,[])));

assert(actual==expected, ...
    'ASCT:Resources:ICAChecksumMismatch', ...
    'ICA model checksum does not match configuration.');

vars = whos('-file',char(modelFile));

assert(all(ismember( ...
    {'IF_conv_model','IF_mlp_model'},{vars.name})), ...
    'ASCT:Resources:InvalidICAModel', ...
    'Expected CNN and MLP classification models.');

fprintf('ICA RESOURCE VERIFIED | %s\n',modelFile);
fprintf('SHA-256 | %s\n',actual);

end
