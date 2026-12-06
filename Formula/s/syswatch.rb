class Syswatch < Formula
  desc "Cross-platform system diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/syswatch"
  url "https://github.com/matthart1983/syswatch/archive/refs/tags/v0.14.7.tar.gz"
  sha256 "92d55a6f50d5ac1ceca8c4b0a1b70962b50f25e193ccdef2a20e67aa11c17415"
  license "MIT"
  head "https://github.com/matthart1983/syswatch.git", branch: "main"

  bottle do
    manifest_sha256 "c7ef773e29e26b5d6741f9708f52ca9bbed8aced3ccaf71b503d4db4cfb8f135"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "820f557a3c39591a070b52dd49ff4e193c9b0aab62fc0451b8d78f12e3130e43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "348499d65d57d3482aa0ff5ae94ef6545f18eb8025dcbacba764441d124afdc7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d8ffe49a51fd2e13b8272c9ee96eebe90320f48190442ae6838f9fba0503e6b"
    sha256 cellar: :any,                 arm64_linux:       "f9693b4d224d01c3b4b78836b5bd864d7a724b0d4c4b04f4230c97768f558ecf"
    sha256 cellar: :any,                 x86_64_linux:      "512db4c688a1622449bab8650736eee17f6b2a1a1f2f97b9761e9e1da8cc233b"
  end

  depends_on "rust" => :build

  on_macos do
    depends_on arch: :arm64 # test fails on Intel macOS
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "io/console"

    ENV["TERM"] = "xterm"
    output_log = testpath/"output.log"
    PTY.spawn(bin/"syswatch", [:out, :err] => output_log.to_s) do |r, w, pid|
      r.winsize = [80, 130]
      sleep 2
      # bring up help dialog
      w.write "?"
      sleep 2
    ensure
      Process.kill("TERM", pid)
    end

    output = output_log.read.scrub
    assert_match "Services", output
    # match text in help dialog
    assert_match "Procs tab", output
  end
end
