class Openshell < Formula
  desc "Safe, private runtime for autonomous AI agents"
  homepage "https://docs.nvidia.com/openshell/latest/"
  url "https://github.com/NVIDIA/OpenShell/archive/refs/tags/v0.1.12.tar.gz"
  sha256 "9087c1a6254be8c063eb01352c2d690d4568051169d65cbcf455230a8a662ad2"
  license "Apache-2.0"
  head "https://github.com/NVIDIA/OpenShell.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8368bd7c98ce3caa4f3eb2e940b7b239b953f36c9ebdfad72265b121f573e749"
    sha256 cellar: :any, arm64_golden_gate: "30f746be06807a8846c235227939803a8f9bf551dd6455fa836c136eff0eb861"
    sha256 cellar: :any, arm64_tahoe:       "6c7d8a31f14670140b1c033589dad5bf9be365da4c24b95784c9191538d8cf19"
    sha256 cellar: :any, arm64_sequoia:     "bce2564821b4b6fdf306c59e54155465384590fe1b82dd183e31c3db5b9a063f"
    sha256 cellar: :any, arm64_linux:       "416c77be4c6724ce00db9b2774089acfc125bd9c48e9cc2c5603979023455587"
    sha256 cellar: :any, x86_64_linux:      "110cc8b27ec808034e5afd8c0994e34862e2a059f7069a6a72712b608de74369"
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
