class Nerdctl < Formula
  desc "ContaiNERD CTL - Docker-compatible CLI for containerd"
  homepage "https://github.com/containerd/nerdctl"
  url "https://github.com/containerd/nerdctl/archive/refs/tags/v2.4.5.tar.gz"
  sha256 "1157930ec7738f56ad149a012a29b44dbd8a8fe6edd960e65f641a5d79966682"
  license "Apache-2.0"
  head "https://github.com/containerd/nerdctl.git", branch: "main"

  bottle do
    manifest_sha256 "9413decbb825c427f184812e8a4ea4d4d446aa6c969cccba1f3b767bf59b5ce3"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "07a5bcd9e8bf45f636c73d56cb592f238e109e9dc23b5d9b0063ff9e6e2cad33"
    sha256 cellar: :any,                 x86_64_linux: "24b7e3125b1c726b267fb069634728b53afef906db237ca781b41ca2312efc45"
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
