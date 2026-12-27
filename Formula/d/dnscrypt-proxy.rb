class DnscryptProxy < Formula
  desc "Secure communications between a client and a DNS resolver"
  homepage "https://dnscrypt.info"
  url "https://github.com/DNSCrypt/dnscrypt-proxy/archive/refs/tags/2.1.22.tar.gz"
  sha256 "3ac00a25fa45aeebd67bc9f748c33d650f66e2e1d4ab1b568c0e1e18dac7a75c"
  license "ISC"
  head "https://github.com/DNSCrypt/dnscrypt-proxy.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dee0d355b56cd86088b14429280913b35047d7dece0ba4c887355a5182e99a94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64bd98fcafa76573de4c42cc3152c8d5ba4bc6ced95a0fb58cca8aebe512110d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64bd98fcafa76573de4c42cc3152c8d5ba4bc6ced95a0fb58cca8aebe512110d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64bd98fcafa76573de4c42cc3152c8d5ba4bc6ced95a0fb58cca8aebe512110d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6d2b2eb2beea7984e348c300e61e442e359bbfce1d13cc9d5c4c16103dccf258"
    sha256 cellar: :any,                 x86_64_linux:      "8e111000176733a870eb1281a92bd41175996b438b1e803aa72ffbaefcc03222"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download", "-C", "dnscrypt-proxy"
  end

  def install
    cd "dnscrypt-proxy" do
      system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: sbin/"dnscrypt-proxy")
      pkgshare.install Dir["example*"]
      etc.install pkgshare/"example-dnscrypt-proxy.toml" => "dnscrypt-proxy.toml"
    end
  end

  def caveats
    <<~EOS
      After starting dnscrypt-proxy, you will need to point your
      local DNS server to 127.0.0.1. You can do this by going to
      System Preferences > "Network" and clicking the "Advanced..."
      button for your interface. You will see a "DNS" tab where you
      can click "+" and enter 127.0.0.1 in the "DNS Servers" section.

      By default, dnscrypt-proxy runs on localhost (127.0.0.1), port 53,
      balancing traffic across a set of resolvers. If you would like to
      change these settings, you will have to edit the configuration file:
        #{etc}/dnscrypt-proxy.toml

      To check that dnscrypt-proxy is working correctly, open Terminal and enter the
      following command. Replace en1 with whatever network interface you're using:

        sudo tcpdump -i en1 -vvv 'port 443'

      You should see a line in the result that looks like this:

       resolver.dnscrypt.info
    EOS
  end

  service do
    run [opt_sbin/"dnscrypt-proxy", "-config", etc/"dnscrypt-proxy.toml"]
    keep_alive true
    require_root true
    process_type :background
  end

  test do
    assert_match version.to_s, shell_output("#{sbin}/dnscrypt-proxy --version")

    config = "-config #{etc}/dnscrypt-proxy.toml"
    output = shell_output("#{sbin}/dnscrypt-proxy #{config} -list 2>&1")
    assert_match "Source [public-resolvers] loaded", output
  end
end
