class Openshell < Formula
  desc "Safe, private runtime for autonomous AI agents"
  homepage "https://docs.nvidia.com/openshell/latest/"
  url "https://github.com/NVIDIA/OpenShell/archive/refs/tags/v0.1.11.tar.gz"
  sha256 "350edee6f3dcef4da264b3e71d95191264d9dc980d448a4e45d3fb4522983617"
  license "Apache-2.0"
  revision 1
  head "https://github.com/NVIDIA/OpenShell.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d500d45c3f0445656dab79400a6933bb61b8584e6665a8c634b61f5d96524cee"
    sha256 cellar: :any, arm64_golden_gate: "2d750a6039d4eb591cda4b9ccc4a8abb6353e69ce1022547230d5d518b30af48"
    sha256 cellar: :any, arm64_tahoe:       "e22a1c2e175cf7db24d636e93736a661de56683b6f473c413ef407fac57551f5"
    sha256 cellar: :any, arm64_sequoia:     "921eb2ae104320071e27424d1999a354d44d3199da13295d8f6b283f28346393"
    sha256 cellar: :any, arm64_linux:       "10a0fa0ab1930aaab3c532ed295fdf1355586e0341b0c919f2268cc64e4cbcaf"
    sha256 cellar: :any, x86_64_linux:      "39949bd3fce16c846e3db61015c0ac318d2ebc9f144f90c505e4a553e344224a"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "z3"

  allow_network_access! :test

  def fetch
    # Upstream stamps the release version into the workspace at build time
    inreplace %w[Cargo.toml Cargo.lock], 'version = "0.0.0"', "version = \"#{version}\""
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/openshell-cli")
    system "cargo", "install", *std_cargo_args(path: "crates/openshell-prover-cli")
    system "cargo", "install", "--no-default-features", "--features", "defaults-without-telemetry",
                               *std_cargo_args(path: "crates/openshell-gateway")

    generate_completions_from_executable(bin/"openshell", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openshell --version")
    assert_match "No gateways found", shell_output("#{bin}/openshell gateway list")

    (testpath/"boundary.yaml").write <<~YAML
      version: 1
      filesystem_policy:
        read_only:
          - /usr
    YAML
    (testpath/"candidate.yaml").write <<~YAML
      version: 1
      filesystem_policy:
        read_only:
          - /usr
        read_write:
          - /tmp
    YAML
    output = shell_output("#{bin}/openshell-prover check candidate.yaml --boundary boundary.yaml", 1)
    assert_match "counterexample: filesystem write /tmp", output

    system bin/"openshell-gateway", "generate-certs", "--output-dir", testpath/"tls"
    assert_path_exists testpath/"tls/server/tls.crt"

    ENV["OPENSHELL_LOCAL_TLS_DIR"] = testpath/"tls"
    output = shell_output("#{bin}/openshell-gateway --port #{free_port} --compute-driver kubernetes 2>&1", 1)
    assert_match "Failed to infer configuration", output
  end
end
