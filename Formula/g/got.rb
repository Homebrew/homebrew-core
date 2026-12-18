class Got < Formula
  desc "Version control system"
  homepage "https://gameoftrees.org/", browsed: "2026-10-17"
  url "https://gameoftrees.org/releases/portable/got-portable-0.133.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/got-portable-0.133.tar.gz"
  sha256 "510dfeeaba4558253eadf313a48285da3ecc3cceaa5ac2ad28089d13da422f0c"
  license "ISC"

  # Since GitHub runners are not able to access the homepage, our Linux build
  # requires FreeBSD mirror to exist before we can bump the version.
  livecheck do
    url "https://raw.githubusercontent.com/freebsd/freebsd-ports/refs/heads/main/devel/got/distinfo"
    regex(/got-portable[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  no_autobump! because: "GitHub runners are not abile to access the homepage or livecheck URL"

  bottle do
    manifest_sha256 "c28c4cd50d336cb4fa92f83efe22f1cd7ebad62a2bc3aecadbb47b024616757b"
    sha256 arm64_golden_gate: "2b381f9629d21dbf0d0697fc4d1ebf57af7f3039669fbd0623becdc590665776"
    sha256 arm64_tahoe:       "8b64e617a6314d4d45c1acafc0008c7a2c346ed5c1248c8c789725d48741d531"
    sha256 arm64_sequoia:     "5190ada118d30fdee89923ee79b985477ebddeeecdf3a22ea2294fc444a95902"
    sha256 arm64_linux:       "a1effd5614db958b4eca20193d528cf5333a1b149d603eb25e5f9a8ab84fec90"
    sha256 x86_64_linux:      "d7a9477c546e7a3aa9c5e0cbde3811ba600e67b82732b3ec4cee1f5b5bb398dd"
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
