class Yoke < Formula
  desc "Helm-inspired infrastructure-as-code package deployer"
  homepage "https://yokecd.github.io/docs/"
  # We use a git checkout since the build relies on tags for the version
  url "https://github.com/yokecd/yoke.git",
      tag:      "v0.23.1",
      revision: "4b95f0cbf54ba6b36b530b5b6ee5ad6155407d8c"
  license "MIT"
  head "https://github.com/yokecd/yoke.git", branch: "main"

  bottle do
    manifest_sha256 "57fa574b313056181c070476db98cb8dbaa1aa1aeeb345c03ee144f11522592c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "51160ae3592fad5a39c86afecbe121fc1aff11e84b8613b6bb0fedf09676ea1d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73f1162caf4a23b83d0de87acae51a9263220ff166caaf484875e413e68de109"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0d7e418fad467165307b36d12bc3e42700edaf8dc13b088eb40878ff6fb3150"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0e8bb8524df0432c7aee71c20ab69f8b0cae2989ef6f60add816a857730f5e47"
    sha256 cellar: :any,                 x86_64_linux:      "28184c0a37d6dfad3fb0c65348a78d0732a75c2053e2747990f344a3544f399e"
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
