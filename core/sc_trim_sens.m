function senstrimmed = sc_trim_sens(chan_labels, chanstruct)
% Select channels and supplement missing metadata in digitized EEG locations.

if ischar(chanstruct) || (isstring(chanstruct) && isscalar(chanstruct))
    saved = load(chanstruct);
    if isfield(saved, 'sens')
        senstempl = saved.sens;
    else
        senstempl = saved.elec;
    end
else
    senstempl = chanstruct;
end

isEEG = isfield(senstempl, 'elecpos') && ~isfield(senstempl, 'coilpos');
if isEEG
    sensorFiducials = fiducialNames(senstempl.label);
    requestedFiducials = fiducialNames(chan_labels);
    senstempl = supplementEEGMetadata(senstempl, sensorFiducials);
end

senstrimmed.unit = senstempl.unit;
senstrimmed.type = senstempl.type;

for channel = 1:numel(chan_labels)
    sensor = find(strcmpi(chan_labels{channel}, senstempl.label), 1);
    if isempty(sensor) && isEEG && requestedFiducials(channel) ~= ""
        matches = find(sensorFiducials == requestedFiducials(channel));
        if isscalar(matches)
            sensor = matches;
        end
    end
    if isempty(sensor)
        continue
    end

    senstrimmed.label(channel,1) = senstempl.label(sensor);
    senstrimmed.chanpos(channel,:) = senstempl.chanpos(sensor,:);
    senstrimmed.chantype(channel,1) = senstempl.chantype(sensor);
    senstrimmed.chanunit(channel,1) = senstempl.chanunit(sensor);
    if isfield(senstempl, 'elecpos')
        senstrimmed.elecpos(channel,:) = senstempl.elecpos(sensor,:);
    end
    if isfield(senstempl, 'coilpos')
        senstrimmed.coilpos(channel,:) = senstempl.coilpos(sensor,:);
    end
    if isfield(senstempl, 'coilori')
        senstrimmed.coilori(channel,:) = senstempl.coilori(sensor,:);
    end
end
end


function sens = supplementEEGMetadata(sens, fiducials)
numSensors = numel(sens.label);
if ~isfield(sens, 'type') || isempty(sens.type) || strcmpi(sens.type, 'unknown')
    sens.type = 'eeg';
end

types = channelMetadata(sens, 'chantype', numSensors);
isFiducial = fiducials ~= "";
needsEEGType = strcmpi(types, 'unknown') & ~isFiducial;
if any(needsEEGType)
    types(needsEEGType & ismember(upper(strip(string(sens.label(:)))), eegLabels())) = "eeg";
end
% Anatomical fiducials can be mislabeled as EEG in older digitizations.
types(isFiducial) = "fid";
sens.chantype = cellstr(types);

units = channelMetadata(sens, 'chanunit', numSensors);
units(strcmpi(units, 'unknown') & strcmpi(types, 'eeg')) = "V";
sens.chanunit = cellstr(units);
end


function metadata = channelMetadata(sens, field, numSensors)
metadata = repmat("unknown", numSensors, 1);
if isfield(sens, field)
    values = sens.(field);
    if iscell(values)
        values(cellfun(@isempty, values)) = {''};
    end
    values = strip(string(values));
    count = min(numel(values), numSensors);
    metadata(1:count) = values(1:count);
    metadata(ismissing(metadata)) = "unknown";
    metadata(metadata == "") = "unknown";
end
end


function labels = eegLabels()
persistent standardLabels
if isempty(standardLabels)
    dictionary = fullfile(fileparts(mfilename('fullpath')), ...
        'MNE_functions', 'layouts', 'standard_1005.elc');
    if ~isfile(dictionary)
        dictionary = which('standard_1005.elc');
    end
    lines = strip(splitlines(string(fileread(dictionary))));
    firstLabel = find(strcmpi(lines, 'Labels'), 1) + 1;
    standardLabels = upper(lines(firstLabel:end));
end
labels = standardLabels;
end


function names = fiducialNames(labels)
labels = regexprep(lower(string(labels(:))), '[\s_-]+', '');
names = strings(size(labels));
names(ismember(labels, ["nas", "nasion", "nz"])) = "nas";
names(ismember(labels, ["lpa", "ilpa", "leftpreauricular"])) = "lpa";
names(ismember(labels, ["rpa", "irpa", "rightpreauricular"])) = "rpa";
names(ismember(labels, ["inion", "in"])) = "inion";
end
