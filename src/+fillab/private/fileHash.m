function digest = fileHash(file)
%fileHash - Compute a SHA-256 digest without changing an asset

stream = System.IO.File.OpenRead(char(file));
streamCleanup = onCleanup(@() stream.Dispose());
algorithm = System.Security.Cryptography.SHA256.Create();
algorithmCleanup = onCleanup(@() algorithm.Dispose());
bytes = uint8(algorithm.ComputeHash(stream));
digest = lower(reshape(dec2hex(bytes,2).',1,[]));
end
