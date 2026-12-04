classdef safetyTest < matlab.unittest.TestCase
    methods (Test)
        function programmingRequiresConfirmation(testCase)
            testCase.verifyError(@() fillab.program('imported'), ...
                'fillab:ProgrammingConfirmation');
        end
        function verificationRequiresFreshState(testCase)
            testCase.verifyError(@() fillab.verify('matlab'), ...
                'fillab:FreshStateConfirmation');
        end
        function rejectNumericProgrammingConfirmation(testCase)
            testCase.verifyError(@() fillab.program('imported',Confirm=1), ...
                'MATLAB:validators:mustBeA');
        end
        function workflowDisablesProgramming(testCase)
            workflow = fillab.workflowConfig();
            testCase.verifyFalse(any(contains(string(workflow.Tasks),'Program')));
            testCase.verifyFalse(workflow.RunTaskVerifyWithHDLCosimulation);
            testCase.verifyTrue(workflow.RunTaskBuildFPGAInTheLoop);
        end
    end
end
