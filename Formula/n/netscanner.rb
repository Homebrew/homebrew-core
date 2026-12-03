class Netscanner < Formula
  desc "Network scanner with features like WiFi scanning, packetdump and more"
  homepage "https://github.com/Chleba/netscanner"
  url "https://github.com/Chleba/netscanner/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "626988692b3cab4c66bf5c9a2f61c12c4b14a2bef4ecb0b9f851896f282392d1"
  license "MIT"
  head "https://github.com/Chleba/netscanner.git", branch: "main"

  bottle do
    manifest_sha256 "9b4ef6da14cd8386335b916eb6b1acc80310e947457e3b3f02c418479ebffcca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "963c34f14753ada49433eb0e8c9966e3fb9458a5ec89871203a9ef55f42bd719"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d4b7142a482ea87b5db570510aaf24ad1b0bc062ac384232e6610b927599daf5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "94941a56f26b4cc1487f68a62185e11ead0e85250ebbd46b9b297be6a2998982"
    sha256 cellar: :any,                 arm64_linux:       "3d7f229e88b804e44de20b4b264329be7d69c82af99e76b3c50731d01189a5ae"
    sha256 cellar: :any,                 x86_64_linux:      "394486ad1b77a34e6b623340d8c3ea7b7921c9fec4f7274ec39ab5f1d9781b69"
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
