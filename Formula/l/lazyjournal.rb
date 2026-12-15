class Lazyjournal < Formula
  desc "TUI for logs from journalctl, file system, Docker, Podman and Kubernetes pods"
  homepage "https://github.com/Lifailon/lazyjournal"
  url "https://github.com/Lifailon/lazyjournal/archive/refs/tags/0.8.9.tar.gz"
  sha256 "3390fdee6cd5739c926d70e2348c54bff909c7dd7b963142173d5150935b1874"
  license "MIT"
  head "https://github.com/Lifailon/lazyjournal.git", branch: "main"

  bottle do
    manifest_sha256 "1b28d96bf1300166033e495df67933fcbdceb4d25659b07cc1357527a44c5d0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f780c35fbccc98d8d33f3a3677b458088108e765602c3a9643c711050a171f7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f780c35fbccc98d8d33f3a3677b458088108e765602c3a9643c711050a171f7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f780c35fbccc98d8d33f3a3677b458088108e765602c3a9643c711050a171f7d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c1b5a1a1c2284bda014bc6e1374f17f5745293a9c5fcc81621ec1506081a050a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7178f9f5dc245341dd2635bf78019d06d08d866f0ac7ba90f6c7275f211b4fde"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = %W[
      -X main.version=#{version}
      -X main.date=#{time.iso8601}
      -X main.buildSource=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lazyjournal --version")

    require "pty"
    PTY.spawn bin/"lazyjournal" do |_r, _w, pid|
      sleep 3
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
