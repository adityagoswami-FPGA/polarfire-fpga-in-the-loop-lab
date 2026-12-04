function result = compare(reference, hardware, options)
%COMPARE - Require an exact, finite, shape-safe reference comparison
%   RESULT = COMPARE(REFERENCE,HARDWARE) compares stored integers after
%   requiring matching binary-point fixed-point types of at most 32 bits.
%
%   RESULT = COMPARE(...,Mode="numeric") compares matching floating arrays
%   exactly. This mode is not a claim of fixed-point hardware equivalence.
%
%   See also fillab.verify, storedInteger

arguments
    reference
    hardware
    options.Mode {mustBeTextScalar, mustBeMember(options.Mode, ...
        {'storedInteger','numeric'})} = 'storedInteger'
end
if ~(isnumeric(reference) || isfi(reference)) || ...
        ~(isnumeric(hardware) || isfi(hardware)) || ...
        isempty(reference) || isempty(hardware) || ...
        ~isvector(reference) || ~isvector(hardware) || ...
        ~isreal(reference) || ~isreal(hardware)
    error('fillab:InvalidSamples','Both inputs must be nonempty real numeric vectors.');
end
if numel(reference) ~= numel(hardware)
    error('fillab:SampleCount','Hardware and reference sample counts differ.');
end
if options.Mode == "storedInteger"
    if ~isfi(reference) || ~isfi(hardware)
        error('fillab:FixedPointRequired','Exact LSB comparison requires fi arrays.');
    end
    expected = numerictype(reference);
    actual = numerictype(hardware);
    if expected.DataTypeMode ~= "Fixed-point: binary point scaling" || ...
            actual.DataTypeMode ~= "Fixed-point: binary point scaling" || ...
            expected.SignednessBool ~= actual.SignednessBool || ...
            expected.WordLength ~= actual.WordLength || ...
            expected.FractionLength ~= actual.FractionLength
        error('fillab:NumericalType','Hardware fixed-point metadata differs from the reference.');
    end
    if expected.WordLength > 32
        error('fillab:WordLength','This comparator supports at most 32-bit stored integers.');
    end
    a = double(storedInteger(reference(:)));
    b = double(storedInteger(hardware(:)));
else
    if ~isfloat(reference) || ~isfloat(hardware) || ...
            ~strcmp(class(reference),class(hardware))
        error('fillab:NumericModeType', ...
            'Numeric mode requires matching floating classes; stored integers use the fixed-point mode.');
    end
    a = double(reference(:));
    b = double(hardware(:));
end
if any(~isfinite(a)) || any(~isfinite(b))
    error('fillab:NonFinite','Nonfinite samples cannot pass verification.');
end
difference = b-a;
result = struct('Samples',numel(a), 'Mismatches',nnz(difference), ...
    'MaximumDifference',max(abs(difference)), 'Mode',string(options.Mode));
if result.Mismatches ~= 0
    error('fillab:Mismatch','%d of %d samples differ; maximum difference is %g.', ...
        result.Mismatches,result.Samples,result.MaximumDifference);
end
fprintf('PASS: %d samples; zero mismatches; maximum difference 0 (%s).\n', ...
    result.Samples,result.Mode);
end
