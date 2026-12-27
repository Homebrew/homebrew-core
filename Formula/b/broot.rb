class Broot < Formula
  desc "New way to see and navigate directory trees"
  homepage "https://dystroy.org/broot/"
  url "https://github.com/Canop/broot/archive/refs/tags/v1.63.0.tar.gz"
  sha256 "e3543b9946ec281a30168ff8e5781775b9d5a7be38741ea56bd5edf2a7f2480a"
  license "MIT"
  head "https://github.com/Canop/broot.git", branch: "main"

  bottle do
    manifest_sha256 "160cb4abe20ab94ec4208ab060401c8ee15df1bf0eede10880e8fba4a77d7820"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1b873f65c37f99d98352d37fb37dc6b1b064ff1885718437bb8eaf80c6603fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5458f3bf86249c7d2b4c46b6904a97b11101ade789eff756d5b70ae1a7936d78"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "336b65d8d0b57b262158e75d15f7549063cfd89b9d6047e80d75d7a5a0a8d0f9"
    sha256 cellar: :any,                 arm64_linux:       "10b3d34583b907880b373d1522a55f85261e05f66bc6a222e15e0043a2d209f5"
    sha256 cellar: :any,                 x86_64_linux:      "668bf5560ab70f5bc6dc7ed862d3f0016dd140cb6c35b204c6ee01914e611cea"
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
