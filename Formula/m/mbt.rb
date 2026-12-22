class Mbt < Formula
  desc "Multi-Target Application (MTA) build tool for Cloud Applications"
  homepage "https://sap.github.io/cloud-mta-build-tool"
  url "https://github.com/SAP/cloud-mta-build-tool/archive/refs/tags/v1.2.68.tar.gz"
  sha256 "e03476a5e0736448a2a9934394d2b03e22a3e96004033fbeca12bd874e053398"
  license "Apache-2.0"
  head "https://github.com/SAP/cloud-mta-build-tool.git", branch: "master"

  bottle do
    manifest_sha256 "0d4de2dab5ac6fc62f13e865e37ea9b0408545baca2b9e2754a1acb16d1821f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5c2387b60bf40a166b80762e9b9c6c38694d57187d10f1555d1676ce9078092"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e5c2387b60bf40a166b80762e9b9c6c38694d57187d10f1555d1676ce9078092"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5c2387b60bf40a166b80762e9b9c6c38694d57187d10f1555d1676ce9078092"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a1ca787d85a9f86a1d55a789c7f36bf49801d676e8243fda0c7f8fa5f4bc4329"
    sha256 cellar: :any,                 x86_64_linux:      "05f6def7f28954a1e9049ad3b14080dca49238d8ce7ced63578edc1216110f33"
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
