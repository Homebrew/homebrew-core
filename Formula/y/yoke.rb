class Yoke < Formula
  desc "Helm-inspired infrastructure-as-code package deployer"
  homepage "https://yokecd.github.io/docs/"
  # We use a git checkout since the build relies on tags for the version
  url "https://github.com/yokecd/yoke.git",
      tag:      "v0.23.2",
      revision: "68779d1975244570b98d0c682ddb4b8dfdc32e82"
  license "MIT"
  head "https://github.com/yokecd/yoke.git", branch: "main"

  bottle do
    manifest_sha256 "fd7d2b94bd5185f8e15be74fbea2e6acf1f5ba2c3af6f91bd52fc101d7c9b4b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91d6d36589fec89420a8e322a396ba595bb696ee7243a9a3db78fb83331d93a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ddbde6c91c43a46968528c50d381d7a8112aea792655675a53e15eb2217c2286"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5988238446b55da9db7964e35601cfdd85ca41e94c8132959ce04ba30e3bbedb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6cc058c1da27c4ed497a823958a16627ae5093eef1be19575060c7e75b3b0189"
    sha256 cellar: :any,                 x86_64_linux:      "f451b63335236952ad60f6b968f0472c2a2487a7f262df5157eec4f4d2bb5013"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/yoke"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yoke version")

    assert_match "failed to build k8 config", shell_output("#{bin}/yoke inspect 2>&1", 1)
  end
end
