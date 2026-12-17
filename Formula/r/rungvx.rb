class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.41.10052026121400",
      revision: "755c432b8f5fd334e2a7b13c19ad9a9a17a149a7"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c74f28de142ad3678042020725ceaf6dda878de6999862357e9e6e997bf10873"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "205ef823e3ba301ba3697cb10227b43c643f0ac377c4a6f7ebbeb2d175e9f660"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4cbb466cd2e84b4d6d7c36534feadd55e697565d847128557e4b4a888b8af982"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ab3c2597ccb7fbf63f8580dd4751e30e61ed2ce76e30b3f8120739aea3b2733"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f699662c8293a75c863f08bed39dca6fd40a1ab6b3d91e9808b90f827714551a"
    sha256 cellar: :any,                 x86_64_linux:      "f1a56d71a82a6f6a5f6aadab61f1c539354e7956a8416bb2881338b348e56231"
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
