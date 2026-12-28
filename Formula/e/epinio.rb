class Epinio < Formula
  desc "CLI for Epinio, the Application Development Engine for Kubernetes"
  homepage "https://epinio.io/"
  url "https://github.com/epinio/epinio/archive/refs/tags/v1.14.5.tar.gz"
  sha256 "3b5e9b1cae181d6c885dd636ac69bc0badf2f9f7cee9bb5602a98a5996c6f422"
  license "Apache-2.0"

  # Upstream creates a stable version tag ahead of release but a version isn't
  # considered released until they create the GitHub release.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "2834e39fe7a92f1eba04c263a0f442c6b48e4dc5579b84bf9494b5bec5cc7508"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0689c9fd386c1fbddba63ad04ba5f89f487c607862379a8ec065bcd50b224a5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c967269d58e0638216e3979778cf1a401ec79d0828286a50bdbe0374a77eca17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40df0d2231a00bb9ae0b77f7aaa1982969d46a40cb2b144a9a004b988be2bd8f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6cbc2da81a4742d2c88a69da530a5f4760c582b2dcb7cafe5271cfad8d372056"
    sha256 cellar: :any,                 x86_64_linux:      "b2d0dcc8f241f0e2d0b7b597583259b7a9b4ac84710950a73841431a4ef3a32a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/epinio/epinio/internal/version.Version=v#{version}")

    generate_completions_from_executable(bin/"epinio", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/epinio version 2>&1")
    assert_match "Epinio Version: v#{version}", output

    output = shell_output("#{bin}/epinio settings show 2>&1")
    assert_match "Show Settings", output
  end
end
