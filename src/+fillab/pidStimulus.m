function errorInput = pidStimulus()
%pidStimulus - Create the original 2000-sample MATLAB PID stimulus
%   errorInput = pidStimulus() returns the contiguous step, ramp, tone,
%   and settling sequence used for the MATLAB PID workflow.
%
%   See also pid_controller, pid_controller_tb

errorInput = zeros(2000,1);
errorInput(1:500) = 1;
errorInput(501:1000) = linspace(1,-1,500).';
errorInput(1001:1500) = 0.5*sin(2*pi*(0:499).'/100);
end
