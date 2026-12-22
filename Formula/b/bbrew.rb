class Bbrew < Formula
  desc "TUI for managing Homebrew, Flatpak, and Mac App Store packages"
  homepage "https://bold-brew.com"
  url "https://github.com/Valkyrie00/bold-brew/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "17f131bdd89dd3e9c0d9b2477a1af005492086ca9d1e2eabfe17a7d354092249"
  license "MIT"
  head "https://github.com/Valkyrie00/bold-brew.git", branch: "main"

  bottle do
    manifest_sha256 "87775f6a2627692fad763b46f3b056e8f8aa239ce07eba794f658877c00f3ab5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "568f80af528d5e902c0e2a9f8246bb9a9013d5d8ce3856716dffc7700913c0ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "568f80af528d5e902c0e2a9f8246bb9a9013d5d8ce3856716dffc7700913c0ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "568f80af528d5e902c0e2a9f8246bb9a9013d5d8ce3856716dffc7700913c0ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "135f3d3e4a4985c1f8698c86fffa36f88e8bb69f69275d993a4ef34701a6e67c"
    sha256 cellar: :any,                 x86_64_linux:      "a5aaa4cfa27ae9ea937a9af9e5f47517fb5422a6011eaa26632ec57560e659e1"
  end

  depends_on "go" => :build

  # `test do` block fetches data from formulae.brew.sh
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X bbrew/internal/services.AppVersion=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/bbrew"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bbrew -v")

    output = shell_output("#{bin}/bbrew -f #{testpath}/nonexistent.Brewfile 2>&1", 1)
    assert_match "brewfile not found", output

    ENV["TERM"] = "xterm"
    require "pty"
    PTY.spawn(bin/"bbrew") do |r, _w, pid|
      r.winsize = [80, 43]
      sleep 7
      Process.kill "TERM", pid
      assert_match "Bold Brew", r.read_nonblock(512)
    end
  end
end
