classdef pidControllerTest < matlab.unittest.TestCase
    methods (TestMethodSetup)
        function resetController(testCase)
            clear pid_controller
            testCase.addTeardown(@() clear('pid_controller'));
        end
    end
    methods (Test)
        function zeroError(testCase)
            testCase.verifyEqual(pid_controller(0),0,AbsTol=1e-12);
        end
        function positiveSaturation(testCase)
            testCase.verifyEqual(pid_controller(1),8,AbsTol=1e-12);
        end
        function negativeSaturation(testCase)
            testCase.verifyEqual(pid_controller(-1),-8,AbsTol=1e-12);
        end
        function repeatedSampleUpdatesIntegral(testCase)
            pid_controller(1);
            actual = pid_controller(1);
            testCase.verifyEqual(actual,0.5005,AbsTol=1e-12);
        end
        function originalStimulusLength(testCase)
            value = fillab.pidStimulus();
            testCase.verifySize(value,[2000 1]);
            testCase.verifyEqual(value([1 500 501 1000 1001 1501 2000]), ...
                [1;1;1;-1;0;0;0],AbsTol=1e-12);
        end
    end
end
