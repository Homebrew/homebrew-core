class Cloudflared < Formula
  desc "Cloudflare Tunnel client (formerly Argo Tunnel)"
  homepage "https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/"
  url "https://github.com/cloudflare/cloudflared/archive/refs/tags/2026.12.2.tar.gz"
  sha256 "e3d378cd68010c3f911b9ca33b3b3ea434de21ad5b0863ed5ceecaa311247a4a"
  license "Apache-2.0"
  head "https://github.com/cloudflare/cloudflared.git", branch: "master"

  bottle do
    manifest_sha256 "0f44a591e0905dbe5b8dffab7e9a4ea8cf73d250bdd7b07064b0b36696e3dc08"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7a287782b539caf77af84561cd79574045a8c6024a6db51a94a28c9165a5832"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61e004b967a549a67c03e0f9b56a9ad2c08b9ba49c9d3863fff70e4e5b3da03e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e654c76b8148ef66aa58dbd4a779f16fe294f77c72d7d19e793c2829752c501b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd3644fbc711f09245df00ecc5ad22e0819a02db9abb89d698f505ecdf4d7a1b"
    sha256 cellar: :any,                 x86_64_linux:      "ded7bdb5a02ce4c5d8551897650bca7a8957f3219e02081a5012cd57de664e5c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # We avoid using the `Makefile` to ensure usage of our own `go` toolchain.
    # Set `gobuildid` to create an LC_UUID load command.
    # This is needed to grant user permissions for local network access.
    ldflags = %W[
      -B gobuildid
      -X main.Version=#{version}
      -X main.BuildTime=#{time.iso8601}
      -X github.com/cloudflare/cloudflared/cmd/cloudflared/updater.BuiltForPackageManager=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/cloudflared"
    inreplace "cloudflared_man_template" do |s|
      s.gsub! "${DATE}", time.iso8601
      s.gsub! "${VERSION}", version.to_s
    end
    man1.install "cloudflared_man_template" => "cloudflared.1"
  end

  service do
    run [opt_bin/"cloudflared"]
    keep_alive successful_exit: false
    log_path var/"log/cloudflared.log"
    error_log_path var/"log/cloudflared.log"
  end

  test do
    help_output = shell_output("#{bin}/cloudflared help")
    assert_match "cloudflared - Cloudflare's command-line tool and agent", help_output
    assert_match version.to_s, help_output
    assert_equal "unable to find config file\n", shell_output("#{bin}/cloudflared 2>&1", 1)
    assert_match "Error locating origin cert", shell_output("#{bin}/cloudflared tunnel run abcd 2>&1", 1)
    assert_match "cloudflared was installed by #{tap.user}. Please update using the same method.",
      shell_output("#{bin}/cloudflared update 2>&1")

    return unless OS.mac?

    refute_empty shell_output("dwarfdump --uuid #{bin}/cloudflared").chomp
  end
end
