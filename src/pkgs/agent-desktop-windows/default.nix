# Windows build for WSL hosts; llm-agents only packages Linux and macOS.
# Not covered by flake updates: bump version and hash by hand.
{
  lib,
  fetchzip,
}:
fetchzip rec {
  pname = "agent-desktop-windows";
  version = "1.4.1";
  url = "https://github.com/vercel-labs/agent-desktop/releases/download/v${version}/agent-desktop-v${version}-x86_64-pc-windows-msvc.tar.gz";
  hash = "sha256-NOzCSkIQq0Cal3t8fhNLnYtauPyVbFj7hqvm29U3v1Y=";
  stripRoot = false;

  meta = {
    description = "Computer use for AI agents through the Windows accessibility tree";
    homepage = "https://github.com/vercel-labs/agent-desktop";
    license = lib.licenses.asl20;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    platforms = ["x86_64-linux"];
  };
}
