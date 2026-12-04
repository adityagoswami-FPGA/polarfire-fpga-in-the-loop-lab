function modelFile = prepareExample(options)
%prepareExample - Acquire the official PID example into ignored build output
%   modelFile = prepareExample() acquires the official PID example and
%   loads its fil_pid.slx model for inspection, without running a simulation.
%
%   modelFile = prepareExample(ExampleID=ID) also selects an official
%   example identifier. It never falls back to an original working folder.
%
%   See also openExample, fillab.captureGolden

arguments
    options.ExampleID {mustBeTextScalar} = ...
        'hdlcoder/VerifyHDLImplementationOfPIDControllerUsingFPGAintheLoopExample'
end
cfg = fillab.config();
target = insideBuild(cfg.Example);
modelFile = fullfile(target,'fil_pid.slx');
if bdIsLoaded('fil_pid')
    current = get_param('fil_pid','FileName');
    if ~strcmpi(current,modelFile)
        error('fillab:ModelConflict', ...
            'A different fil_pid model is loaded. No existing model was closed or changed.');
    end
end
if isfolder(target)
    error('fillab:ExistingExample', ...
        'Example output already exists. Review it or use a fresh repository build tree.');
end
mkdir(target)
workingDirectory = pwd;
originalPath = path;
cleanup = onCleanup(@() restoreSession(workingDirectory,originalPath));
openExample(char(options.ExampleID),workDir=target);
if ~isfile(modelFile)
    error('fillab:ExampleLayout', ...
        'The downloaded example does not contain fil_pid.slx. No original-project fallback was used.');
end
insideBuild(modelFile);
[model, ~] = stagedModel();
% Mark only the acquired working copy; overrides cannot add unmarked signals.
ports = get_param(Simulink.ID.getFullName([model ':92']),'PortHandles');
inputLine = get_param(ports.Inport(1),'Line');
inputPort = get_param(inputLine,'SrcPortHandle');
set_param(inputPort,'DataLogging','on','DataLoggingNameMode','Custom', ...
    'DataLoggingName','pid_error');
set_param(ports.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom', ...
    'DataLoggingName','pid_control');
save_system(model,modelFile);
if bdIsLoaded('fil_pid') && ~strcmpi(get_param('fil_pid','FileName'),modelFile)
    error('fillab:ModelConflict','Example acquisition loaded an unexpected model.');
end
fprintf('Official example acquired under build/example; vendor assets remain untracked.\n');
end

function restoreSession(folder, searchPath)
cd(folder)
path(searchPath)
end
