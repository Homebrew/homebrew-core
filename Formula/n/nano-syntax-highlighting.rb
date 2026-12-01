class NanoSyntaxHighlighting < Formula
  desc "Improved Nano Syntax Highlighting Files"
  homepage "https://github.com/galenguyer/nano-syntax-highlighting"
  url "https://github.com/galenguyer/nano-syntax-highlighting/archive/refs/tags/2026.11.01.tar.gz"
  sha256 "8b12b151e3f7550835b539c1bff33c30484a311df85adb6173fed1c43099da1c"
  license "GPL-3.0-or-later"
  depends_on "nano" => :test

  def install
    pkgshare.install Dir["*.nanorc"]
    doc.install %w[readme.md license]
  end

  test do
    # SPDX-AI-Disclosure: ai-generated
    # SPDX-AI-Scope: review and suggestion by AI; test by hand.
    require "pty"
    File.open("nanorc", "w") do |rcfile|
      pkgshare.glob("*.nanorc").sort.each do |path|
        rcfile.puts %Q(include "#{path}")
      end
      # rcfile.puts "set fooooooo_baaaar"
    end
    log = "nano-stderr.log"
    PTY.spawn("sh", "-c", "exec nano --rcfile=nanorc 2>#{log}") do |stdout, _stdin, pid|
      drain = Thread.new do
        loop { stdout.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil # PTY closed (EOF on macOS, EIO on Linux)
      end
      sleep 2
      Process.kill "TERM", pid
      6.times do
        break if Process.waitpid(pid, Process::WNOHANG)

        sleep 0.5
      end
      begin
        Process.kill "KILL", pid
        Process.waitpid(pid)
      rescue Errno::ESRCH
        # already terminated
      end
      drain.join(2)
    end
    # assert doesn't contain "Error in .* on line"
    refute_match(/Error in .* on line/, File.read(log), "Error found in nanorc")
  end
end
