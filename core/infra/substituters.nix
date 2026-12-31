{lib, ...}: {
  nixos = {inputs, ...}: let
    port = toString 7510;
  in {
    imports = [inputs.ncro.nixosModules.ncro];

    services.ncro = {
      enable = true;
      settings = {
        server.listen = "127.0.0.1:${port}";
        upstreams = [
          {
            url = "https://cache.nixos.org";
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }
          {
            url = "https://asahix.cachix.org";
            public_key = "asahix.cachix.org-1:SDzLl9HW7kV2h/6yBCZwjhveL2HUjjdI0x+qFB0I54Y=";
          }
          {
            url = "https://nix-community.cachix.org";
            public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
          }
          {
            url = "https://noctalia.cachix.org";
            public_key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
          }
          {
            url = "https://nyx-cache.chaotic.cx/";
            public_key = "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk=";
          }
          {
            url = "https://sonora.cachix.org";
            public_key = "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q=";
          }
        ];
      };
    };

    nix.settings.substituters = lib.mkForce ["http://localhost:${port}"];
  };
}
