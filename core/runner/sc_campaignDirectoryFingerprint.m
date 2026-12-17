function [digest,inventory] = sc_campaignDirectoryFingerprint(root)
% Deterministic identity of directory content.
% Absolute paths and modification timestamps are excluded.

root = string(root);

assert(isfolder(root), ...
    'ASCT:Resources:MissingDirectory', ...
    'Directory does not exist: %s',root);

j = java.io.File(char(root));

root = string(char(j.getCanonicalPath()));

D = dir(fullfile(root,'**','*'));

D = D(~[D.isdir]);

n = numel(D);

relativePath = strings(n,1);
bytes = zeros(n,1);
sha256 = strings(n,1);

for k = 1:n

    p = string(fullfile(D(k).folder,D(k).name));

    relativePath(k) = replace( ...
        extractAfter(p,strlength(root)+1), ...
        string(filesep),"/");

    bytes(k) = D(k).bytes;

    sha256(k) = localFileSHA256(p);

end

inventory = table(relativePath,bytes,sha256);

inventory = sortrows(inventory,'relativePath');

md = java.security.MessageDigest.getInstance('SHA-256');

for k = 1:height(inventory)

    % JSON serialization avoids ambiguous path separators.
    record = jsonencode(struct( ...
        'path',char(inventory.relativePath(k)), ...
        'bytes',inventory.bytes(k), ...
        'sha256',char(inventory.sha256(k))));

    raw = unicode2native( ...
        [record char(10)],'UTF-8');

    md.update(typecast(uint8(raw(:)),'int8'));

end

raw = typecast(md.digest(),'uint8');

digest = lower(string(reshape(dec2hex(raw,2).',1,[])));

end

function digest = localFileSHA256(p)

[fid,msg] = fopen(char(p),'rb');

assert(fid>=0, ...
    'ASCT:Resources:UnreadableFile', ...
    'Cannot open %s: %s',p,msg);

guard = onCleanup(@()fclose(fid));

md = java.security.MessageDigest.getInstance('SHA-256');

while ~feof(fid)

    data = fread(fid,1024*1024,'*uint8');

    if ~isempty(data)

        md.update(typecast(data(:),'int8'));

    end

end

raw = typecast(md.digest(),'uint8');

digest = lower(string(reshape(dec2hex(raw,2).',1,[])));

end
