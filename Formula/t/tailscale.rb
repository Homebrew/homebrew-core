class Tailscale < Formula
  desc "Easiest, most secure way to use WireGuard and 2FA"
  homepage "https://tailscale.com"
  url "https://github.com/tailscale/tailscale.git",
      tag:      "v1.106.7",
      revision: "d2641f8fb86254fe12d145ff57e6846603ef0257"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9b5ca1293fd9fdc63ec8d4f52adf4f21f781b1b14f6e77b3c6c75ac1e7159100"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4adb294560d845e9885dae9e132056e641f254e2301ada556da110446152c647"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95fc034974089609b651537758bde0874a4afe3b397352aaa89cd2c400c3d51b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b52ac0f4713fe7d1c95e6d3528cc366194989803a58f794715c3507650aafec9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e9da863683e39aae60e19d6227ce27a328de82c6ef4e22329adcd237324e0f6d"
    sha256 cellar: :any,                 x86_64_linux:      "a150c534c4e5eb35227e05c88025de1e837609071b6a4b89a6ab542ce8db3ecd"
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
