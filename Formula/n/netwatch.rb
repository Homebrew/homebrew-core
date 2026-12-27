class Netwatch < Formula
  desc "Cross-platform realtime network diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/netwatch"
  url "https://github.com/matthart1983/netwatch/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "f0f4feae03aea22cf4a1d55b6c8d0d175d3bcf89c6c4774d3418856ee5be3577"
  license "MIT"

  bottle do
    manifest_sha256 "37ca33f5569ebc1a7b0899d892d26e391aea5f2c80c16765b1355772e4ad66c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ecbf9424ba9b379a0707cae9676044c07c3f93a75aa6a6cdab9177bbd9435a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f064b0009eaa32b9995d1d5516c4be53770f8d36fd170f66da76620cb06b0393"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b32b9336f8d5a09e03d332d0bb2039ad6ac81edf768f0a4458f2f513b2d10a99"
    sha256 cellar: :any,                 arm64_linux:       "593a5bb7768041b8a45fd368a8f6f214853a8dc6d57260bd984c2b1922023d5f"
    sha256 cellar: :any,                 x86_64_linux:      "1df0255d080d24753c6d69d43864770e2cb8bd5a80c824ae769b740ac046dc9c"
  end

  depends_on "rust" => :build

  uses_from_macos "libpcap"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    Open3.popen2("script", "-q", "screenlog.ansi") do |input, _, wait_thr|
      input.puts "stty rows 80 cols 130"
      input.puts "env LC_CTYPE=en_US.UTF-8 LANG=en_US.UTF-8 TERM=xterm #{bin}/netwatch"
      sleep 1
      # bring up help dialog
      input.puts "?"
      sleep 1
      input.close
    ensure
      Process.kill("TERM", wait_thr.pid)
    end

    screenlog = (testpath/"screenlog.ansi").binread
    assert_match "topo", screenlog
    # match text in help dialog
    assert_match "Toggle this help overlay", screenlog
  end
end
