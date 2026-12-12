{
  gaia.device.monitors = {
    main = {
      identity = {
        make = "AOC";
        model = "AG346UCD";
        serial = "2OQQ9JA000680";
      };
      mode = {
        width = 3440;
        height = 1440;
        refresh = 175;
      };
      vrr = true;
      hdr = true;
      # Reference white for SDR content while HDR is always on.
      sdrWhiteNits = 203.0;
    };
  };
}
