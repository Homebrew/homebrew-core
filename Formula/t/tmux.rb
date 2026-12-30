class Tmux < Formula
  desc "Terminal multiplexer"
  homepage "https://tmux.github.io/"
  url "https://github.com/tmux/tmux/releases/download/3.8b/tmux-3.8b.tar.gz"
  sha256 "689bbbcd98b9c70fdca7b40227548ee4d55bf158899a29e9002bdbe011e10e88"
  license "ISC"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/v?(\d+(?:\.\d+)+[a-z]?)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5785930ac493fffb5baea82ba823be48a208e751c5827f165d555018dc5be1b2"
    sha256 cellar: :any, arm64_golden_gate: "0194ae20398865b7d91e5344d7feb1f7f9c05e0d69232f9761b47d6f3bf62793"
    sha256 cellar: :any, arm64_tahoe:       "b9f0857e8023ea2d34de67dcae1f0a48945ecfb69cf8855a392f6b8cdea60b48"
    sha256 cellar: :any, arm64_sequoia:     "6e6f603edf07247cb5a476e814eb74f525b6a3febc4f6508769cfa2dbc932c7b"
    sha256 cellar: :any, arm64_linux:       "8acc6866668be6d0668ffd20a78838c0b5182b86edcde618501ae1a0d55adcb7"
    sha256 cellar: :any, x86_64_linux:      "a78319ca5814c7600115798896a418716a378f3ae9cd17f81986fda086892c9d"
  end

  head do
    url "https://github.com/tmux/tmux.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "ncurses"
  depends_on "utf8proc"

  uses_from_macos "bison" => :build # for yacc

  on_macos do
    # https://github.com/tmux/tmux/blob/62044f02dff22d304da78ac81b69afcf84872ac7/CHANGES#L169-L170
    # https://github.com/tmux/tmux/issues/5385
    depends_on "jemalloc"
  end

  # runs a server as a test
  allow_network_access! :test

  def install
    system "sh", "autogen.sh" if build.head?

    args = %W[
      --enable-sixel
      --sysconfdir=#{etc}
      --enable-utf8proc
    ]

    # tmux finds the `tmux-256color` terminfo provided by our ncurses
    # and uses that as the default `TERM`, but this causes issues for
    # tools that link with the very old ncurses provided by macOS.
    # https://github.com/Homebrew/homebrew-core/issues/102748
    args << "--with-TERM=screen-256color" if OS.mac? && MacOS.version < :sonoma

    system "./configure", *args, *std_configure_args
    system "make", "install"

    pkgshare.install "example_tmux.conf"
  end

  def caveats
    <<~EOS
      Example configuration has been installed to:
        #{opt_pkgshare}
    EOS
  end

  test do
    system bin/"tmux", "-V"

    require "pty"

    socket = testpath/tap.user
    PTY.spawn bin/"tmux", "-S", socket, "-f", File::NULL
    sleep 10

    assert_path_exists socket
    assert_predicate socket, :socket?
    assert_equal "no server running on #{socket}", shell_output("#{bin}/tmux -S#{socket} list-sessions 2>&1", 1).chomp
  end
end
