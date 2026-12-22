class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.68.tar.gz"
  sha256 "e03476a5e0736448a2a9934394d2b03e22a3e96004033fbeca12bd874e053398"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "87430e70ea9b02628690358256055e77dc089648e6ccc10deae1d3746f9a0ca8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f4aa69a4c732c203d18d99193fe1f42d72b826d2c54b9e90f59c08c66b4a83d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f4aa69a4c732c203d18d99193fe1f42d72b826d2c54b9e90f59c08c66b4a83d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f4aa69a4c732c203d18d99193fe1f42d72b826d2c54b9e90f59c08c66b4a83d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ebef18b1084a62672bbb644983224018c95cd6b6651790fd8d1fa28c57d58a8e"
    sha256 cellar: :any,                 x86_64_linux:      "de21239be81ce8ff469a000b9803180e1b2e0a8b164f20efab346530f3a70be4"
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
