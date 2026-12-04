function result = verify(flow, options)
%VERIFY - Replay a contiguous prefix from confirmed fresh FPGA state
%   RESULT = VERIFY(FLOW,FreshStateConfirmed=true) streams up to 2000
%   samples through the selected imported or matlab FIL System object.
%   It never programs hardware and never falls back to a floating reference.
%
%   RESULT = VERIFY(...,MaxSamples=N) also selects a contiguous prefix.
%   The caller must confirm the DUT histories were reset before that prefix.
%
%   See also fillab.program, fillab.compare

arguments
    flow {mustBeTextScalar, mustBeMember(flow,{'imported','matlab'})}
    options.FreshStateConfirmed (1,1) {mustBeA(options.FreshStateConfirmed,'logical')} = false
    options.MaxSamples (1,1) {mustBeNumeric, mustBeReal, mustBeFinite, ...
        mustBePositive, mustBeInteger} = 2000
end
if ~options.FreshStateConfirmed
    error('fillab:FreshStateConfirmation', ...
        'Confirm fresh FPGA DUT state before replay. release is not a hardware reset.');
end
fillab.preflight(RequireBuild=true);
fillab.validateBuild(flow);
cfg = fillab.config();
if string(flow) == "imported"
    goldenFile = insideBuild(fullfile(cfg.Build,'flow2_golden.mat'));
    if ~isfile(goldenFile)
        error('fillab:MissingGolden','Run fillab.captureGolden before hardware verification.');
    end
    data = load(goldenFile,'golden');
    modelFile = insideBuild(fullfile(cfg.Example,'fil_pid.slx'));
    if ~strcmp(data.golden.ModelSHA256,fileHash(modelFile))
        error('fillab:ReferenceProvenance', ...
            'The staged model changed after reference capture. Capture a new reference.');
    end
    count = min(options.MaxSamples,numel(data.golden.Input));
    stimulus = data.golden.Input(1:count);
    reference = data.golden.Reference(1:count);
else
    folder = flowDirectory(flow);
    files = dir(fullfile(folder,'**','pid_controller_fixpt.m'));
    if numel(files) ~= 1
        error('fillab:MissingFixedPointTwin', ...
            'Exactly one generated fixed-point counterpart is required; floating fallback is forbidden.');
    end
    twin = insideBuild(fullfile(files.folder,files.name));
    originalPath = path;
    pathCleanup = onCleanup(@() path(originalPath));
    addpath(fileparts(twin));
    if ~strcmpi(which('pid_controller_fixpt'),twin)
        error('fillab:TwinConflict','A conflicting fixed-point counterpart is on the path.');
    end
    clear pid_controller_fixpt
    stimulus = fillab.pidStimulus();
    count = min(options.MaxSamples,numel(stimulus));
    stimulus = stimulus(1:count);
    reference = repmat(pid_controller_fixpt(stimulus(1)),count,1);
    for index = 2:count
        reference(index) = pid_controller_fixpt(stimulus(index));
    end
end
object = filObject(flow);
cleanup = onCleanup(@() release(object));
object.Connection = char('UDP',char(cfg.BoardIP),char(cfg.BoardMAC));
hardware = object(stimulus(:));
result = fillab.compare(reference,hardware);
result.Release = string(version('-release'));
result.Flow = string(flow);
resultFile = insideBuild(fullfile(flowDirectory(flow),'verification_result.mat'));
save(resultFile,'result');
end
