class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.41.10012026120704",
      revision: "391a90bd6990f61388d39a7698927f3f1516ba9b"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "6540fc09b67f8943da832f523b0435341704ebd458880d2d0ae4cb3fbd478f71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bdd72beb689dc99cf938e3a1eda4e56a83c6ef83fab62da3c8fb51fa5cc9a0ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a62e5b8c05b1b250f42b9763f9d7c695d77210dfd0bab1d41928e032d8d7c506"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bbfc18e05450cd8e304f8b6e4022f17802b2b94ef8dec23fe8348fbda2900c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b2162a4d215506277be8e5c593cac0e54afe5fc945166482bc22bb0232cff7c"
    sha256 cellar: :any,                 x86_64_linux:      "54e4cc97fa84a68023e86d0c08c98750f1e7bdea14d6e9196eff773a8a1cb8b3"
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
