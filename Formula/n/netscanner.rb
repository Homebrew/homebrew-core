class Netscanner < Formula
  desc "Network scanner with features like WiFi scanning, packetdump and more"
  homepage "https://github.com/Chleba/netscanner"
  url "https://github.com/Chleba/netscanner/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "626988692b3cab4c66bf5c9a2f61c12c4b14a2bef4ecb0b9f851896f282392d1"
  license "MIT"
  head "https://github.com/Chleba/netscanner.git", branch: "main"

  bottle do
    manifest_sha256 "db648072e3cffa050dece1487515e95dadc65f7eca6d2a16ad9cf8b99ec06b81"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82513712b6ddfe164c63022f12be1bf8ce4a58ca7db32effc8a7ba21f8f13eec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e47b59ffac58aac02957aecdaa003ecd8fde798c9ecc3e97f53c4f68373b863b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0b291b0a5d49d813722d135e5ea4b6a65defba828db5330b902a3cc46ea6bf49"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "bae3c58abbafd36fa056a98c7d03c6ac58a80032d4a04acaae4cdeca87aca896"
    sha256 cellar: :any_skip_relocation, sonoma:            "c138e3321e37dc57718f3b795ddd910b91db445b8b8ae231f991f2b38cfb2af8"
    sha256 cellar: :any,                 arm64_linux:       "ddb5f26bfb2214de3a3621550624b8dc61e6a65e9b27987a210351d3aa3866db"
    sha256 cellar: :any,                 x86_64_linux:      "444654748a727502c4f0e76922bfbd9e9eb439fb351ff4a7e30327b71621fe70"
  end

  depends_on "rust" => :build

  # Fix non-Linux build
  patch do
    url "https://github.com/Chleba/netscanner/commit/5508008e7388fae5cf28dc72c03acc6da9822ab8.patch?full_index=1"
    sha256 "b551e25542f4cb1996e446b10a55819438469a8fa36cedac2cae5849edebe7c4"
    type :unofficial
    resolves "https://github.com/Chleba/netscanner/pull/65"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/netscanner --version")

    # Requires elevated privileges for network access
    require "pty"
    require "io/console"

    output = ""
    PTY.spawn("#{bin}/netscanner 2>&1") do |r, _w, _pid|
      r.winsize = [80, 43]
      begin
        r.each_line { |line| output += line }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    end
    assert_match "Unable to create datalink channel", output
  end
end
