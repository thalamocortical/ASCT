function sc_campaignRNGCheckpoint(root,id,phase)

checkpointRoot = fullfile(root,'RNG');

if ~isfolder(checkpointRoot)
    mkdir(checkpointRoot);
end

id = string(id);
phase = string(phase);

assert(~isempty(regexp(char(id), ...
    '^[A-Za-z0-9_-]+$','once')));

assert(~isempty(regexp(char(phase), ...
    '^[A-Za-z0-9_-]+$','once')));

state = rng;

file = fullfile(checkpointRoot, ...
    id+"__"+phase+".mat");

assert(~isfile(file), ...
    'ASCT:RNG:CheckpointCollision', ...
    'RNG checkpoint already exists.');

save(file,'state','id','phase');

fprintf('ASCT RNG CHECKPOINT | %s | %s\n',id,phase);

end
