{
  description = "h2spec - HTTP/2 conformance testing tool";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        version = "2.6.0";

        h2spec = pkgs.buildGoModule rec {
          pname = "h2spec";
          inherit version;

          src = pkgs.fetchFromGitHub {
            owner = "summerwind";
            repo = "h2spec";
            rev = "v${version}";
            hash = "sha256-HEvaE363bqwE9o0FPue+x+SaThohmCWbFXSraB0hP1I=";
          };

          vendorHash = "sha256-LR5YN0M8PQjQMMsbhQvITFXuhNG8J/poijYeeh2fHYs=";

          subPackages = [ "cmd/h2spec" ];

          env.CGO_ENABLED = "0";

          ldflags = [
            "-s"
            "-w"
            "-X main.VERSION=${version}"
          ];

          meta = with pkgs.lib; {
            description = "Conformance testing tool for HTTP/2 implementation";
            longDescription = ''
              h2spec is a conformance testing tool for HTTP/2 implementation.
              This tool is compliant with RFC 7540 (HTTP/2) and RFC 7541 (HPACK).
            '';
            homepage = "https://github.com/summerwind/h2spec";
            license = licenses.mit;
            mainProgram = "h2spec";
          };
        };

      in
      {
        packages = {
          inherit h2spec;
          default = h2spec;
        };

        apps.default = flake-utils.lib.mkApp { drv = h2spec; };

        devShells.default = pkgs.mkShell {
          buildInputs = [ h2spec ];

          shellHook = ''
            echo "h2spec ${version} available"
            echo ""
            echo "Usage examples:"
            echo "  h2spec -h 127.0.0.1 -p 8080           # Basic test"
            echo "  h2spec -h 127.0.0.1 -p 8443 -t -k     # TLS mode"
            echo "  h2spec -h 127.0.0.1 -p 8080 -S        # Strict mode"
            echo "  h2spec -h 127.0.0.1 -p 8080 http2/6.1 # Specific section"
            echo "  h2spec --dryrun                       # List all tests"
          '';
        };
      }
    );
}
