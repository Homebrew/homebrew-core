class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.45.10042026122900",
      revision: "71277303160c5f7a953864862edbbd2570506e02"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "acbabe02ba2beeb5443bc646c7d90b03e0b88aac21f7f0d6f74d302e653953de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "407d7588e070dc7a529c61958f4032e5751b74e0984df6be7ea9b116d15ff67f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "83acf8e062009f0399d71d9ac3999ba38e3a162d58ea5430fb5d6f3937a62d01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "271b84598f0259f30a523ab6a938ca38aad4ae545b50e9753b89d33e6297e25e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e60243f2cb927ed276558619815e948b7d0de03c41aa0701e1c82f65fa487c4"
    sha256 cellar: :any,                 x86_64_linux:      "ed8fe9bb37d18dfeb8bfde4ef354a15dfedef7b3cc9df18003662d074adedb2f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/rungvx"

    if OS.mac?
      system "/usr/bin/codesign", "-f", "-s", "-",
              "--entitlements", "entitlements.plist",
              bin/"rungvx"
    end
  end

  test do
    output = shell_output("#{bin}/rungvx --version").chomp
    assert_match "rungvx v#{version}", output

    system bin/"rungvx", "pull", "alpine:3.20"

    info = JSON.parse(shell_output("#{bin}/rungvx info --format json"))
    # macOS CI runners are VMs without nested virtualisation, so `Hypervisor.framework` is unavailable
    if info["AvailableBackends"].empty?
      assert_match "HV_UNSUPPORTED", info["BackendDetails"]["hvf"]
    else
      output = shell_output("#{bin}/rungvx run -lockdown=false alpine:3.20 cat /etc/os-release").chomp
      assert_match(/^PRETTY_NAME="Alpine Linux v3.20"$/, output)
    end
  end
end
