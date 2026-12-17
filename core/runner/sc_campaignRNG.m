function guard = sc_campaignRNG(seed)
% Set an explicit RNG seed and restore the caller's state.
% An empty seed preserves the current sequence.

previous = rng;

guard = onCleanup(@()rng(previous));

if isempty(seed)
    return
end

validateattributes(seed,{'numeric'}, ...
    {'scalar','integer','nonnegative','finite', ...
     '<=',double(intmax('uint32'))});

rng(double(seed),'twister');

fprintf('ASCT RNG INITIALIZED | seed=%u\n',seed);

end
