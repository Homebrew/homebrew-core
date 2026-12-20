class Dnscontrol < Formula
  desc "Synchronize your DNS to multiple providers from a simple DSL"
  homepage "https://dnscontrol.org/"
  url "https://github.com/DNSControl/dnscontrol/archive/refs/tags/v5.13.0.tar.gz"
  sha256 "e08efc1338f3221fdd0cea8aad6f5c9d6859379093200046d2607c127dd6fec7"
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
    manifest_sha256 "b1d4c7bbc253cd80a957254b93cfede8752fe7ce9e5a0209c282d64d40f87239"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a4421bf79649aa6db41a616f60d4e5469d767602fbebceb7ce26aacb0d5ad586"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d02602eb359227807e126e2a2fbff059c8e97fbb4fb33060226beb85457f9fd7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bce2f8010358ced7faf9b91fa20c6f54d24510fe3f23e55bf1ecfbbf52f8446f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8b27b58840246837a647bb7d70b9305a31e2230c97b39411d554790d08f3d5d"
    sha256 cellar: :any,                 x86_64_linux:      "0d4a88e2f6b76c4ae346680012b6a801a89ccda4f73c060264d68b1d9c7042aa"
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
