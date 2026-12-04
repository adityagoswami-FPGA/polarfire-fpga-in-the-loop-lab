function object = filObject(flow)
%filObject - Instantiate only a generated FIL class inside the build tree

folder = flowDirectory(flow);
if string(flow) == "imported"
    className = 'Controller_fil';
else
    className = 'pid_controller_fixpt_fil';
end
files = dir(fullfile(folder,'**',[className '.m']));
if numel(files) ~= 1
    error('fillab:GeneratedClass','Exactly one generated %s.m is required under the flow directory.',className);
end
file = insideBuild(fullfile(files.folder,files.name));
location = fileparts(file);
originalPath = path;
pathCleanup = onCleanup(@() path(originalPath));
addpath(location);
if ~strcmpi(which(className),file)
    error('fillab:ClassConflict','A conflicting generated class is already on the path.');
end
constructor = str2func(className);
object = constructor();
if ~isa(object,'hdlverifier.FILSimulation')
    error('fillab:GeneratedClass','The generated class is not a FILSimulation object.');
end
insideBuild(object.FPGAProgrammingFile);
end
