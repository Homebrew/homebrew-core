class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.43.10032026122400",
      revision: "3d50ceffad3b1d4ef8add9ce082257c084834fda"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4d81ed3c2f51452d655555b43a27c79317d4b2d25a4e187f2536645baf1ec818"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3185e77f7cda1008df223b51f0b642c8cb2d193bcd0466734a42e6076d41b6cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a127b32c9a4164dc8b4be04e87f883963eeab75e416585926eb9b188e8d6dfad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53e44c576a68710c4c85770bbd468cd8fc2a4fe5668043f1f6681b4d518a8797"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc020e9097c3869693ca425924360cb397c7123fafb3597b4d1dc9fa08055718"
    sha256 cellar: :any,                 x86_64_linux:      "06a6c827323817428ef3d9e4e3cc5d90f74164caf3566a2447cded85a4d6f913"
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
