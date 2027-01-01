class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.46.10012026122900",
      revision: "857f7feb49a5ced8a028c0fe94144d5fd322ae05"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "0e6ab3003fbca7287d9cae05d701cef0667288ba116ad859fc4d6e8191ba815a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "68c64feaa76ed3d00d8448c7adb4a2754ca3d7d29b0b28be5d40ba7ae22b7f0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc20735767ec7621135e676354fff0d2ba090f9f458ba677e412046a4cded814"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80155381e51d138501e3d1ce2f08124c682308b6bcb6594cfd28d413b68ae999"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "abdb6c2e650139cf5df9e524ffbad296e2c2c2e299cd49cffdd81072ff6efff2"
    sha256 cellar: :any,                 x86_64_linux:      "23377a593a14d3c211ac4b39b7bd765ddb78e2c60153726b9cb944cb75e4c497"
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
