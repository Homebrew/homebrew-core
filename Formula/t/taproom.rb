class Taproom < Formula
  desc "Interactive TUI for Homebrew"
  homepage "https://github.com/hzqtc/taproom"
  url "https://github.com/hzqtc/taproom/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "4d19091704f61b6b3a2f68cd53ee8bd6cc2fc41700655b0851f486d85a6d9402"
  license "MIT"
  head "https://github.com/hzqtc/taproom.git", branch: "main"

  bottle do
    manifest_sha256 "c5603d5c8530d1b15182b35879d13f892bdcd3ebd2536c0512be9104d7447018"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00ec7de584931a0fe97071700264392cc3a579c4ecf4bd2a6dc9d07dabdb8290"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00ec7de584931a0fe97071700264392cc3a579c4ecf4bd2a6dc9d07dabdb8290"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00ec7de584931a0fe97071700264392cc3a579c4ecf4bd2a6dc9d07dabdb8290"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea6af7c4e6101c46eb4065101c007e9e69a2fc45d3724d135529b6d344edf914"
    sha256 cellar: :any,                 x86_64_linux:      "5f46e46688e589da8fd5277f2c99d2e0134313af64a4673924649dba0a1bdb70"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/taproom --version")

    require "pty"
    require "expect"

    # taproom is a full-screen Homebrew TUI. Launch it in a pseudo-terminal and
    # confirm it boots and renders its data-loading screen, then quit cleanly.
    # The loading task labels are drawn before any network response, so this
    # exercises the real UI without depending on network access in CI.
    PTY.spawn(bin/"taproom", "--hide-columns", "Size") do |r, w, pid|
      r.winsize = [80, 130]
      begin
        refute_nil r.expect("Loading all Packages", 30), "taproom did not render its loading screen"
        w.write "q"
        r.read
      rescue Errno::EIO
        # GNU/Linux raises EIO when reading from a closed pty
      ensure
        r.close
        w.close
        Process.wait(pid)
      end
    end
  end
end
