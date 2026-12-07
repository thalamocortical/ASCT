function multar1mlt(mv)
% MULTAR1MLT  MULTAR1M writing its results to <data>mltout.mat.
%
%   multar1mlt(mv)
%
%   The computation, the windows and the result windows are those of
%   MULTAR1M; only the name of the output file differs.  This version is for
%   data whose names carry the marker 'mltin': the result of DANE_mltin.mat
%   goes to DANE_mltout.mat, the marker being replaced rather than a suffix
%   appended.  The last occurrence in the name is the one replaced, so a
%   directory called mltin does not interfere.
%
%   A data file whose name does not contain 'mltin' is an error - with no
%   marker to replace, the result would silently land under a different
%   convention.  Use MULTAR1M, or MV.OUTSUFFIX, for those.
%
%   Nothing else in MV is changed, and MV is a copy here, so the caller's
%   structure is left alone.
%
%   See also MULTAR1M, MOUT_NAME.
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

mv.outreplace={'mltin','mltout'};
multar1m(mv);
