class Sonobuoy < Formula
  desc "Kubernetes component that generates reports on cluster conformance"
  homepage "https://sonobuoy.io/"
  url "https://github.com/vmware-tanzu/sonobuoy/archive/refs/tags/v0.57.6.tar.gz"
  sha256 "f166bedb13d1a598b232dac5fe488abbbb8cc076b973660476612a00d4cec245"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "306bec4cfea43d550b7f1ab5750268ebbb3f3433d4c7713630fcb9930ffb4e36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4f21f61e9d481da3cb13d64bba72d448bef8836c848f1666b26a9c18cadc2e07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f21f61e9d481da3cb13d64bba72d448bef8836c848f1666b26a9c18cadc2e07"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4f21f61e9d481da3cb13d64bba72d448bef8836c848f1666b26a9c18cadc2e07"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "285925087cb98a58c6f6f2543dee5ea66516487e55be49cac5d83e90ebed9ae9"
    sha256 cellar: :any,                 x86_64_linux:      "245e55cdb3dede95b86a1eee8d09d6485b019e4ca33514f0b6549549425d478a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/vmware-tanzu/sonobuoy/pkg/buildinfo.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"sonobuoy", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Sonobuoy is a Kubernetes component that generates reports on cluster conformance",
      shell_output("#{bin}/sonobuoy 2>&1")
    assert_match version.to_s,
      shell_output("#{bin}/sonobuoy version 2>&1")
    assert_match "name: sonobuoy",
      shell_output("#{bin}/sonobuoy gen --kubernetes-version=v1.21 2>&1")
  end
end
