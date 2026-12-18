function varargout = sc_ft_volumerealign(cfg, varargin)
% SC_FT_VOLUMEREALIGN Run ASCT's fixed viewer with standard FieldTrip markers.
if isempty(cfg)
    cfg = struct();
end
cfg.asctIncludeInion = false;
[varargout{1:nargout}] = sc_volumerealign4(cfg, varargin{:});
end
