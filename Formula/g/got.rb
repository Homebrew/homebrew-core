class Got < Formula
  desc "Version control system"
  homepage "https://gameoftrees.org/", browsed: "2026-10-17"
  url "https://gameoftrees.org/releases/portable/got-portable-0.132.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/got-portable-0.132.tar.gz"
  sha256 "9bfe84fb354062f4e16dd38b6ce7644cb20317bcdd3b6bbc8dfe39a3c8ed5014"
  license "ISC"

  # Since GitHub runners are not able to access the homepage, our Linux build
  # requires FreeBSD mirror to exist before we can bump the version.
  livecheck do
    url "https://raw.githubusercontent.com/freebsd/freebsd-ports/refs/heads/main/devel/got/distinfo"
    regex(/got-portable[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  no_autobump! because: "GitHub runners are not abile to access the homepage or livecheck URL"

  bottle do
    manifest_sha256 "0eaabe944ff29a0bdf8584751054184d5630e462aea94b84862a83589c8e42b3"
    sha256 arm64_golden_gate: "fc3598ff344d73c92c037d3c4d2c301e13bddea11a694972c6a5c86decc29724"
    sha256 arm64_tahoe:       "862c647b63e07dffb9f8d2d17e0a0746f6ff3a64f9c4647d4790c2bd44ca58bc"
    sha256 arm64_sequoia:     "393f72f5605d09f73c853d2cf0cb41fe9d3793d7faf215a9a351eb4509dd745c"
    sha256 arm64_linux:       "90198ea6cd0d63729b94c12ca8234a04b841cb6935a1a0ed43f75a43222fbb3e"
    sha256 x86_64_linux:      "ecfb9a44b46a19fc5b61bf0dc7499b8df509e8b674eea69a30f325fa277f2333"
  end

  depends_on "bison" => :build
  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "libretls"
  depends_on "ncurses"
  depends_on "openssl@4"

  on_linux do
    depends_on "libbsd"
    depends_on "libmd"
    depends_on "util-linux" # for libuuid
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # `configure` hardcodes Homebrew's `openssl@3` paths on macOS
    inreplace "configure", "openssl@3", "openssl@4"

    ENV["LIBTLS_CFLAGS"] = "-I#{formula_opt_include("libretls")}"
    ENV["LIBTLS_LIBS"] = "-L#{formula_opt_lib("libretls")} -ltls"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    ENV["GOT_AUTHOR"] = "Flan Hacker <flan_hacker@openbsd.org>"
    system bin/"gotadmin", "init", "repo.git"
    mkdir "import-dir"
    %w[haunted house].each { |f| touch testpath/"import-dir"/f }
    system bin/"got", "import", "-m", "Initial Commit", "-r", "repo.git", "import-dir"
    system bin/"got", "checkout", "repo.git", "src"
  end
end
