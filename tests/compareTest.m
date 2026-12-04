classdef compareTest < matlab.unittest.TestCase
    methods (Test)
        function normalizeRowAndColumn(testCase)
            result = fillab.compare([1 2 3],[1;2;3],Mode="numeric");
            testCase.verifyEqual(result.Samples,3);
            testCase.verifyEqual(result.Mismatches,0);
        end
        function rejectEmpty(testCase)
            testCase.verifyError(@() fillab.compare([],[],Mode="numeric"), ...
                'fillab:InvalidSamples');
        end
        function rejectUnequalCount(testCase)
            testCase.verifyError(@() fillab.compare([1 2],1,Mode="numeric"), ...
                'fillab:SampleCount');
        end
        function rejectNaN(testCase)
            testCase.verifyError(@() fillab.compare([1 NaN],[1 NaN],Mode="numeric"), ...
                'fillab:NonFinite');
        end
        function rejectInfinity(testCase)
            testCase.verifyError(@() fillab.compare(Inf,Inf,Mode="numeric"), ...
                'fillab:NonFinite');
        end
        function rejectMismatch(testCase)
            testCase.verifyError(@() fillab.compare([1 2],[1 3],Mode="numeric"), ...
                'fillab:Mismatch');
        end
        function rejectMissingFixedPointType(testCase)
            testCase.verifyError(@() fillab.compare(1,1), ...
                'fillab:FixedPointRequired');
        end
        function rejectIncorrectScaling(testCase)
            expected = fi(1,1,32,16);
            actual = fi(1,1,32,28);
            testCase.verifyError(@() fillab.compare(expected,actual), ...
                'fillab:NumericalType');
        end
        function compareFixedPointExactly(testCase)
            value = fi([-1 0 1],1,32,16);
            result = fillab.compare(value,value.');
            testCase.verifyEqual(result.MaximumDifference,0);
        end
        function rejectWideStoredIntegers(testCase)
            value = fi(1,1,64,32);
            testCase.verifyError(@() fillab.compare(value,value), ...
                'fillab:WordLength');
        end
        function detectLargeSignedDifference(testCase)
            expected = fi(-2^31,1,32,0);
            actual = fi(2^31-1,1,32,0);
            testCase.verifyError(@() fillab.compare(expected,actual), ...
                'fillab:Mismatch');
        end
        function rejectLossyUint64Conversion(testCase)
            expected = uint64(2^53);
            actual = expected+uint64(1);
            testCase.verifyError(@() fillab.compare(expected,actual,Mode="numeric"), ...
                'fillab:NumericModeType');
        end
    end
end
