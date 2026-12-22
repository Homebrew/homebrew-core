class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "8b5b7a602032bf33660cb180011d9781ce302dfce783eb94f2432752b3f05a02"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7c10bbd7251e2d2e6b80325f5ce223951b36b90c64ca55fe8564f01f0a399710"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5e4a37f58740f9772ed994d8b89b847cc4ff6886dca2e035b27588bb068cd4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8129bd490f3b4dec5dd1414217de405656b1e1cf64f7a033e526803e7e697f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fa8d4d9168d95df17fca98145be27d452e9d01e1c964c9be383942498e66cbb7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44a6948492fd058dabadbdbb0998624b9985f9262d72f1f86f4f5fab7ce3bc38"
    sha256 cellar: :any,                 x86_64_linux:      "b16f68731e459b990f52c3ddae1e636c8735567bdcbf940e0d48e07aed272b83"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/roadrunner-server/roadrunner/v#{version.major}/internal/meta.version=#{version}
      -X github.com/roadrunner-server/roadrunner/v#{version.major}/internal/meta.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"rr"), "./cmd/rr"

    generate_completions_from_executable(bin/"rr", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    (testpath/".rr.yaml").write <<~YAML
      # RR configuration version
      version: '3'
      rpc:
        listen: tcp://127.0.0.1:#{port}
    YAML

    output = shell_output("#{bin}/rr jobs list 2>&1", 1)
    assert_match "connect: connection refused", output

    assert_match version.to_s, shell_output("#{bin}/rr --version")
  end
end
