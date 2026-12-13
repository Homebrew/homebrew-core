class Watch < Formula
  desc "Executes a program periodically, showing output fullscreen"
  homepage "https://gitlab.com/procps-ng/procps"
  url "https://downloads.sourceforge.net/project/procps-ng/Production/procps-ng-4.0.8.tar.xz"
  sha256 "a809a371a568a35d7d827ab585061e0cea344b2967c3af864cfd3d3ba3c2d0b3"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]

  bottle do
    manifest_sha256 "5b0b3e9970d9508df19c0ab0f62ccc5f1655061b16fbeeb1702524c444a2cb0d"
    sha256 cellar: :any, arm64_golden_gate: "f2715650fc1cfd0edb19061f1965c7a4c389dd1f1fd948601423c8cf34c99663"
    sha256 cellar: :any, arm64_tahoe:       "18fef2a916c9cf7d57e586856dae528e06e2d7db61a577efc244dc17cad05345"
    sha256 cellar: :any, arm64_sequoia:     "96154dc77c6854dcfe2c9c038252c0960455c1d0d0bbbb0ae93879a7d5033dec"
    sha256 cellar: :any, arm64_linux:       "2e4eefd34409d902d7a7e48afa82b5356a905d16f79319df66c639a967ca12f1"
    sha256 cellar: :any, x86_64_linux:      "0a3eb21fdb7a0aca5c04519cde19a4a4975806ea57919d6f15a45ad63a8cd1da"
  end

  head do
    url "https://gitlab.com/procps-ng/procps.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gettext" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "ncurses"

  conflicts_with "visionmedia-watch"

  deny_network_access!

  def install
    args = %w[
      --disable-nls
      --enable-watch8bit
    ]
    args << "--disable-pidwait" if OS.mac?

    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", *args, *std_configure_args
    system "make", "src/watch"
    bin.install "src/watch"
    man1.install "man/watch.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/watch --version")

    require "pty"
    output = []
    PTY.spawn("#{bin}/watch --errexit --chgexit --interval 1 date") do |r, w, pid|
      r.winsize = [24, 160]
      begin
        r.each_char { |char| output << char }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    ensure
      r.close
      w.close
      Process.wait(pid)
    end
    assert_match "Every 1.0s: date", output.join
  end
end
