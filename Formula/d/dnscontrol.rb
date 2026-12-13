class Dnscontrol < Formula
  desc "Synchronize your DNS to multiple providers from a simple DSL"
  homepage "https://dnscontrol.org/"
  url "https://github.com/DNSControl/dnscontrol/archive/refs/tags/v5.12.0.tar.gz"
  sha256 "39c12122053d14362f1dade3a1b23e91a6829d7aab56d53452f0e063408ea2f7"
  license "MIT"
  version_scheme 1
  head "https://github.com/DNSControl/dnscontrol.git", branch: "main"

  # Upstream appears to use GitHub releases to indicate that a version is
  # released and they sometimes re-tag versions before that point, so it's
  # necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0a34c4a9b9d4ea9c396937d6dab9e9f262569dc9a6df42b38fe1aa1b5483a1c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e644b4067880fa473e588a366209a326c5dff49c9d2f4599e37f819ebd935a9c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ba00c79da8d75dd164213dd7631b7a018019498c500dbc697a2bf47e7f695b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8a70512af7f09940a269c45d21db320859e8e55e7dc5a046783e64f5a9ab7122"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f2fc6eccd9a0433d3684790f89f31722e91920203698001257dc2ccf3f00ffc3"
    sha256 cellar: :any,                 x86_64_linux:      "8ac17946798f11d18755d03735fe5bbd2e2ceed4c18ace24cacdfb26be75d177"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/DNSControl/dnscontrol/v#{version.major}/pkg/version.version=#{version}]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"dnscontrol", "shell-completion", shells: [:bash, :zsh])
  end

  def caveats
    "dnscontrol bash completion depends on the bash-completion package."
  end

  test do
    version_output = shell_output("#{bin}/dnscontrol version")
    assert_match version.to_s, version_output

    (testpath/"dnsconfig.js").write <<~JS
      var namecom = NewRegistrar("name.com", "NAMEDOTCOM");
      var r53 = NewDnsProvider("r53", "ROUTE53")

      D("example.com", namecom, DnsProvider(r53),
        A("@", "1.2.3.4"),
        CNAME("www","@"),
        MX("@",5,"mail.myserver.com."),
        A("test", "5.6.7.8")
      )
    JS

    output = shell_output("#{bin}/dnscontrol check #{testpath}/dnsconfig.js 2>&1").strip
    assert_equal "No errors.", output
  end
end
