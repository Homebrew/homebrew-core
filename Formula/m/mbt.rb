class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.57.tar.gz"
  sha256 "074e6c7f35f8e252e00e8eda88e5ccb2ad6471243b8c924f3ecc753a07c4e82d"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "edede467ac5e62032a5da690dbf0cea387ce51754cea565d2d18c903eea20b44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d4af5b081846d1c39e6785bcf05f858a7d0581246d4c7511efd5a9fd090bba87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d4af5b081846d1c39e6785bcf05f858a7d0581246d4c7511efd5a9fd090bba87"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4af5b081846d1c39e6785bcf05f858a7d0581246d4c7511efd5a9fd090bba87"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6b8d6b4dba47a274ce7b7343ae5e957726712fc35a9425f902a65094f021503"
    sha256 cellar: :any,                 x86_64_linux:      "7744323f6a913ef10174aeb85782bbc4f0295a84d4cd27b2fff48a5dfba81756"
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
