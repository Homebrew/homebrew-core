class Openshell < Formula
  desc "Safe, private runtime for autonomous AI agents"
  homepage "https://docs.nvidia.com/openshell/latest/"
  url "https://github.com/NVIDIA/OpenShell/archive/refs/tags/v0.1.13.tar.gz"
  sha256 "d749fd9d94821f21f5bc30143b357e6ec8315d4007aaedbe862b52744b688d37"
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
    manifest_sha256 "00a72c61536a3a1dbf153e0f7481fae3272b094f312a2ae3e4cf7995d9b959ce"
    sha256 cellar: :any, arm64_golden_gate: "772735fbd14abdc008ac90e44f75bc73be529e6808e2a150c7be1f597e61fee3"
    sha256 cellar: :any, arm64_tahoe:       "f71401ea1e308078d6c91f420b995e2363ef68e2500ca7043d5199423e489ff6"
    sha256 cellar: :any, arm64_sequoia:     "d8ad398f16998391072fbb6346ea60eed6f1870e5d811438e38d141f8697f9c5"
    sha256 cellar: :any, arm64_linux:       "75533cf3497c602d4b6a64bc8a1a586c267f85ae8d1b49470908d1a1c4c53559"
    sha256 cellar: :any, x86_64_linux:      "50f8b9c5932bfde28834b452ec2479e706fd40709ad101d3bae1b3c884f1baa0"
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
