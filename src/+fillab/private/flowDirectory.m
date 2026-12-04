function output = flowDirectory(flow)
%flowDirectory - Resolve the two generated System object workflow folders

cfg = fillab.config();
switch string(flow)
    case "imported"
        output = fullfile(cfg.Build,'flow2');
    case "matlab"
        output = fullfile(cfg.Build,'flow4');
    otherwise
        error('fillab:Flow','System object flow must be imported or matlab.');
end
output = insideBuild(output);
end
