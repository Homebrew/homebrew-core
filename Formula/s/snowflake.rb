class Snowflake < Formula
  desc "Pluggable Transport using WebRTC, inspired by Flashproxy"
  homepage "https://www.torproject.org"
  url "https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/snowflake/-/archive/v2.15.5/snowflake-v2.15.5.tar.gz"
  sha256 "c00cbcfefb2b08fdc9417479b0cbac541984faa318af8d48084b97cb6589c2b4"
  license "BSD-3-Clause"
  head "https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/snowflake.git", branch: "main"

  bottle do
    manifest_sha256 "48264b3b629fbae897cab0e882fc608a3ab9508475b7ecbcfef4b3a1cb5cf9ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aaa37aefafe62aeef105373ad6db7b86de7edefc5052174cfd06f26c47933859"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "521b39566bae953b3d0cc82afee117fb8111873a32ca0bf779e7029991f94b35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "769bc0a9e27b5110fad7761fefbcd0b3bf23ca7a9629afcfa859c5a7a1df34b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9854f6bd085349487e7245e1e033c8bb03bb9cbe9be174458ab0970e817be1a4"
    sha256 cellar: :any,                 x86_64_linux:      "90941d4f9d6062fbca49103ce5941f31a9d6d85f54df79f0fdf223bd536f7a7f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"snowflake-broker"), "./broker"
    system "go", "build", *std_go_args(output: bin/"snowflake-client"), "./client"
    system "go", "build", *std_go_args(output: bin/"snowflake-proxy"), "./proxy"
    system "go", "build", *std_go_args(output: bin/"snowflake-server"), "./server"

    man1.install "doc/snowflake-client.1"
    man1.install "doc/snowflake-proxy.1"
  end

  test do
    assert_match "open /usr/share/tor/geoip: no such file", shell_output("#{bin}/snowflake-broker 2>&1", 1)
    assert_match "ENV-ERROR no TOR_PT_MANAGED_TRANSPORT_VER", shell_output("#{bin}/snowflake-client 2>&1", 1)
    assert_match "the --acme-hostnames option is required", shell_output("#{bin}/snowflake-server 2>&1", 1)
  end
end
