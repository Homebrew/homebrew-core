class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.76.tar.gz"
  sha256 "8ac2b0e7b2067e09897256a691935c713bfee870795cc323359efba51729ab1d"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "8ab78b517b6b83fe3e4f68360269e23b562387f722f2e42917156ad42870b7f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b3976977251af235f7ddec83c44798c8af3004c883c2454907a70f01b5ba2e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7b3976977251af235f7ddec83c44798c8af3004c883c2454907a70f01b5ba2e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b3976977251af235f7ddec83c44798c8af3004c883c2454907a70f01b5ba2e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a0dc1048076356e63d4762d48d50cde07a8c9faeb18c60743905fddec8681cf3"
    sha256 cellar: :any,                 x86_64_linux:      "823235e0d9fb778c999b8d3dd9bb7be7e12611abe830d01e6614957eccb4cc30"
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
