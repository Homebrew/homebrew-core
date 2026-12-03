class Tailscale < Formula
  desc "Easiest, most secure way to use WireGuard and 2FA"
  homepage "https://tailscale.com"
  url "https://github.com/tailscale/tailscale.git",
      tag:      "v1.106.3",
      revision: "7e9999a533f50c39f18919e1879bc48cd963036c"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "453470a373e18c8b8ccafa2631431234e40a2afa3253ae7688fbe5991c020a23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a68ff914e2b8beb7de229de1ce2e151b3c41dfdbf8158fc17ecfbe696bb789db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8b3dc0ddb60833248213be17c6cf4f669caa1b1e4a75c762936cb1b9b890732"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af569e4cb9f920f3ff463bc2a21c6b7eba4db951f59ce491ef5f3e66a00ba2b0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d73da70daf84d4226aeea1f1f70e029b20b1555ec83ef8577afc11ae9fd037c5"
    sha256 cellar: :any,                 x86_64_linux:      "a823fff306aa3d99b247b33fffa61182e125521e860eee9abd4640f7746585eb"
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
