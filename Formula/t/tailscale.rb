class Tailscale < Formula
  desc "Easiest, most secure way to use WireGuard and 2FA"
  homepage "https://tailscale.com"
  url "https://github.com/tailscale/tailscale.git",
      tag:      "v1.106.4",
      revision: "495fc46e0376ace00c2c941cafd9d43a7be01e73"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "617207ef4fb3c75e97f50451c85d2f5060a5feb20a8a879ebae7151d00f0814d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5086f9a5c5ae0ff25112acd026bec99ad9d57d6603c4e10e684ee13e829ede6f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "774b4c990c23aeb19b41291e9bca808a9154f3976fca233faca557556b9fe0f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f33782cd09d795f10599fe8d4b07a89a6e85c7d0582d019e9b7b1f44ffef4e5b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd519084bd86bd50f51c2fc5960a9c2c5a3cd81eee9d0a393e4f79a3d19f8e98"
    sha256 cellar: :any,                 x86_64_linux:      "25c0f0061fd40c06c09bacab1963767a2bbccbac392ebfdab2295731545cd8c9"
  end

  depends_on "go" => :build

  # `test do` block runs tailscaled, which attempts network connections
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    vars = Utils.safe_popen_read("./build_dist.sh", "shellvars")
    long_version = vars.match(/VERSION_LONG="(.*)"/)[1]
    short_version = vars.match(/VERSION_SHORT="(.*)"/)[1]
    git_hash = vars.match(/VERSION_GIT_HASH="(.*)"/)[1]
    ldflags = %W[
      -X tailscale.com/version.longStamp=#{long_version}
      -X tailscale.com/version.shortStamp=#{short_version}
      -X tailscale.com/version.gitCommitStamp=#{git_hash}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/tailscale"
    system "go", "build", *std_go_args(ldflags:, output: bin/"tailscaled"), "./cmd/tailscaled"

    generate_completions_from_executable(bin/"tailscale", shell_parameter_format: :cobra)
  end

  def caveats
    on_linux do
      <<~EOS
        tailscaled needs root privileges to configure iptables/nftables and DNS.
        Start the root service with:
          sudo --preserve-env=HOME brew services start tailscale

        To run without root, use userspace-networking mode:
          tailscaled --tun=userspace-networking
      EOS
    end
  end

  service do
    run opt_bin/"tailscaled"
    # See the caveats for userspace/non-root mode
    require_root true
    keep_alive true
    log_path var/"log/tailscaled.log"
    error_log_path var/"log/tailscaled.log"
  end

  test do
    version_text = shell_output("#{bin}/tailscale version")
    assert_match version.to_s, version_text
    assert_match(/commit: [a-f0-9]{40}/, version_text)

    spawn bin/"tailscaled", "-tun=userspace-networking", "-socket=#{testpath}/tailscaled.socket"
    sleep 2
    assert_match "Logged out.", shell_output("#{bin}/tailscale --socket=#{testpath}/tailscaled.socket status", 1)
  end
end
