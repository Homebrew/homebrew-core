class Rungvx < Formula
  desc "Run unmodified Linux containers and ELF64 binaries in an unprivileged process"
  homepage "https://github.com/gfire-sigs/gvx"
  url "https://github.com/gfire-sigs/gvx.git",
      tag:      "v0.42.10012026121400",
      revision: "14e729cb779006b7b691003c6d92b7779f3cc1ca"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c9ebfd003070674636cac1ff1ebe622f36b8bfae7722195948786e2385ffc9e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33dbf44f8eb87ccb2b35a2ad932238f0f933c1cf55418c62475855fe7ad88f0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "48e2e9b679bb558b730929210ab8f65a3b8e94a8af0cac6b2b74acd448cf0fe7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29a83593adf10e87c4d5d945ef8ce6e9a4cda1cefb9603bad09867e4d063f991"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d4949a2fb6eebfb5038bb7456245481de817f297272fc323a7e3211cc95bdee5"
    sha256 cellar: :any,                 x86_64_linux:      "a83c10a9f385137c950799d82b2e1c45c6a0805da71f96724077c454f43d45ce"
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
