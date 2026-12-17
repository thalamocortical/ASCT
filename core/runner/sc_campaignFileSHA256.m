function digest = sc_campaignFileSHA256(p)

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
