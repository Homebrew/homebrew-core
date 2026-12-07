class Taproom < Formula
  desc "Interactive TUI for Homebrew"
  homepage "https://github.com/hzqtc/taproom"
  url "https://github.com/hzqtc/taproom/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "8339e2fc4d16c144392961bb5ea1dd100b9b97aeefacdf35b6a4ca70108f39bf"
  license "MIT"
  head "https://github.com/hzqtc/taproom.git", branch: "main"

  bottle do
    manifest_sha256 "3bd372aef8cc74f5eb301264e953b244a47ad16360a3e78f0665957f1cba7642"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd85a0f11e1e3a2d529b6c7486ac7696a1826a808917d098322d9171a04fbe19"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd85a0f11e1e3a2d529b6c7486ac7696a1826a808917d098322d9171a04fbe19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dd85a0f11e1e3a2d529b6c7486ac7696a1826a808917d098322d9171a04fbe19"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4fa00cc41f0bfc63d1ea34fa4aa12cd246c09020ef16fd674f665929e85727ef"
    sha256 cellar: :any,                 x86_64_linux:      "6eabb414b08406c2ad14e4b4e4c1b7961216262ffccbe5473bc050db81556f65"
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
