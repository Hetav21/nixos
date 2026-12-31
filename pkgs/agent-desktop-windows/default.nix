# Windows build for WSL hosts; llm-agents only packages Linux and macOS.
# Not covered by flake updates: bump version and hash by hand.
{
  fetchzip,
  writeShellScriptBin,
}: let
  version = "1.4.1";
  windowsBuild = fetchzip {
    url = "https://github.com/vercel-labs/agent-desktop/releases/download/v${version}/agent-desktop-v${version}-x86_64-pc-windows-msvc.tar.gz";
    hash = "sha256-NOzCSkIQq0Cal3t8fhNLnYtauPyVbFj7hqvm29U3v1Y=";
    stripRoot = false;
  };
in
  writeShellScriptBin "agent-desktop" ''
    exec ${windowsBuild}/agent-desktop.exe "$@"
  ''
