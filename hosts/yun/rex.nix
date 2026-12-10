{
  config,
  pkgs,
  username,
  ...
}: {
  # Use the host's Headscale-enrolled tailscaled for identity and encryption.
  # No Tailscale Serve/ts.net certificates or separate Rex enrollment needed.
  services.rex.loginServer = {
    enable = true;
    extraListen = ["tailnet://:7297"];
    accounts.${username}.principals = ["tailscale:ecklf"];
    defaults."tailscale:ecklf" = username;
  };

  systemd.services.rex-login-server = {
    after = ["tailscaled.service"];
    requires = ["tailscaled.service"];
    # tailscaled can be started before its tailnet addresses are available.
    serviceConfig.ExecStartPre = pkgs.writeShellScript "rex-wait-for-tailnet" ''
      for attempt in {1..60}; do
        if [ -n "$(${config.services.tailscale.package}/bin/tailscale ip -4 2>/dev/null)" ]; then
          exit 0
        fi
        ${pkgs.coreutils}/bin/sleep 1
      done
      echo "Timed out waiting for a Tailscale IPv4 address" >&2
      exit 1
    '';
  };

  # Never expose Rex on the public WAN or ordinary LAN interface.
  networking.firewall.interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts = [7297];
}
