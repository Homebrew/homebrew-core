class Eksctl < Formula
  desc "Simple command-line tool for creating clusters on Amazon EKS"
  homepage "https://eksctl.io"
  url "https://github.com/eksctl-io/eksctl.git",
      tag:      "v0.233.0",
      revision: "58b751a3d95f5a74139e85c833166b1554f1ffde"
  license "Apache-2.0"
  head "https://github.com/eksctl-io/eksctl.git", branch: "main"

  bottle do
    manifest_sha256 "6cf333fb5c4a004834dc4e81ee3e1911255d4b366faef4e5af11e0a3182c1edd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38bd19a5cb94f2c8d16f39fcbdc8e34fd82d409898f63003e0743685dc1b5293"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6c9d99f2f2b867aaa784cb419527635146027532442a5b0b204512d6f638dc7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6ea244c653665c7cc2e49a63e2eb87322733da49d1c169ee45aa9b45552ebc0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "66b9c960a4c38a6d25e2ca957df6ab19df92f3a579a17139d6c924fac58c8c87"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "676263bcdb7b9aa1f4d7a65b4e13e18de1a94d747f85b0f31aeccba327b4c32b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "binary"
    bin.install "eksctl"

    generate_completions_from_executable(bin/"eksctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match "The official CLI for Amazon EKS",
      shell_output("#{bin}/eksctl --help")

    assert_match "Error: couldn't create node group filter from command line options: --cluster must be set",
      shell_output("#{bin}/eksctl create nodegroup 2>&1", 1)
  end
end
