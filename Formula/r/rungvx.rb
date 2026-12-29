class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.45.10002026122600",
      revision: "b0a8dd1094cea4e0df176f28cc660f3289581de3"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ad9ace7d0b1f234b7fdfd032cc5d924fdfeb62d216569f8ca96c134e3b318e85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6907c322785e39ebf641fc01922bf72e417a94bd002400d58fd8adc346597f81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2390af5bf022dd7ee8752879c805b5cbf6b9fa98b0b2c9dc1ffc29eec46f643f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "24bb92dda15f43a7018da595ca43285c3e4d120f1ac8041794053e46608ebbc2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "30c5426837bd765ca9415c77319b280db16b2752a891e8a8ecce68cd6bab6fac"
    sha256 cellar: :any,                 x86_64_linux:      "87f177b538649917e1d2d9c0b3ff4841b1ef930d19d701ee88b9b15644e9e97f"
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
