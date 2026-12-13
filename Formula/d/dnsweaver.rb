class Dnsweaver < Formula
  desc "Automatic DNS records for containers, VMs and clusters"
  homepage "https://maxfield-allison.github.io/dnsweaver/"
  url "https://github.com/maxfield-allison/dnsweaver/archive/refs/tags/v3.7.0.tar.gz"
  sha256 "4a37bfdff4e6b05ef0ada5f182d5b5532fdb677eee68decb999752ced72c8506"
  license "MIT"

  bottle do
    manifest_sha256 "df9d5386a6f8c1281c4208422942e9a72c1ca5ace9a995c27d4811530e9379c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "abaeb5ffa99f12d341220360b6323a5db7aaf88d9dbe67e296dadad4d439a0f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9bf5d8c8a6e81d49fbd0cfa0dee906079934f35d3bd95475dbcc0a9c40acab95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d36bd3b18906dc97e71c09f422437a2a7a5629756e1771ed8b4eaf28342028e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee750255ae7c0dad32604f3da4c76daa63cdac019fbccdf5d2fc9b289905b790"
    sha256 cellar: :any,                 x86_64_linux:      "a5b0328df8442f5d37c2c26bfc6861747547ce4c65bf342e38ef4a0ae6023095"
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
