class MacCleanupGo < Formula
  desc "TUI macOS cleaner that scans caches/logs and lets you select what to delete"
  homepage "https://github.com/2ykwang/mac-cleanup-go"
  url "https://github.com/2ykwang/mac-cleanup-go/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "af6e61ebbbc2ffd3d5c24974eb696af6046ef47c36256196bd65b080f855ca0b"
  license "MIT"
  head "https://github.com/2ykwang/mac-cleanup-go.git", branch: "main"

  bottle do
    manifest_sha256 "16ef8e8d7603bb7ebb88efc7147cde2ea6512094d1e2d0655c34f4b5ac1b3222"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b54e913bfb5abdc4dbebc1b63d6fc44dc1514a5b36e03d2a7ac24646d0ea6d6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c76c4a1961252f55c9ff6f0a8f10b829f796508bd87b52a0650da91b59047cd9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a96c82a78f7acf710762541bf85edfae480f3151578096eb7c49d8424bacfbf"
  end

  depends_on "go" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: bin/"mac-cleanup")
  end

  test do
    # mac-cleanup-go is a TUI application
    assert_match version.to_s, shell_output("#{bin}/mac-cleanup --version")
  end
end
