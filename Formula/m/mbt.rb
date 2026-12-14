class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.56.tar.gz"
  sha256 "65cd03d7ea9e26b8b9d3d1cea614c3ee9113f5e7519a90326374ecdee281388a"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "69d1a00212ce13c8f1771cf5bd0944e7b119b11571a73559863df40bf6c14b87"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e001b09a14c13d94a576efa7d4f3f2d362897b28e5437e362bbc74baa18981e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e001b09a14c13d94a576efa7d4f3f2d362897b28e5437e362bbc74baa18981e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e001b09a14c13d94a576efa7d4f3f2d362897b28e5437e362bbc74baa18981e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3e4a90c74bae39681806988fed8753e735221ece22f3ab9b13490b8800ba0d04"
    sha256 cellar: :any,                 x86_64_linux:      "b2283c6cace868f19d393c45c03cb69827f3e69b8ef1cd42cbe2a065c2c78a37"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.BuildDate=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match(/generating the "Makefile_\d+.mta" file/, shell_output("#{bin}/mbt build", 1))
    assert_match("Cloud MTA Build Tool", shell_output("#{bin}/mbt --version"))
  end
end
