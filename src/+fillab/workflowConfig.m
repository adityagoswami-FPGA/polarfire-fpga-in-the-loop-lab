function workflow = workflowConfig()
%workflowConfig - Create a build-only Simulink FIL workflow configuration
%   WORKFLOW = workflowConfig() enables HDL and FIL generation while
%   disabling cosimulation. The active FIL tasks contain no programming task.
%   It does not execute a workflow or require connected hardware.
%
%   See also fillab.buildSimulink, hdlcoder.WorkflowConfig

cfg = fillab.config();
workflow = hdlcoder.WorkflowConfig('TargetWorkflow','FPGA-in-the-Loop', ...
    'SynthesisTool','Microchip Libero SoC');
workflow.clearAllTasks();
workflow.RunTaskGenerateRTLCodeAndTestbench = true;
workflow.RunTaskBuildFPGAInTheLoop = true;
workflow.RunTaskVerifyWithHDLCosimulation = false;
workflow.EnableFILSysObj = false;
workflow.RunExternalBuild = true;
workflow.ProjectFolder = fullfile(cfg.Build,'flow3');
workflow.IPAddress = char(cfg.BoardIP);
workflow.MACAddress = char(cfg.BoardMAC);
workflow.Connection = 'Ethernet';
end
