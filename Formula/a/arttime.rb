class Arttime < Formula
  desc "Clock, timer, time manager and ASCII+ text-art viewer for the terminal"
  homepage "https://github.com/poetaman/arttime"
  url "https://github.com/poetaman/arttime/archive/refs/tags/v2.5.0.tar.gz"
  sha256 "7f90fb45232b7aef3831cde0f48c28d4eedc77d67edb7642f352c4b852624a1c"
  license "GPL-3.0-only"
  head "https://github.com/poetaman/arttime.git", branch: "main"

  bottle do
    manifest_sha256 "279a4ecd3a7fb7d151cc840cd40624a521a94ac9758afcc0d97ac111fc6ca1cb"
    sha256 cellar: :any_skip_relocation, all: "ef556d2933044dbc7906a0761f63045d1c9f7b0d7e0bddf11d5967034e194aef"
  end

  depends_on "fzf"

  on_linux do
    depends_on "diffutils"
    depends_on "less"
    depends_on "libnotify"
    depends_on "vorbis-tools"
    depends_on "zsh"
  end

  deny_network_access!

  def install
    ENV["TERM"]="xterm"
    system "./install.sh", "--noupdaterc", "--prefix", prefix, "--zcompdir", zsh_completion
  end

  test do
    require "pty"

    # arttime runs an interactive `zsh` that needs a controlling terminal
    output = ""
    PTY.spawn(bin/"arttime", "--version") do |r, _w, pid|
      r.winsize = [24, 80]
      begin
        r.each_line { |line| output += line }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      ensure
        Process.wait(pid)
      end
    end
    assert_match version.to_s, output

    output = shell_output("#{bin}/artprint -a butterfly -t Homebrew --width 40")
    assert_match "( @ : `.", output
    assert_match "Homebrew", output
  end
end
