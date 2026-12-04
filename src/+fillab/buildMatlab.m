function output = buildMatlab(options)
%buildMatlab - Convert the MATLAB PID to HDL without hardware simulation
%   OUTPUT = buildMatlab() generates fixed-point code and HDL under
%   build/flow4. It does not build a FIL transport or programming file.
%
%   OUTPUT = buildMatlab(BuildFIL=true) also requests native MATLAB FIL
%   generation. Automatic FIL simulation remains explicitly disabled.
%
%   See also pid_controller_tb, fillab.verify

arguments
    options.BuildFIL (1,1) {mustBeA(options.BuildFIL,'logical')} = false
end
report = fillab.preflight(RequireBuild=options.BuildFIL);
if ~report.HDLCoder || ~report.FixedPointDesigner || ...
        report.Compiler == "not configured"
    error('fillab:CodegenPrerequisites', ...
        'HDL Coder, Fixed-Point Designer, and a supported configured C++ compiler are required.');
end
cfg = fillab.config();
output = flowDirectory('matlab');
if isfolder(output)
    error('fillab:ExistingBuild','The flow4 output exists; use a fresh build tree.');
end
mkdir(output)
workingDirectory = pwd;
cleanup = onCleanup(@() cd(workingDirectory));
cd(output)
pid_controller_tb();
fixed = coder.config('fixpt');
fixed.TestBenchName = 'pid_controller_tb';
fixed.DefaultWordLength = 32;
fixed.TestNumerics = true;
fixed.LaunchNumericTypesReport = false;
hdl = coder.config('hdl');
hdl.TestBenchName = 'pid_controller_tb';
hdl.TargetLanguage = 'VHDL';
hdl.GenerateHDLTestBench = false;
hdl.GenerateFILTestBench = options.BuildFIL;
hdl.SimulateFILTestBench = false;
hdl.FILLogOutputs = true;
if options.BuildFIL
    hdlsetuptoolpath('ToolName','Microchip Libero SoC','ToolPath',char(cfg.LiberoExe));
    hdl.FILBoardName = char(cfg.BoardName);
    hdl.FILConnection = 'Ethernet';
    hdl.FILBoardIPAddress = char(cfg.BoardIP);
    hdl.FILBoardMACAddress = char(cfg.BoardMAC);
end
codegen('-float2fixed',fixed,'-config',hdl,'pid_controller');
fprintf('MATLAB generation returned. Inspect conversion/build reports; no hardware run was requested.\n');
end
