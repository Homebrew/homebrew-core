class Proxyfor < Formula
  desc "Proxy CLI for capturing and inspecting HTTP(S) and WS(S) traffic"
  homepage "https://github.com/sigoden/proxyfor"
  url "https://github.com/sigoden/proxyfor/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "668ba69a44a9b41a9a5c4f22e44d38fa196ae4d9dcd726e7cf5182bb394fcaa2"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/sigoden/proxyfor.git", branch: "main"

  bottle do
    manifest_sha256 "478f776b511eb0ba0f0ffc2b094f4730df384dec51cd81c610b618f410f724d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71db799afa62a1187f1478dbcb62ae20e26d435a703e55008719e25bfe07fa3e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1d135a10ae92dd5235cc89d063a61890773b92afa5e2a0cb7937a92961bd822f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb9b3dfe9f0375f2df684a8776541f237a4e82e779c6914dd46ecbe1d9a1e93f"
    sha256 cellar: :any,                 arm64_linux:       "83c1a706543b7a58087715dc78c197b63900e443fd1043ab2b4249ece2aea69a"
    sha256 cellar: :any,                 x86_64_linux:      "19ca7778c50a247ad184641af0456ab2c3d0ed100d8139a19be0d568f8dab2da"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/proxyfor --version")

    port = free_port

    require "pty"
    PTY.spawn "#{bin}/proxyfor --dump -l 127.0.0.1:#{port}" do |r, _w, pid|
      sleep 5
      system "curl -A 'HOMEBREW' -x http://127.0.0.1:#{port} http://brew.sh/ > /dev/null 2>&1"

      Process.kill("TERM", pid)

      output = ""
      begin
        r.each_line { |line| output += line }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end

      assert_match "# GET http://brew.sh/ 301", output
      assert_match "user-agent: HOMEBREW", output
    end
  end
end
