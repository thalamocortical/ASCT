function info = sc_prepareSimulationAnatomy(simFolder, anatomyRoot, subject)
%SC_PREPARESIMULATIONANATOMY Deprecated compatibility wrapper.
%
% Simulation anatomy is now read-only and referenced directly through
% rc.simulationAnatomyRoot. No symlink or copy is created in the scenario.

arguments
    simFolder (1,1) string
    anatomyRoot (1,1) string
    subject (1,1) string = "mrtlne88_0101"
end

warning('ASCT:DeprecatedSimulationAnatomyPreparation', ...
    ['sc_prepareSimulationAnatomy is deprecated. Use ' ...
     'sc_validateSimulationAnatomy instead.']);

info = sc_validateSimulationAnatomy(anatomyRoot, subject);
end
