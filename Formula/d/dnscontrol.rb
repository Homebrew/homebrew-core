class Dnscontrol < Formula
  desc "Synchronize your DNS to multiple providers from a simple DSL"
  homepage "https://dnscontrol.org/"
  url "https://github.com/DNSControl/dnscontrol/archive/refs/tags/v5.11.0.tar.gz"
  sha256 "305dd713ba9faf44e233805aa1f90b1bb75c19a552b033fc313ff93e3db80460"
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
    manifest_sha256 "079245ed10d490ecb4d10d6320edffe4670669f8145b86a82b970f18d9e49a1b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c712d70e2182015cd6efa701877ebc039a2da02a1c90424b19f4fafab78d319"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9da34811a78df58368cfe93f698feefc7d4a933ce0011877631aee9ee455bd7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb480b0e22a4a9d810c5c9b1077989688e62d71533e05260744b908c0d2f870b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b5a423b28f56ed3af39d7a5cae4c4290f00c16824fda6145415ed037ab24b6b3"
    sha256 cellar: :any,                 x86_64_linux:      "e5c8f5622c1bcbb7a2a1bd120bdbe97ca4a48bfdea3f1c5d71e85ccb3e7b66d9"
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
