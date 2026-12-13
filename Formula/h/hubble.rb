class Hubble < Formula
  desc "Network, Service & Security Observability for Kubernetes using eBPF"
  homepage "https://github.com/cilium/hubble"
  url "https://github.com/cilium/hubble/archive/refs/tags/v1.20.5.tar.gz"
  sha256 "eb31a0e3c4fd21528b644afc79387f1d227ce3cea8a89a361a789d091b18e519"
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
    manifest_sha256 "ab8de8f6ac64745d40bf5d0d34cf21c08b00739c2390d8e549706d71db812e1a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aafe157cf38a04d148cb1bb4e773e87ffd9cb5f677d7c2be0e9d01eb2e347def"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ba15afa1dd47862d0ec3ae8bf63b0bf22020aea13ea303fb70415e9e174818c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc19c35501712602bbd12ffa5a2df1520055a8cd8b7343cb01bb47dccf13851c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a602cc59ac212e59bbd96b542482449332822d7d22b1e1528c4e2ffd4619dc0f"
    sha256 cellar: :any,                 x86_64_linux:      "0613f5c04be188746a22001b3fa149054ec2d7d2d73221bcd3bce8b8ab79f568"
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
