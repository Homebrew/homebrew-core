class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.38.10002026120701",
      revision: "e0ff2f2f0c0b5ad43c537d65228f0b1b1321ba9e"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "19385ef7ca54ea32d6eefde36a4f06d6dd491fbfaff82da1f44852a202a87b91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1acf15eee5e5c13b7dd836c192455c5474f11229434dcf930d5e9a11fe99d899"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2ac222e1627c21a243e7b582d4ddecf2a2b306ec4ae2c1e35b8e32a9305ff0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "790175f655cceabb3ac04e5b3bf9adaf9cad2ab46156c3664373e96db57bea7c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea80ce3b1097386c86f0dc73add0fe7c4f275763ca9c0bd1d92a1a901534e08d"
    sha256 cellar: :any,                 x86_64_linux:      "fa4fd45bd8344fa3e75bd56b298eb4c71e8f972ac30c9b15fc25564be71287b4"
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
