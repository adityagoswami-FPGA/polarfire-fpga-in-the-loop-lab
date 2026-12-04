function resolved = insideBuild(candidate)
%insideBuild - Reject paths outside the build tree and reparse points

cfg = fillab.config();
root = char(System.IO.Path.GetFullPath(char(cfg.Build)));
resolved = char(System.IO.Path.GetFullPath(char(candidate)));
if ~strcmpi(resolved,root) && ~startsWith(resolved,[root filesep],'IgnoreCase',true)
    error('fillab:OutsideBuild','Generated assets must remain inside this repository build tree.');
end
current = resolved;
while strlength(string(current)) >= strlength(string(root))
    if isfile(current) || isfolder(current)
        attributes = System.IO.File.GetAttributes(current);
        if bitand(int32(attributes),int32(System.IO.FileAttributes.ReparsePoint)) ~= 0
            error('fillab:ReparsePoint','Reparse points are not permitted in generated paths.');
        end
    end
    if strcmpi(current,root)
        break
    end
    current = fileparts(current);
end
end
