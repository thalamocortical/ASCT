function [mx,my]=multigraph_margin(ax,lw,allow,cellx,celly)
% MULTIGRAPH_MARGIN  Half width of the grid lines, in data units.
%
%   [mx,my]=multigraph_margin(ax,lw,allow,cellx,celly)
%
%   The lines separating the cells of a composite plot (AMULTIGRAPH,
%   A2MULTIGRAPH, AMULTIPCOLOR, AMULTIPCOLOR3) are drawn in points and centred
%   on the cell boundary, so each of them covers half of its width on both
%   sides of that boundary.  A component plot that fills its cell exactly
%   therefore loses its edges under the lines.  The cells have to be inset by
%   half a line width, which this function converts from points into data
%   units.
%
%   ax           - axes holding the grid
%   lw           - width of the grid lines in points (default 1)
%   allow        - clearance left between the drawing and the line, in points,
%                  on top of the half line width that is geometrically
%                  necessary (default 0.25).  Zero makes the drawing end
%                  exactly at the edge of the line, with no visible gap; raise
%                  it to separate the two.
%   cellx,celly  - size of one cell in data units (default 1 1).  The margin is
%                  capped at a fifth of a cell, so that a very small axes
%                  cannot squeeze the drawings out of existence, and falls back
%                  to 1%% of a cell when the size of the axes cannot be read
%                  (no figure yet, zero size).
%   mx,my        - margin to leave free on each side of a cell, in data units
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

if nargin<2 || isempty(lw),    lw=1;      end
if nargin<3 || isempty(allow), allow=0.25; end  % margines wykres-linia
if nargin<4 || isempty(cellx), cellx=1;   end
if nargin<5 || isempty(celly), celly=1;   end

m=lw/2+allow;

xl=get(ax,'XLim');
yl=get(ax,'YLim');
ou=get(ax,'Units');
set(ax,'Units','points');
apos=get(ax,'Position');
set(ax,'Units',ou);

if apos(3)>0 && apos(4)>0
    mx=m/apos(3)*(xl(2)-xl(1));
    my=m/apos(4)*(yl(2)-yl(1));
else
    mx=0.01*cellx;
    my=0.01*celly;
end

mx=min(mx,0.2*cellx);
my=min(my,0.2*celly);
