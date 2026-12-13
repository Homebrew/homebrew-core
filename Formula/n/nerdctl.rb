class Nerdctl < Formula
  desc "ContaiNERD CTL - Docker-compatible CLI for containerd"
  homepage "https://github.com/containerd/nerdctl"
  url "https://github.com/containerd/nerdctl/archive/refs/tags/v2.4.3.tar.gz"
  sha256 "d832e73c2b58d72984d53265fe78a2825b3e99ef281435bd318ebc19942c2c4f"
  license "Apache-2.0"
  head "https://github.com/containerd/nerdctl.git", branch: "main"

  bottle do
    manifest_sha256 "4b46362f97266565a33f8ab5fc5dee8bd56fe033e208fec205787ed47eb6d25e"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "782ed9410a6fb86009948da5dd3c7777d2efa9f43c63dc35e6d606f1711b1200"
    sha256 cellar: :any,                 x86_64_linux: "ca2b5e39479a06edc0a9ebaab50042b7359753ef508844f0ee9c90bf7296b7e7"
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
