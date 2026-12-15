class Tailscale < Formula
  desc "Easiest, most secure way to use WireGuard and 2FA"
  homepage "https://tailscale.com"
  url "https://github.com/tailscale/tailscale.git",
      tag:      "v1.106.6",
      revision: "bd219a1824803eebe7d61aa7454d94c684f2d22d"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d72c5ab31aa71a0d23d5000fa2041b95de23e63c29bd693e808582fce237ed2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "36f9f32cddf85362290b9c077e802fc1384d8a6b81a202bfdf70c79c8394723a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9309f79047af163f51f53920cc8b5761a0dd44c47fb4bd984a0e5f0a038c2f76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f34a45ba51787251610827638a61125332f12220540ecd3213e757034f3c5146"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f396743f0ab8bec92d910a3074bbd09c025068c7f86726c92ac4f15a3519f591"
    sha256 cellar: :any,                 x86_64_linux:      "0af191efaf8b3723f2cd1b2332b3e10dfab089bb7b93d30ee70708c3c017aefd"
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
