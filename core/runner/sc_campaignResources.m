function T = sc_campaignResources(paths,recordRoot,hashDirectories)

if nargin < 3
    hashDirectories = false;
end
% Fingerprint declared file resources.
% Directory resources are inventoried separately.

keys = [
    "originalSignals"
    "simTemplateDataset"
    "simulationAnatomyRoot"
    "fieldtrip"
    "icaClassificationModel"
    "legacySimulationCode"
];

resource = strings(0,1);
location = strings(0,1);
kind = strings(0,1);
sha256 = strings(0,1);
bytes = zeros(0,1);
status = strings(0,1);

for k = 1:numel(keys)

    key = keys(k);

    if ~isfield(paths,char(key))
        continue
    end

    p = string(paths.(char(key)));

    if strlength(p)==0
        continue
    end

    resource(end+1,1) = key;

    j = java.io.File(char(p));

    location(end+1,1) = ...
        string(char(j.getCanonicalPath()));

    if isfile(p)

        d = dir(p);

        kind(end+1,1) = "file";
        bytes(end+1,1) = d.bytes;
        sha256(end+1,1) = localSHA256(p);
        status(end+1,1) = "fingerprinted";

    elseif isfolder(p)

        kind(end+1,1) = "directory";

        if hashDirectories

            fprintf('Fingerprinting directory: %s\n',p);

            [digest,inventory] = ...
                sc_campaignDirectoryFingerprint(p);

            bytes(end+1,1) = sum(inventory.bytes);
            sha256(end+1,1) = digest;
            status(end+1,1) = "fingerprinted";

            inventoryFile = fullfile( ...
                recordRoot, ...
                "resource_" + key + "_inventory.csv");

            writetable(inventory,inventoryFile);

        else

            bytes(end+1,1) = NaN;
            sha256(end+1,1) = "";
            status(end+1,1) = "path_recorded";

        end

    else

        kind(end+1,1) = "missing";
        bytes(end+1,1) = NaN;
        sha256(end+1,1) = "";
        status(end+1,1) = "missing";

    end

end

T = table(resource,location,kind,bytes,sha256,status);

writetable(T,fullfile(recordRoot,'resources.csv'));

save(fullfile(recordRoot,'resources.mat'),'T');

fprintf('ASCT RESOURCE MANIFEST | %d resources\n',height(T));

end

function digest = localSHA256(p)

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
