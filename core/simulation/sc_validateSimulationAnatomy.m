function info = sc_validateSimulationAnatomy(anatomyRoot, subject)
%SC_VALIDATESIMULATIONANATOMY Validate the read-only simulation anatomy pack.

arguments
    anatomyRoot (1,1) string
    subject (1,1) string
end

rc = struct('simulationAnatomyRoot', anatomyRoot);
scpath = string(sc_simulationAnatomyPath(rc, subject));

info = struct();
info.root = anatomyRoot;
info.subject = subject;
info.scFolder = scpath;
end
