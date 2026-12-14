class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.40.10002026120704",
      revision: "59ddf1189493aaf49028cd673cf16521eed30330"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5c8dc948173faa24bf82970c09784e4b887f9e1e430cd4e1ba92d65a6f6fed33"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce6617eb3d13e9ee3eea2c775d7547584ce6b69a20c1b4f3c78557918f96effc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "48ca0fe72223f6a7f7bb563c1c3179c22bb3c60fa203541ccf38f358d3b3f8fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "940d418a61a47a8b8866e9d1a960fb94c0ed34acfc1cf6382809628cfe2c9526"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1756d057bcd09d66e62c11faa496036cafef70739388ef266e61be043307f6ed"
    sha256 cellar: :any,                 x86_64_linux:      "8c9c4c8935797d3280623ed2d481abd18eda2dc00068ec56ed32ab5a75faf92b"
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
