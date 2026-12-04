function pid_controller_tb()
%pid_controller_tb - Exercise the contiguous MATLAB PID training sequence
%   pid_controller_tb() runs 2000 samples from a fresh controller state.
%   This software exercise is not a hardware verification result.
%
%   See also pid_controller, fillab.pidStimulus

clear pid_controller
errorInput = fillab.pidStimulus();
output = zeros(size(errorInput));
for index = 1:numel(errorInput)
    output(index) = pid_controller(errorInput(index));
end
assert(all(isfinite(output)) && all(abs(output) <= 8), ...
    'fillab:ControllerRange','The PID output must remain finite and saturated.');
fprintf('MATLAB PID: %d samples, output range [%g,%g]; software only.\n', ...
    numel(output),min(output),max(output));
end
