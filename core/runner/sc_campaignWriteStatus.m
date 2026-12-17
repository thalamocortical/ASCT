function sc_campaignWriteStatus(root,status)
% Persist one valid JSON execution status document.

assert(isfolder(root), ...
    'ASCT:Provenance:MissingRecordRoot', ...
    'Execution record directory is missing.');

state = struct();

state.status = char(status);

state.updatedUTC = char(datetime( ...
    'now','TimeZone','UTC', ...
    'Format','yyyy-MM-dd HH:mm:ss'));

payload = jsonencode(state);

% Validate serialized content before writing.
decoded = jsondecode(payload);

assert(strcmp(decoded.status,char(status)));

destination = fullfile(root,'execution_status.json');

temporary = [tempname(root) '.json'];

[fid,msg] = fopen(temporary,'w');

assert(fid>=0, ...
    'ASCT:Provenance:StatusWriteFailed', ...
    '%s',msg);

fileGuard = onCleanup(@()fclose(fid));

fprintf(fid,'%s\n',payload);

clear fileGuard

[ok,msg] = movefile(temporary,destination,'f');

assert(ok, ...
    'ASCT:Provenance:StatusReplaceFailed', ...
    '%s',msg);

check = jsondecode(fileread(destination));

assert(strcmp(check.status,char(status)));

end
