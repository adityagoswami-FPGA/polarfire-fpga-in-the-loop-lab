function goldenFile = captureGolden()
%captureGolden - Capture aligned fixed-point vectors from the staged model
%   goldenFile = captureGolden() simulates the acquired example with
%   temporary logging overrides and saves the full contiguous reference.
%   The saved model and any original working model are not modified.
%
%   See also fillab.prepareExample, fillab.verify

cfg = fillab.config();
model = 'fil_pid';
modelFile = insideBuild(fullfile(cfg.Example,[model '.slx']));
if ~isfile(modelFile)
    error('fillab:MissingExample','Run fillab.prepareExample first.');
end
if ~bdIsLoaded(model) || ~strcmpi(get_param(model,'FileName'),modelFile)
    error('fillab:ModelConflict', ...
        'Open the acquired build/example/fil_pid.slx for inspection before capturing.');
end
if strcmp(get_param(model,'Dirty'),'on')
    error('fillab:UnsavedReference', ...
        'The acquired reference has unsaved changes. Reload its saved working copy before capture.');
end
controller = Simulink.ID.getFullName([model ':92']);
if get_param(controller,'BlockType') ~= "SubSystem"
    error('fillab:ExampleLayout','The acquired Controller is not the expected subsystem.');
end
ports = get_param(controller,'PortHandles');
sourcePorts = get_param(get_param(ports.Inport(1),'Line'),'SrcPortHandle');
inputOwner = get_param(sourcePorts,'Parent');
inputIndex = get_param(sourcePorts,'PortNumber');
logging = Simulink.SimulationData.ModelLoggingInfo(model);
logging.LoggingMode = 'OverrideSignals';
logging.LogAsSpecifiedByModels = {};
inputLogging = Simulink.SimulationData.SignalLoggingInfo(inputOwner,inputIndex);
inputLogging.LoggingInfo.DataLogging = true;
inputLogging.LoggingInfo.NameMode = true;
inputLogging.LoggingInfo.LoggingName = 'pid_error';
inputLogging.LoggingInfo.DecimateData = false;
inputLogging.LoggingInfo.LimitDataPoints = false;
outputLogging = Simulink.SimulationData.SignalLoggingInfo(controller,1);
outputLogging.LoggingInfo.DataLogging = true;
outputLogging.LoggingInfo.NameMode = true;
outputLogging.LoggingInfo.LoggingName = 'pid_control';
outputLogging.LoggingInfo.DecimateData = false;
outputLogging.LoggingInfo.LimitDataPoints = false;
logging.Signals = [inputLogging outputLogging];
in = Simulink.SimulationInput(model);
in = in.setModelParameter('StopTime','30', ...
    'SignalLogging','on','SignalLoggingName','logsout', ...
    'ReturnWorkspaceOutputs','on','DataLoggingOverride',logging);
out = sim(in);
inputSignal = out.logsout.getElement('pid_error').Values;
outputSignal = out.logsout.getElement('pid_control').Values;
if ~isequal(inputSignal.Time,outputSignal.Time)
    error('fillab:TimestampAlignment','Input and output reference timestamps differ.');
end
inputData = inputSignal.Data(:);
reference = outputSignal.Data(:);
if ~isfi(inputData) || ~isfi(reference)
    error('fillab:ReferenceType','The shipped reference must retain its fi data types.');
end
inputType = numerictype(inputData);
outputType = numerictype(reference);
if ~inputType.SignednessBool || inputType.WordLength ~= 32 || ...
        inputType.FractionLength ~= 16 || ~outputType.SignednessBool || ...
        outputType.WordLength ~= 32 || outputType.FractionLength ~= 28
    error('fillab:ReferenceType','The acquired controller numerical types differ from the expected baseline.');
end
if numel(inputData) ~= numel(reference) || isempty(reference)
    error('fillab:SampleCount','Golden reference sample counts are invalid.');
end
golden = struct('Input',inputData,'Reference',reference,'Time',inputSignal.Time, ...
    'Release',string(version('-release')),'ModelFile',get_param(model,'FileName'), ...
    'ModelSHA256',fileHash(modelFile), ...
    'ResetAssumption',"DUT histories reset to zero before the first sample");
goldenFile = insideBuild(fullfile(cfg.Build,'flow2_golden.mat'));
save(goldenFile,'golden');
fprintf('Captured %d aligned samples; this is simulation, not a hardware PASS.\n',numel(reference));
end
