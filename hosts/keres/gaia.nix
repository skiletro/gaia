{
  gaia = {
    device.type = "server";
    services.tailscale.enable = true;
    programs = {
      # keep-sorted start
      fastfetch.enable = true;
      git.enable = true;
      nu.enable = true;
      omp.enable = true;
      starship.enable = true;
      # keep-sorted end
    };
    state.system = "25.05";
  };
}
