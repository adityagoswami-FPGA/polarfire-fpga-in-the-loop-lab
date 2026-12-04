function report = preflight(options)
%PREFLIGHT - Check the selected MATLAB and FIL prerequisites without changes
%   REPORT = PREFLIGHT() reports software and board-package availability.
%
%   REPORT = PREFLIGHT(RequireBuild=true) also raises an error if a required
%   dependency is missing. It never installs software or accesses a board.
%
%   See also fillab.config, fillab.buildSimulink

arguments
    options.RequireBuild (1,1) {mustBeA(options.RequireBuild,'logical')} = false
end
cfg = fillab.config();
report.Release = string(version('-release'));
report.MATLABVersion = string(version);
report.LiberoExe = cfg.LiberoExe;
report.LiberoVersion = "not probed";
report.Libero2025_1 = false;
receipt = fullfile(cfg.Build,'toolchain','libero_version.txt');
if isfile(cfg.LiberoExe) && isfile(receipt)
    lines = splitlines(string(fileread(receipt)));
    if numel(lines) >= 2 && strcmpi( ...
            char(System.IO.Path.GetFullPath(char(strtrim(lines(2))))), ...
            char(System.IO.Path.GetFullPath(char(cfg.LiberoExe))))
        report.LiberoVersion = strtrim(lines(1));
        report.Libero2025_1 = startsWith(report.LiberoVersion,'2025.1');
    end
end
report.HDLCoder = license('test','Simulink_HDL_Coder');
report.HDLVerifier = license('test','EDA_Simulator_Link');
report.FixedPointDesigner = license('test','Fixed_Point_Toolbox');
report.MicrochipSupportPackage = false;
report.SupportPackageRoot = "";
report.SupportPackages = strings(0,1);
packages = matlabshared.supportpkg.getInstalled;
if ~isempty(packages)
    report.SupportPackages = string({packages.Name}).';
    report.MicrochipSupportPackage = any(contains(report.SupportPackages, ...
        'Microchip','IgnoreCase',true) & ...
        contains(report.SupportPackages,'FPGA','IgnoreCase',true));
    report.SupportPackageRoot = string(matlabshared.supportpkg.getSupportPackageRoot);
end
compilers = mex.getCompilerConfigurations('C++','Selected');
report.Compiler = "not configured";
if ~isempty(compilers)
    report.Compiler = string(compilers(1).Name);
end
report.BuildReady = report.Release == "2026b" && report.Libero2025_1 && ...
    report.HDLCoder && report.HDLVerifier && report.FixedPointDesigner && ...
    report.MicrochipSupportPackage && ~isempty(compilers);
disp(report)
if options.RequireBuild && ~report.BuildReady
    error('fillab:Prerequisites', ...
        ['Build prerequisites are incomplete. Use R2026b, Libero 2025.1, ' ...
         'the matching Microchip FPGA support package, and a configured ' ...
         'supported C++ compiler. No build or programming was started.']);
end
end
