class Hubble < Formula
  desc "Network, Service & Security Observability for Kubernetes using eBPF"
  homepage "https://github.com/cilium/hubble"
  url "https://github.com/cilium/hubble/archive/refs/tags/v1.20.6.tar.gz"
  sha256 "ded5d306e8a23004635540deaa886ce69e65ad3c681d788056a8b501c69b6e84"
  license "Apache-2.0"
  head "https://github.com/cilium/hubble.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5771e4431d48f31c00cdeea6ca2bf7b1cc419efda503d972ffa77ef3cd72071e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aab4964fcfb31dd52e3e8431a9b46d75dcd5983c9c68ba71f97a8ecc3a9ac1dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0a3eebfcca90e6030053543ed689f407932c9de866cb405e1f9beb861f9f827"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b3b65490a0a7c3118fa44c7bd6e711c4c7d0c4aa86a7bbc280d2e514c5de76a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1867e576163854e11752ffdb3583ec2e08df3c05bb1377d67d49cda4f2ca3bc0"
    sha256 cellar: :any,                 x86_64_linux:      "3bab1369c15f036340d09f2efb597482e8be6dfc5183f6568dd520bbc6253810"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/cilium/cilium/hubble/pkg.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"hubble", shell_parameter_format: :cobra)
  end

  test do
    assert_match(/tls-allow-insecure:/, shell_output("#{bin}/hubble config get"))
    assert_match version.to_s, shell_output("#{bin}/hubble version")
  end
end
