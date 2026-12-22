{
  gaia = {
    device.type = "installer";
    programs = {
      # keep-sorted start
      fastfetch.enable = true;
      git.enable = true;
      nu.enable = true;
      omp.enable = true;
      starship.enable = true;
      # keep-sorted end
    };
    state.system = "26.05";
  };
}
