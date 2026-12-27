class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.44.10022026122600",
      revision: "1e186b77fe9e4375ffefc3c534677858f70864b8"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d23b83d40f2bbbc60fd51b89313317bcaa2417985c56b088322be94abc173f14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d1a55b1439de052daf9637d7d229c951a954a747531a9d59d131c1d6d15057e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "073dc9315d697e6636cab60c0dee750436e2c90c44656e75142014664ad76060"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e610dab7f3b1c7c95929b4aa23d8d7b972b2d4baf27b828617d6440dae7f868d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61fa468666effac408178840f18de4803b869ba0085211ac5a40a7bb0ec7234d"
    sha256 cellar: :any,                 x86_64_linux:      "0d7a8728fafcc05763a3ca5a995c3fb10f324b86326737f4ce4557941190ce3a"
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
