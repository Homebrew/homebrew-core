class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.45.10022026122900",
      revision: "c553cfac94ebaf3025de0c44f80ddb40cf99495f"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "196ceeaf0d723c8eddfff2d080e3b2a83a2b458cef15600d1a2925244127d6bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c46b6ab8879d7b0e1ecb3cfbd6700c5968919d7d27e807cea875175d77581a8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e55ba5e631f6b4ddc57808c3406f8af3739abc0ccfef44665fed181684c6da8d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32e4bae0dd9b70baecefb8381b2039eeb847344fd7260f469b4560aac5ab9689"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "04c7312492f9b9c3fde48a3c1fd5f90b9254fe50086ff0ad810c287bc2831628"
    sha256 cellar: :any,                 x86_64_linux:      "ad99794c7ba1a253ad0e4bdc6c7b7a0b54104a47a7c29d0e8e4557fd4d870460"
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
