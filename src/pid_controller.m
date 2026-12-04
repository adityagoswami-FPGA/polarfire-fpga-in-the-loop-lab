function control_signal = pid_controller(error_d)
%pid_controller - Process one error sample with the MATLAB PID controller
%   control_signal = pid_controller(error_d) updates the persistent
%   integrator and previous error, then clips the output to [-8,8].
%   Clear this function before starting a new reference sequence.
%
%   This MATLAB controller is not LSB-identical to the shipped Simulink PID.
%   Fixed-point equivalence requires its generated fixed-point counterpart.
%
%   See also pid_controller_tb, fillab.pidStimulus
%#codegen

persistent integ prev_err
if isempty(integ)
    integ = 0;
    prev_err = 0;
end
Ts = 0.0005;
Kp = 0.5;
Icoef = 0.5*Ts;
Dcoef = 0.05/Ts;
LIM = 8.0;
P = Kp*error_d;
integ = integ+Icoef*error_d;
D = Dcoef*(error_d-prev_err);
prev_err = error_d;
u = P+integ+D;
if u > LIM
    u = LIM;
elseif u < -LIM
    u = -LIM;
end
control_signal = u;
end
