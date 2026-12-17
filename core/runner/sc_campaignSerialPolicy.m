function guard = sc_campaignSerialPolicy(useParallel)
% Preserve the caller's parallel runtime preferences.
% In serial mode, prevent implicit parallel pool creation.

validateattributes(useParallel, ...
    {'numeric','logical'}, ...
    {'scalar','integer','nonnegative','finite'});

guard = [];

if useParallel ~= 0
    return
end

assert(isempty(gcp('nocreate')), ...
    'ASCT:Runtime:ExistingParallelPool', ...
    'Serial campaign requires no active parallel pool.');

settings = parallel.Settings;

previous = settings.Pool.AutoCreate;

guard = onCleanup(@()localRestore(previous));

settings.Pool.AutoCreate = false;

assert(~settings.Pool.AutoCreate, ...
    'ASCT:Runtime:SerialPolicyFailed', ...
    'Could not disable automatic pool creation.');

fprintf('ASCT SERIAL POLICY ACTIVE\n');

end

function localRestore(previous)

settings = parallel.Settings;

settings.Pool.AutoCreate = previous;

end
