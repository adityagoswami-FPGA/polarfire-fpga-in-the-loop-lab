function program(flow, options)
%PROGRAM - Program the selected FIL design only with explicit confirmation
%   PROGRAM(FLOW,Confirm=true) loads a generated imported or matlab FIL
%   programming file. This is the only repository entry point that programs.
%
%   See also fillab.verify, hdlverifier.FILSimulation.programFPGA

arguments
    flow {mustBeTextScalar, mustBeMember(flow,{'imported','matlab'})}
    options.Confirm (1,1) {mustBeA(options.Confirm,'logical')} = false
end
if ~options.Confirm
    error('fillab:ProgrammingConfirmation', ...
        'Programming changes the connected FPGA. Explicit Confirm=true is required.');
end
fillab.preflight(RequireBuild=true);
fillab.validateBuild(flow);
object = filObject(flow);
cleanup = onCleanup(@() release(object));
if ~isfile(object.FPGAProgrammingFile)
    error('fillab:ProgrammingFile','The generated programming file does not exist.');
end
fprintf('Programming the connected PolarFire with the selected generated FIL design.\n');
programFPGA(object);
fprintf('Programming returned. Allow the Ethernet link to recover before verification.\n');
end
