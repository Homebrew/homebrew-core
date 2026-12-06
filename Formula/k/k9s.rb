class K9s < Formula
  desc "Kubernetes CLI To Manage Your Clusters In Style!"
  homepage "https://k9scli.io/"
  url "https://github.com/derailed/k9s.git",
      tag:      "v0.60.0",
      revision: "04f008ac9822ce10cac1483a45e372ae75a6208d"
  license "Apache-2.0"
  head "https://github.com/derailed/k9s.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4a3d6760c9eb021952f64fc016409d0f4fb3f525eed29cdcbf4b4b81b19a6447"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35890e4aa8243b26ff2135be446120c12890ba4944eb7c9d7c0e7a327937d5b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ef8c942de3a799b8f0a44cab8f32992506ca57fbdbf7577259a50700f78c2b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c420e9a4f3b018244b6752c91c5998c7c3179d6394368614107366954fddb1e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "233370f0c45414889e2836573ee81fed8a9d92786ff0db012cd24ef44586b1d3"
    sha256 cellar: :any,                 x86_64_linux:      "fe64bd728cc2576c6d02c359fb16aa7b6499f5b4c6b4343e7a0eb7b5dc21eabb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/derailed/k9s/cmd.version=#{version}
      -X github.com/derailed/k9s/cmd.commit=#{Utils.git_head}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"k9s", shell_parameter_format: :cobra)
  end

  test do
    assert_match "K9s is a CLI to view and manage your Kubernetes clusters.",
                 shell_output("#{bin}/k9s --help")
  end
end
