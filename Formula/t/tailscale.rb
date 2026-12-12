class Tailscale < Formula
  desc "Easiest, most secure way to use WireGuard and 2FA"
  homepage "https://tailscale.com"
  url "https://github.com/tailscale/tailscale.git",
      tag:      "v1.106.5",
      revision: "9427c4b5d01e9f0374794cfa58dd3afd987f617a"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1fdd762e505493d409cf296cae7276e86079e23b18bfb02ba9231fc2b1aab0d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d66d6c5251382e7444ff5d9bb21538742211b31e103c710cc8cd1058a5185217"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d983d743174cc972405b71d996ac90ad9d109c0c37c7fed8afb89be90162b512"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "945fd394e7ffc0196339e0c5571cc814b5fd6be4a2df1a2063fa22042f2d24b4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb722d90e539861a3e0dc3a21f8f5806e9038b4fda725a1fdcedfff1b8041a75"
    sha256 cellar: :any,                 x86_64_linux:      "617a77ebd1ad9029a64eeb9bad6327a85dc84e1d681913b319b4d6f82ff6ed44"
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
