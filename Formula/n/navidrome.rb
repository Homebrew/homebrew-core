class Navidrome < Formula
  desc "Modern Music Server and Streamer compatible with Subsonic/Airsonic"
  homepage "https://www.navidrome.org"
  url "https://github.com/navidrome/navidrome/archive/refs/tags/v0.65.0.tar.gz"
  sha256 "38d2dbc43168f8e2952483a2d06555b48afd563b7d424ccea364b18bb0eab622"
  license "GPL-3.0-only"
  head "https://github.com/navidrome/navidrome.git", branch: "master"

  bottle do
    manifest_sha256 "0f415a9a47114cf7a3f1f40c8b25487f9786d396a70de0353a6fb7b41bf3f751"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93c172bebc07ab6104d7a4ecee6ffa3adf80c4011ab870ff8828c34bee698ced"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3940711bd9e4c7e822b670e501d47ea294491f5cb79b5e43b2681014029dc2d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "45a25069f4775b85dd3674c59e583d920cf61eda1f6dbfda6905d5011479b065"
    sha256 cellar: :any,                 arm64_linux:       "9c792740d65e93188a25586388895fc03c6c55950edbb24cc989d584fe49e642"
    sha256 cellar: :any,                 x86_64_linux:      "c8562ad24d3788f48106ad8a5b1a1f6951737174788055c64a387fcffd382659"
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
