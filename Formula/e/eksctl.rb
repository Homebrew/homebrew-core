class Eksctl < Formula
  desc "Simple command-line tool for creating clusters on Amazon EKS"
  homepage "https://eksctl.io"
  url "https://github.com/eksctl-io/eksctl.git",
      tag:      "v0.234.0",
      revision: "b2b0d187ddda4bc531668a97df173bb1bc4d956b"
  license "Apache-2.0"
  head "https://github.com/eksctl-io/eksctl.git", branch: "main"

  bottle do
    manifest_sha256 "e3a33cd735785bebe90a4f9e780e8b789804487cc4793a2a0ef4cf9c84eea8de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5275de01e089d17b16936d0a5947372981f4eeea9034513700476ac8702860a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61797d7f110d4ea3308f6d4120b23cb2b691724ff2e601a0cd0964ac1a40402b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4384813697f8b75a5edee85f0a6ec4e3c24b9074a1f7af4c9d5e3a0fc0a8bef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e006f461d58be46cc628bea6da060780b4ae48542f1610edf3dcb8df4dc4bd61"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c3c62dd10e41677fd48499f3bc9696b259c25890a33f46181d5b2fd46cc6b65f"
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
