class MdTui < Formula
  desc "Markdown renderer in the terminal written in rust"
  homepage "https://github.com/henriklovhaug/md-tui"
  url "https://github.com/henriklovhaug/md-tui/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "094df672f6a2cac8592f07b3a9ee69775bb6feb3918a56a79e618471523f2711"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "391b91f9aca6796ec4f4a36eae213c39c07e02574d3239137057ae79b2f5860a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5ffcc90143b3901de25fb617890503b7e376ccf77af6444fb5a2d9227a57936e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "796960ff94d09c011b6769d399a8e4313e7f1353c98001ee438ea1025a21edbb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03d90e6fe94194e14e374429e8d67ccb6011348194aeeb9f3b746ea215c5b584"
    sha256 cellar: :any,                 arm64_linux:       "5038a9395a6db6278aeadfcea2bf61cbcb68a51a65d9c0f08c5230d18f4510b9"
    sha256 cellar: :any,                 x86_64_linux:      "44406515bd40377caf3ffbfc1766165e37087bad632aeffe1f7b580865058647"
  end

  depends_on "rust" => :build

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

    (testpath/"test.md").write "# Hello World"
    PTY.spawn(bin/"mdt", testpath/"test.md") do |r, w, _pid|
      r.winsize = [80, 43]
      sleep 1
      w.write "q"
      assert_match "Hello World", r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end
  end
end
