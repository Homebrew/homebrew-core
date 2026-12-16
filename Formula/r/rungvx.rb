class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.41.10032026120704",
      revision: "09e2cb2c0ff2eb87507274e664344ab42d79300b"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ddc42248e5fcb3bb28e8144cce55fc433bf07402858cd9e020ea666fa32217fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed5d904d6d53c61f8cd605b533bf7446904e5c999ca443711f63d3dc3d0fed6f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d44dfc4e2b3e4a48e4465d136ea2c8f37f2ba9d663de409d1351fd4f96a195b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53cbbf660edb23fa91200a5651a57df111b3a7d1c4f11407caadfc25e5d5c2e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "40fea5f244874ce1b1cbfb8db87f8fbc11a57c8036f43e4460ff2b225393aaad"
    sha256 cellar: :any,                 x86_64_linux:      "6b0266ae5df07bcd44c28799026b424de011379faf359a7b8e6eba6d9ae31e45"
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
