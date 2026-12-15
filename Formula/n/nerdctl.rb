class Nerdctl < Formula
  desc "ContaiNERD CTL - Docker-compatible CLI for containerd"
  homepage "https://github.com/containerd/nerdctl"
  url "https://github.com/containerd/nerdctl/archive/refs/tags/v2.4.4.tar.gz"
  sha256 "f023b3ea04dabbfe6d865487729fde26c01d0d59a02d675275921412eadc3961"
  license "Apache-2.0"
  head "https://github.com/containerd/nerdctl.git", branch: "main"

  bottle do
    manifest_sha256 "a84ddadc1f0a0139744291091a576a61247de63a4307c29a73e9ccbb3934c04d"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "7b2dae9aa975d29acbbda6cb2904befcbe4d32662f03ff342e807cb9db4938ac"
    sha256 cellar: :any,                 x86_64_linux: "40064d277518e9b90f47b40e8b17de70b97668a7a39c163d9675023e2d2baa9a"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/containerd/nerdctl/v#{version.major}/pkg/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/nerdctl"
    bin.install Dir["extras/rootless/*"]
    doc.install Dir["docs/*"]

    generate_completions_from_executable(bin/"nerdctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nerdctl --version")
    output = shell_output("XDG_RUNTIME_DIR=/dev/null #{bin}/nerdctl images 2>&1", 1).strip
    cleaned = output.gsub(/\e\[([;\d]+)?m/, "") # Remove colors from output
    assert_match(/^time=.* level=fatal msg="rootless containerd not running.*/m, cleaned)
  end
end
