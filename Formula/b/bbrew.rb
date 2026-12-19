class Bbrew < Formula
  desc "TUI for managing Homebrew, Flatpak, and Mac App Store packages"
  homepage "https://bold-brew.com"
  url "https://github.com/Valkyrie00/bold-brew/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "17f131bdd89dd3e9c0d9b2477a1af005492086ca9d1e2eabfe17a7d354092249"
  license "MIT"
  head "https://github.com/Valkyrie00/bold-brew.git", branch: "main"

  bottle do
    manifest_sha256 "b035229c602fb8df7a1e169e2a78eafeb4e64eecc12a9ca1d7a242d49add3598"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d837e916a66c53053a6c92fd1b415cf74b92aa359d16a7a5dff079c12c1ed81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d837e916a66c53053a6c92fd1b415cf74b92aa359d16a7a5dff079c12c1ed81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d837e916a66c53053a6c92fd1b415cf74b92aa359d16a7a5dff079c12c1ed81"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fcc6b53c131cd7a8287735d9239643470d7520f0ff8226f01a938a9189c9f1e7"
    sha256 cellar: :any,                 x86_64_linux:      "fb963683d00aa6ac382827fe5fff75ae8f3975ea08b6e68d835d1e85a5f81acc"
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
