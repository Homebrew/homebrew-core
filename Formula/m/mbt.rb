class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.74.tar.gz"
  sha256 "5058e0108212edc59888c2f70a9871db216b3a648547c5894b456fd8561b762a"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "60fd67cd4dd3725908c93f578eb8e728f2d9b09992838fbd56d30571a07637a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7dd0dbe47efdaf5feaacec98865ed74e3f3efaf62ec1e02ce6e3a0164e28b5cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7dd0dbe47efdaf5feaacec98865ed74e3f3efaf62ec1e02ce6e3a0164e28b5cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7dd0dbe47efdaf5feaacec98865ed74e3f3efaf62ec1e02ce6e3a0164e28b5cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c857eb1251a73171b2e26486a5e30ea40075cf140c263f2477fded8d9d3daadd"
    sha256 cellar: :any,                 x86_64_linux:      "fd5db8521c4c8b68405aece19ba6ea40bcf112b9a4cd86935ce44bcd7e350ec4"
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
