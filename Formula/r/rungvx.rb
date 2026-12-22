class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.42.10022026121400",
      revision: "48cca76e79d516effe274c3ffee5f6ddda89ee12"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "b8061e91f0c04f4583354ef717faf99ae668770d2256a1c1ecd82aab6f546f1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8cecc57b783d94f6e50b154a20e44ca5ad636a1caf44786dc4e24e793f49c9e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61a7c993068aaf3b623369bcde50912626afc648e62ff65a34d3984a976c8f2b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b325c525490efedb920db8fa05e7f3ca5093730d7f3201b19b040c43d55929c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0fbccf69fe343c7f2be868c554f241e047ce1ca867857efff4c7db2504ad05ac"
    sha256 cellar: :any,                 x86_64_linux:      "1128f8dd99aa44c83a77c47d734f68e8512022f9f709c6520b3caebdc4e70abc"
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
