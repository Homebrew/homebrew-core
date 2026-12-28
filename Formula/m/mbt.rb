class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.75.tar.gz"
  sha256 "eca3ed43f7280032b9037b315fb113e1ad99146f08781956687285cd0de20e7a"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "71b40ff85008ac7e76fe0cd0c4ec70ddacef2e1756f98760d964e9a6c25dc8d1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b2ef736c1a5e75f9dbb3094df0116bdb3cf3380f5619bc01b64fa35e0d9e4437"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2ef736c1a5e75f9dbb3094df0116bdb3cf3380f5619bc01b64fa35e0d9e4437"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b2ef736c1a5e75f9dbb3094df0116bdb3cf3380f5619bc01b64fa35e0d9e4437"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c12767514311dd53aa313604641aac52064544d6e585d5ad018d792ba115a660"
    sha256 cellar: :any,                 x86_64_linux:      "7db59dbf4fa7c17169d91c3a96db29c1d8fc4c9663796944283f83822d7cef28"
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
