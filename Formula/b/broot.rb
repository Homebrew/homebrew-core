class Broot < Formula
  desc "New way to see and navigate directory trees"
  homepage "https://dystroy.org/broot/"
  url "https://github.com/Canop/broot/archive/refs/tags/v1.64.0.tar.gz"
  sha256 "bbe18883071cdef0e227768e89ff1c797450cd97449e02b007aab322ad3d9f44"
  license "MIT"
  head "https://github.com/Canop/broot.git", branch: "main"

  bottle do
    manifest_sha256 "969bbb278a71b676b98b0b6f209e9f04ad669e8014ad52f12741f153ee1058f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d0f9b25be2b5da314b5e89db69e7c61bc58ac823f23ff0cdf184eddcfadd2515"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02b8ee5c379510feda45837d35cf8fded53e655ec44ed04c20e7e2a1fa565246"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c425c6f7238e0f865e05e9dc1115be1f664c8633560aed596108ee91ab11ca1"
    sha256 cellar: :any,                 arm64_linux:       "9b1ca6b94171c96671900463f1a4a6a2024c1152a1441e983824da6b351a1e9f"
    sha256 cellar: :any,                 x86_64_linux:      "603979201d7f2c748a04695ce9db581edfe8a08e9ad314e942abccc763e3d2c9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    # Replace man page "#version" and "#date" based on logic in release.sh
    inreplace "man/page" do |s|
      s.gsub! "#version", version.to_s
      s.gsub! "#date", time.strftime("%Y/%m/%d")
    end
    man1.install "man/page" => "broot.1"

    out_dir = Pathname.glob("target/release/**/broot.bash").first.dirname
    fish_completion.install "#{out_dir}/broot.fish"
    fish_completion.install "#{out_dir}/br.fish"
    zsh_completion.install "#{out_dir}/_broot"
    zsh_completion.install "#{out_dir}/_br"
    bash_completion.install "#{out_dir}/broot.bash" => "broot"
    bash_completion.install "#{out_dir}/br.bash" => "br"
    pwsh_completion.install "#{out_dir}/_broot.ps1"
    pwsh_completion.install "#{out_dir}/_br.ps1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/broot --version")

    (testpath/"conf.hjson").write "enable_kitty_keyboard: false\n"
    (testpath/"test.txt").write "Homebrew\n"

    require "pty"
    require "io/console"
    PTY.spawn(bin/"broot", "--conf", testpath/"conf.hjson", "-c", ":print_tree", "--color", "no") do |r, _w, pid|
      r.winsize = [20, 80] # broot dependency terminal requires width > 2
      output = ""
      begin
        r.each { |line| output += line }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
      assert_match "test.txt", output
      assert_predicate Process::Status.wait(pid), :success?
    end
  end
end
