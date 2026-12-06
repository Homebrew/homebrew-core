class Dnsweaver < Formula
  desc "Automatic DNS records for containers, VMs and clusters"
  homepage "https://maxfield-allison.github.io/dnsweaver/"
  url "https://github.com/maxfield-allison/dnsweaver/archive/refs/tags/v3.6.1.tar.gz"
  sha256 "1af3baa9c8a63d7d4eab7be8fdb08242ae701ed320183cde31668382a891de14"
  license "MIT"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=v#{version}
      -X main.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dnsweaver"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dnsweaver --version")

    # With no provider configured, validation must fail and say why.
    output = shell_output("#{bin}/dnsweaver --validate 2>&1", 1)
    assert_match "no providers configured", output
  end
end
