# Facts about this configuration that are the same on every host.
{lib, ...}: {
  options.meta = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "hetav";
      description = "Login name of the primary user.";
    };

    flakeDir = lib.mkOption {
      type = lib.types.str;
      default = "/etc/nixos";
      description = "Where this repository is checked out on each host.";
    };
  };
}
