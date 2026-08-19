# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zen-browser, home-manager, ... }: 
  let
    system = "x86_64-linux";
    # Load the standard packages for your system architecture
    pkgs = nixpkgs.legacyPackages.${system};
    
    # 1. Define your custom package exactly once as a variable
    cline-pkg = pkgs.buildFHSEnv {
      name = "cline";
      targetPkgs = pkgs: with pkgs; [ pkgs.stdenv.cc.cc.lib ];
      runScript = let
        cline-bin = pkgs.stdenv.mkDerivation rec {
          pname = "cline-unpatched";
          version = "3.0.55";
          src = pkgs.fetchurl {
            url = "https://registry.npmjs.org/@cline/cli-linux-x64/-/cli-linux-x64-${version}.tgz";
            # ⚠️ IMPORTANT: Paste the final real hash you got from your previous successful build here!
            hash = "sha256-ghh2+L0vIijC/dP+pxr50Jkgh6Ccq2uFlz6oVTiuuKU=";
          };
          dontFixup = true;
          installPhase = ''
            mkdir -p $out/bin
            cp $(find . -type f -size +5M | head -n 1) $out/bin/cline
            chmod +x $out/bin/cline
          '';
        };
      in "${cline-bin}/bin/cline";
    };

  in {
    # 2. Expose the package to the world! (Allows `nix run github:yourname/repo#cline`)
    packages.${system}.cline = cline-pkg;

    # 3. Your personal system configuration
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit zen-browser; }; 
      
      modules = [
        ./hardware-configuration.nix
        ./configuration.nix
        
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          
          # Pass both the Zen browser flake and our newly created Cline package down to home.nix
          home-manager.extraSpecialArgs = { 
            inherit zen-browser; 
            inherit cline-pkg; 
          };
          
          home-manager.users.ignatirabo = import ./home.nix;
        }
      ];
    };
  };
}
