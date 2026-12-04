class Nerdctl < Formula
  desc "ContaiNERD CTL - Docker-compatible CLI for containerd"
  homepage "https://github.com/containerd/nerdctl"
  url "https://github.com/containerd/nerdctl/archive/refs/tags/v2.4.3.tar.gz"
  sha256 "d832e73c2b58d72984d53265fe78a2825b3e99ef281435bd318ebc19942c2c4f"
  license "Apache-2.0"
  head "https://github.com/containerd/nerdctl.git", branch: "main"

  bottle do
    manifest_sha256 "3a169eaad9b7f240aa5bb6322276b70e3cc4a19637ec3ca572487d0638daf16a"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "d365dcd8681e524a062d4ede4acc4c31febae46300e6e05cf851dd81f0b82d9c"
    sha256 cellar: :any,                 x86_64_linux: "a9e086c43c4fc6aa20223fa874b0090f6c66525f6fa9612853bfbc28c7154127"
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
