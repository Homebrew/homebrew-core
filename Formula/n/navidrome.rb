class Navidrome < Formula
  desc "Modern Music Server and Streamer compatible with Subsonic/Airsonic"
  homepage "https://www.navidrome.org"
  url "https://github.com/navidrome/navidrome/archive/refs/tags/v0.66.0.tar.gz"
  sha256 "d309a27808e596e8f1b5ac166a7052c34fe952a5afe75a01b1d3010b002afcee"
  license "GPL-3.0-only"
  head "https://github.com/navidrome/navidrome.git", branch: "master"

  bottle do
    manifest_sha256 "9e75b852a907afaf03bba5868b495dba97f6ee2e5008a1bf04447fd6ab26580a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e5951360b8361db50d17470cdad05e512e7de7565edcdae63a856268c1be847"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecd548917a9a3c98e02c61db5b97093a93a95d1eeb27f7ffe9c1744d5e381467"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d879e1e69813c1f8cbb7367e6cc770b6a498d127eba3d0b32c7d4a7739111cb2"
    sha256 cellar: :any,                 arm64_linux:       "fbe766ee71e980228f9e494288b2cf8b75f85972ebb7bee72babe2c6ff5498ef"
    sha256 cellar: :any,                 x86_64_linux:      "96528c892c41bf9be0cec18c5c52ab011210c830ada8b44c2feaefb52160eaf5"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "taglib"

  allow_network_access! :test

  def fetch
    system "make", "setup"
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    ldflags = %W[
      -X github.com/navidrome/navidrome/consts.gitTag=v#{version}
      -X github.com/navidrome/navidrome/consts.gitSha=source_archive
    ]

    system "make", "buildjs"
    system "go", "build", *std_go_args(ldflags:, tags: "netgo,sqlite_fts5"), "-buildvcs=false"

    generate_completions_from_executable(bin/"navidrome", shell_parameter_format: :cobra)
  end

  test do
    assert_equal "#{version} (source_archive)", shell_output("#{bin}/navidrome --version").chomp
    port = free_port
    with_test_process(bin/"navidrome", "--port", port.to_s, signal: "KILL") do
      sleep 20
      assert_equal ".", shell_output("curl http://localhost:#{port}/ping")
    end
  end
end
