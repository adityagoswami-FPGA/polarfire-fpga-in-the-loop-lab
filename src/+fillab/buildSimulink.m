function output = buildSimulink()
%buildSimulink - Run the Simulink FIL workflow with device programming off
%   OUTPUT = buildSimulink() builds the staged Controller subsystem into
%   a new build/flow3 directory. It does not run the generated FIL model.
%
%   See also fillab.captureGolden, hdlcoder.runWorkflow

fillab.preflight(RequireBuild=true);
cfg = fillab.config();
output = insideBuild(fullfile(cfg.Build,'flow3'));
if isfolder(output)
    error('fillab:ExistingBuild','The flow3 output exists; use a fresh build tree.');
end
[model, wasLoaded] = stagedModel();
if ~wasLoaded
    cleanup = onCleanup(@() close_system(model,0));
end
hdlsetuptoolpath('ToolName','Microchip Libero SoC','ToolPath',char(cfg.LiberoExe));
controller = Simulink.ID.getFullName([model ':92']);
hdlset_param(model,'HDLSubsystem',controller, ...
    'TargetDirectory',fullfile(output,'hdlsrc'),'TargetLanguage','VHDL', ...
    'Workflow','FPGA-in-the-Loop','TargetPlatform',char(cfg.BoardName), ...
    'SynthesisTool','Microchip Libero SoC','SynthesisToolChipFamily','PolarFire', ...
    'SynthesisToolDeviceName','MPF300TS','SynthesisToolPackageName','FCG1152', ...
    'SynthesisToolSpeedValue','-1','TargetFrequency',25);
workflow = fillab.workflowConfig();
workflow.validate();
hdlcoder.runWorkflow(controller,workflow);
fprintf('Flow 3 workflow returned. Review implementation and timing reports before programming.\n');
end
