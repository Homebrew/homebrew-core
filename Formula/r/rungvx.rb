class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.43.10022026122300",
      revision: "fc672a10f4710d2bf61fc617ca5677779bb16449"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "0a2bd0dea6c3bbbd8899130dc885ddfa49b0b1b848db037c95c784b56444ba87"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4194f534992061e94ad59e16dc1c6fb2e10c699a84d5d49d2761e6812bb8e73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e80f79fd9dcfb6ea25af36779a3748b79aac12507d69d921c1be881e4871e971"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "da92a3b8965713f102924894912e6c7abc73b5a1f5f24ff423fcb6c217ef43cd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a501feba3847ed24e393a6a4eda720015c9152b1d9930924827a65446d12370"
    sha256 cellar: :any,                 x86_64_linux:      "051c8080309d3c6cf2b2ab1af088bac716eaae55f8477e849feb1e9f1d2cc57d"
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
