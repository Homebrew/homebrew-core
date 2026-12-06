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
    manifest_sha256 "350f7139d26cc034146a34b0182e68af61f9bc61b8290a65723f8a4121399640"
    sha256 cellar: :any, arm64_golden_gate: "1b6efdbd549f285e89ca339573b6c659483d8ffd34d0f2651035f93ff75fd228"
    sha256 cellar: :any, arm64_tahoe:       "0876e5d23032e5f18e4dedc165f8787d67bfb262cff22c036b99ccfee314a6c7"
    sha256 cellar: :any, arm64_sequoia:     "b72816782817978e1b3c4ea1943ac10336e1a2e35abe592c39f7103b3f4ee25a"
    sha256 cellar: :any, arm64_linux:       "22a2db866d2ee967b73531f81951848d34bec173aefe7984746f99de2007d00c"
    sha256 cellar: :any, x86_64_linux:      "7fe0f6d1a83381b591ea78922e73539c57c93622e9ec3c0845f778ae9ee4737c"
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
