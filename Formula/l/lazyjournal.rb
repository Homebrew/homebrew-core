class Lazyjournal < Formula
  desc "TUI for logs from journalctl, file system, Docker, Podman and Kubernetes pods"
  homepage "https://github.com/Lifailon/lazyjournal"
  url "https://github.com/Lifailon/lazyjournal/archive/refs/tags/0.8.8.tar.gz"
  sha256 "1c6a9b66fa53dec4a379ae0d9a8d4de706f31a79e0b7a05a1c8116d1ec0b45bb"
  license "MIT"
  head "https://github.com/Lifailon/lazyjournal.git", branch: "main"

  bottle do
    manifest_sha256 "b70af0f3e8374a39e8e62e1f5f78ef9df3bc6b580d2f0408fe629e1ffc68abc2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4bb54c0beee541f690794b07dd489b2831e839af7295313d1f3698610857a64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4bb54c0beee541f690794b07dd489b2831e839af7295313d1f3698610857a64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4bb54c0beee541f690794b07dd489b2831e839af7295313d1f3698610857a64"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "67be20ca0f7a4ea99569ba88e83e878553376274a9f949f3f88cc6e3a3d0dced"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7caf42c614d97ca3119fbc9c03f11440c921af174e5c1b0482497bb5c5918a33"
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
