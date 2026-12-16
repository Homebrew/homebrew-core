class Cloudflared < Formula
  desc "Cloudflare Tunnel client (formerly Argo Tunnel)"
  homepage "https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/"
  url "https://github.com/cloudflare/cloudflared/archive/refs/tags/2026.12.1.tar.gz"
  sha256 "dfe0d9e3d3f7bdd497109f6238db745246f11ddd07366fb780438d79fd62ae1e"
  license "Apache-2.0"
  head "https://github.com/cloudflare/cloudflared.git", branch: "master"

  bottle do
    manifest_sha256 "f453dea4693ece18d3c6d2a9881c0566774678cc7925e024923d4f40c0b3edd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4db2bbca50d671e709d829bd83c825d2dc540d5eabf14f3dca91f3a1734456a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64c57a7ef8c9291f5d9fb19c824ff33241cf08cfbc37c73156c177410d1248b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c7208601bb847913630661db3bdeef3f9452e62eb67ccaafbaa5fe75f077afdd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "943cf489bb9dffb241918d117b0decafda42363aad0fd5acc1bfbe1ce862f307"
    sha256 cellar: :any,                 x86_64_linux:      "0ce28c69cc47ee2600c1a10d01b4e6030061db7509a558acf446da40733a335f"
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
