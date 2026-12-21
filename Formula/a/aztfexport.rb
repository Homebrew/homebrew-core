class Aztfexport < Formula
  desc "Bring your existing Azure resources under the management of Terraform"
  homepage "https://azure.github.io/aztfexport/"
  url "https://github.com/Azure/aztfexport.git",
      tag:      "v0.21.1",
      revision: "76a00502db14a5cc41f4d14252528cdc55d86319"
  license "MPL-2.0"
  head "https://github.com/Azure/aztfexport.git", branch: "main"

  bottle do
    manifest_sha256 "26120d060a18fb8c9f8455239b25485d0640f824eb66df1392e262f9855bdf54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86cb1554fbb0f412f40e034dadb72f625c820260417a1cc25414e8ee8e92f649"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "86cb1554fbb0f412f40e034dadb72f625c820260417a1cc25414e8ee8e92f649"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86cb1554fbb0f412f40e034dadb72f625c820260417a1cc25414e8ee8e92f649"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c4492f9bdc91e05b7c5efa3257e5b836198e0f880402975c887dfb03a3e7966e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0fa704f013889fa8c11ff0663e2142b3cd1cf318cf0040cd0688484af6186b37"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X 'main.version=v#{version}' -X 'main.revision=#{Utils.git_short_head(length: 7)}'")
  end

  test do
    version_output = shell_output("#{bin}/aztfexport -v")
    assert_match version.to_s, version_output

    mkdir "test" do
      no_resource_group_specified_output = shell_output("#{bin}/aztfexport rg 2>&1", 1)
      assert_match("Error: retrieving subscription id from CLI", no_resource_group_specified_output)
    end
  end
end
