class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.70.tar.gz"
  sha256 "c9209a342bf24d487cd1365c108926774b01e8a33473c586ce26d2bb146b4581"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "8f23650c0ca4ce9c9c348f115ebf0c78eb9c9f4bfe0e4ca2f097d5da038dff75"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c463bda201c01c5b6baf4a35f0379393aeb15f4c0c67d3966b86a61696fb698"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c463bda201c01c5b6baf4a35f0379393aeb15f4c0c67d3966b86a61696fb698"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1c463bda201c01c5b6baf4a35f0379393aeb15f4c0c67d3966b86a61696fb698"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "075534fcfa217516d3d3354ddc8414b5fc13865db99ad9ec4868893191723870"
    sha256 cellar: :any,                 x86_64_linux:      "5c079551c07fe87172b9b68f8c25292d254b717040707414e23d8c643764fc1b"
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
