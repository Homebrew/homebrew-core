class Vfkit < Formula
  desc "Command-line hypervisor using Apple's Virtualization Framework"
  homepage "https://github.com/crc-org/vfkit"
  url "https://github.com/crc-org/vfkit/archive/refs/tags/v0.6.4.tar.gz"
  sha256 "ff496bd6ee6772ed070f286c4282a8a2e2f5231d4f8e98b2255b883ba69af42d"
  license "Apache-2.0"
  head "https://github.com/crc-org/vfkit.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "0a51561197d912780971698622ae0190eb846b71fbdc7e8c429c82b2d82a6093"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd722a1199afd7239117f2e4ce0f9c5bbd6b97b0d2cc5a0bb0087461349e9327"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "999081bd05e6486f166e3ce7952f9e0ee9ec6ab2d11a877c07ea3c5358d859b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0736e9540d0f362cb27c699d6e84059b83ab0d40d1ca2d594e24b53f734e55f5"
  end

  depends_on "go" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    arch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    version_ldflags = "-X github.com/crc-org/vfkit/pkg/cmdline.gitVersion=#{version}"
    system "make", "out/vfkit-#{arch}", "VERSION_LDFLAGS=#{version_ldflags}"
    bin.install "out/vfkit-#{arch}" => "vfkit"
    generate_completions_from_executable(bin/"vfkit", shell_parameter_format: :cobra)
  end

  test do
    version_output = shell_output("#{bin}/vfkit --version 2>&1")
    assert_match("vfkit version: v#{version}", version_output)

    # start a VM with non-existing kernel
    output = shell_output("#{bin}/vfkit --kernel foo --initrd bar " \
                          "--kernel-cmdline baz 2>&1", 1)
    assert_match("foo: no such file or directory", output)
  end
end
