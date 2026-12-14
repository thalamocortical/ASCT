function scpath = sc_simulationAnatomyPath(rc, subject)
%SC_SIMULATIONANATOMYPATH Return validated precomputed anatomy for simulations.
%
% Simulation campaigns use precomputed individual anatomy. They must not run
% the interactive MRI realignment path used for real data. The root is supplied
% explicitly through rc.simulationAnatomyRoot.

arguments
    rc (1,1) struct
    subject (1,1) string
end

assert(isfield(rc,'simulationAnatomyRoot') && ...
       strlength(string(rc.simulationAnatomyRoot)) > 0, ...
    'ASCT:Simulation:MissingAnatomyRoot', ...
    ['Simulated data require rc.simulationAnatomyRoot pointing to a ' ...
     'prepared anatomy root.']);

root = string(rc.simulationAnatomyRoot);
assert(isfolder(root), ...
    'ASCT:Simulation:MissingAnatomyRoot', ...
    'Simulation anatomy root does not exist: %s', root);

scpath = fullfile(root, subject, "SC");
assert(isfolder(scpath), ...
    'ASCT:Simulation:MissingSubjectAnatomy', ...
    'Prepared simulation anatomy is missing: %s', scpath);

% STEP8 needs the head/source models. STEP9 needs the ACPC MRI/segmentation
% for the existing MNI-to-individual ROI warp. Requiring all four files here
% makes the anatomy package read-only during campaign execution.
required = [ ...
    "sourcemodel_indiv_acpc.mat"
    "headmodel_indiv_acpc.mat"
    "mri_acpc.mat"
    "mri_acpc_seg.mat"
];

for k = 1:numel(required)
    f = fullfile(scpath, required(k));
    assert(isfile(f), ...
        'ASCT:Simulation:IncompleteAnatomy', ...
        'Prepared simulation anatomy is missing %s', f);
end

scpath = char(scpath);
end
