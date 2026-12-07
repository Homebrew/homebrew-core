class Dnsweaver < Formula
  desc "Automatic DNS records for containers, VMs and clusters"
  homepage "https://maxfield-allison.github.io/dnsweaver/"
  url "https://github.com/maxfield-allison/dnsweaver/archive/refs/tags/v3.6.1.tar.gz"
  sha256 "1af3baa9c8a63d7d4eab7be8fdb08242ae701ed320183cde31668382a891de14"
  license "MIT"

  bottle do
    manifest_sha256 "1d52c22c9cb46f59a83c8b8a60dbb66e28afe2662ac3f44b6c4c3e706706a53c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a73f116d3aea17649f0b5541fc7f46cae7f29124de304bc096430c18213b50c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec95e3ac15297ea0dc922afd34b91e0ea02dafa4b7e68036e62cc84cd97d5894"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df3d5ca261ba8eb2a9daae113c693228e31c6a0cc314c8df742cc73599a98881"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2bfdd55ac9c4336358943046cbd4a9e10e690c0a33b3a61f08020602fad43541"
    sha256 cellar: :any,                 x86_64_linux:      "806c0559ae24e4e1d4d1b142567d1056b001f63618a1d6936e595874ee2ff18c"
  end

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
