function savname=mout_name(mv)
% MOUT_NAME  Name of the file the results of a run are written to.
%
%   savname=mout_name(mv)
%
%   The name is the name of the data file with a suffix appended:
%
%     '_mout.mat'    by default, the suffix MMULTAR has always used
%     mv.outsuffix   when that field is present and not empty
%
%   mv.outreplace = {from,to} builds the name differently: the LAST occurrence
%   of FROM in the name of the data file is replaced by TO, and nothing is
%   appended.  This is for data whose names already carry a marker - the file
%   DANE_mltin.mat with {'mltin','mltout'} gives DANE_mltout.mat, not
%   DANE_mltin.matmltout.mat.  It takes precedence over OUTSUFFIX, and it is
%   an error when the name does not contain FROM: the result name of that run
%   would silently follow a different convention.
%
%   The suffix is taken literally, so it carries its own separator and
%   extension: 'mltout.mat' gives <data>mltout.mat, '_mout.mat' gives
%   <data>_mout.mat.
%
%   Keeping the rule in one place means that a second, parallel set of result
%   files needs no second copy of MULTAR1M - MULTAR1MLT only sets the field
%   and calls it.  MV without the field behaves exactly as before, so files
%   written by older runs and by the GUI keep their names.
%
%   See also MULTAR1M, MULTAR1MLT.
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

if isfield(mv,'outreplace') && ~isempty(mv.outreplace)
    r=mv.outreplace;
    if ~iscell(r) || numel(r)~=2 || ~ischar(r{1}) || ~ischar(r{2}) || isempty(r{1})
        error('mout_name:badReplace',...
            'mv.outreplace must be a cell array of two strings, {from,to}');
    end
    k=strfind(mv.fname,r{1});
    if isempty(k)
        error('mout_name:markerNotFound',...
            ['the name of the data file ("%s") does not contain "%s", ' ...
             'so the name of the result file cannot be built from it'],...
            mv.fname,r{1});
    end
    k=k(end);   % the last occurrence: a directory may carry the marker too
    savname=[mv.fname(1:k-1) r{2} mv.fname(k+length(r{1}):end)];
    return
end

sfx='_mout.mat';
if isfield(mv,'outsuffix') && ~isempty(mv.outsuffix)
    if ~ischar(mv.outsuffix)
        error('mout_name:badSuffix','mv.outsuffix must be a string, not %s',class(mv.outsuffix));
    end
    sfx=mv.outsuffix;
end
savname=[mv.fname sfx];
