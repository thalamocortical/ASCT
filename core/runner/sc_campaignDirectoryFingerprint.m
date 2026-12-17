function [digest,inventory] = sc_campaignDirectoryFingerprint(root)
% Fingerprint regular files without following symbolic links.
% Symbolic links are recorded explicitly, including dangling links.

assert(isfolder(root), ...
    'ASCT:Resources:MissingDirectory', ...
    'Directory does not exist: %s',root);

j = java.io.File(char(root));

root = string(char(j.getCanonicalPath()));

inventory = localWalk(root,"");

inventory = sortrows(inventory,'relativePath');

md = java.security.MessageDigest.getInstance('SHA-256');

for k = 1:height(inventory)

    record = jsonencode(struct( ...
        'path',char(inventory.relativePath(k)), ...
        'kind',char(inventory.kind(k)), ...
        'bytes',inventory.bytes(k), ...
        'sha256',char(inventory.sha256(k)), ...
        'linkTarget',char(inventory.linkTarget(k))));

    raw = unicode2native( ...
        [record char(10)],'UTF-8');

    md.update(typecast(uint8(raw(:)),'int8'));

end

raw = typecast(md.digest(),'uint8');

digest = lower(string(reshape(dec2hex(raw,2).',1,[])));

end

function T = localWalk(root,prefix)

T = table( ...
    strings(0,1),zeros(0,1),strings(0,1), ...
    strings(0,1),strings(0,1), ...
    'VariableNames', ...
    {'relativePath','bytes','sha256','kind','linkTarget'});

directory = java.io.File(char(root));

children = directory.listFiles();

assert(~isempty(children) || directory.canRead(), ...
    'ASCT:Resources:UnreadableDirectory', ...
    'Cannot enumerate directory: %s',root);

for k = 1:numel(children)

    child = children(k);

    name = string(char(child.getName()));

    p = string(char(child.getAbsolutePath()));

    if strlength(prefix)==0
        relative = name;
    else
        relative = prefix+"/"+name;
    end

    jp = child.toPath();

    if javaMethod('isSymbolicLink', ...
            'java.nio.file.Files',jp)

        targetPath = javaMethod('readSymbolicLink', ...
            'java.nio.file.Files',jp);

        target = string(char(targetPath.toString()));

        kind = "symlink";

        if ~child.exists()
            kind = "broken_symlink";
        end

        row = table(relative,0,"",kind,target, ...
            'VariableNames',T.Properties.VariableNames);

        T = [T;row];

        fprintf('ASCT RESOURCE LINK | %s | %s | %s\n', ...
            kind,relative,target);

    elseif child.isDirectory()

        row = table(relative,0,"","directory","", ...
            'VariableNames',T.Properties.VariableNames);

        T = [T;row];

        nested = localWalk(p,relative);

        T = [T;nested];

    elseif child.isFile()

        bytes = double(child.length());

        sha256 = sc_campaignFileSHA256(p);

        row = table(relative,bytes,sha256,"file","", ...
            'VariableNames',T.Properties.VariableNames);

        T = [T;row];

    else

        error('ASCT:Resources:UnsupportedEntry', ...
            'Unsupported directory entry: %s',p);

    end

end

end
