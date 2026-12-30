class Openshell < Formula
  desc "Safe, private runtime for autonomous AI agents"
  homepage "https://docs.nvidia.com/openshell/latest/"
  url "https://github.com/NVIDIA/OpenShell/archive/refs/tags/v0.1.15.tar.gz"
  sha256 "0f752b2ec6b5c779d0c12a3174dcf240e0461c7fecd154b63435862af1266b6f"
  license "Apache-2.0"
  head "https://github.com/NVIDIA/OpenShell.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2dccd820362d6f2a68d97137fd61776880da24657515e3538736858be682b73c"
    sha256 cellar: :any, arm64_golden_gate: "d75e3fd323c630ef7f67c1be9b4cf26dca3e1c3cf06b3bcbb184dd63efd9b85c"
    sha256 cellar: :any, arm64_tahoe:       "ea066a03a5aeb825ff6a71f4c0b91e4975eca9fae6c971d3b8afa6843629332c"
    sha256 cellar: :any, arm64_sequoia:     "cdb4f9197ef2d2ad507f06891622bd3812dcba1cd8f471671597517d2b67f17d"
    sha256 cellar: :any, arm64_linux:       "bbb7f21af51fd0065e2c58e9ccec82180e3d244a8b02a54868559930e003a5d4"
    sha256 cellar: :any, x86_64_linux:      "77c77d845642f2a3f52a8156edaea45ab06b01bcacc48d135b3b2e52bef699a4"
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
