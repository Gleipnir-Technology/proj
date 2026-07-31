{
  description = "PROJ - Cartographic Projections and Coordinate Transformations Library";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages = {
          default = self.packages.${system}.proj;
          
          proj = pkgs.stdenv.mkDerivation rec {
            pname = "proj";
            version = "9.7.1";

            # Fetch from official source
            src = pkgs.fetchurl {
              url = "https://download.osgeo.org/proj/proj-${version}.tar.gz";
              # Replace with actual hash after first build attempt
              hash = "sha256-bAl9yAPFYZKc38xG5L+ZReqXdhH7MUk60U6I7a6uJg8=";
            };

            # Alternatively, use local source:
            # src = ./.;

            nativeBuildInputs = with pkgs; [
              cmake
              pkg-config
            ];

            buildInputs = with pkgs; [
              # Required
              sqlite

              # Optional but recommended
              libtiff
              curl

              # JSON library (otherwise vendored version is used)
              nlohmann_json
            ];

            nativeCheckInputs = with pkgs; [
              gtest
              python3
              python3Packages.pyyaml
            ];

            cmakeFlags = [
              "-DCMAKE_BUILD_TYPE=Release"
              # Uncomment to disable tests
              # "-DBUILD_TESTING=OFF"
            ];

            # Enable tests
            doCheck = true;

            # Run tests with ctest
            checkPhase = ''
              runHook preCheck
              ctest --output-on-failure -E "proj_context_test"
              runHook postCheck
            '';

            meta = with pkgs.lib; {
              description = "Cartographic projections and coordinate transformations library";
              homepage = "https://proj.org/";
              license = licenses.mit;
              maintainers = [];
              platforms = platforms.unix;
            };
          };
        };

        # Development shell with all dependencies
        devShells.default = pkgs.mkShell {
          name = "proj-dev";

          nativeBuildInputs = with pkgs; [
            cmake
            pkg-config
          ];

          buildInputs = with pkgs; [
            # Build dependencies
            sqlite
            libtiff
            curl
            nlohmann_json

            # Test dependencies
            gtest
            python3
            python3Packages.pyyaml
          ];

          shellHook = ''
            echo "PROJ development environment"
            echo "Build commands:"
            echo "  mkdir -p build && cd build"
            echo "  cmake .."
            echo "  cmake --build ."
            echo "  ctest"
          '';
        };
      }
    );
}
