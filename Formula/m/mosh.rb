class Mosh < Formula
  desc "Remote terminal application"
  homepage "https://mosh.org"
  url "https://github.com/mobile-shell/mosh/releases/download/mosh-1.4.0/mosh-1.4.0.tar.gz"
  sha256 "872e4b134e5df29c8933dff12350785054d2fd2839b5ae6b5587b14db1465ddd"
  license "GPL-3.0-or-later"
  revision 45

  bottle do
    manifest_sha256 "5fe5860d1bd7daac824b7f30dbf83f0d07e0b0dd107dc669de7ea1cab0d6c3c3"
    sha256 cellar: :any, arm64_golden_gate: "b2d75c6516a4ab8534fcf973815fdb5f42853a3243b73097571d4add6408e6ad"
    sha256 cellar: :any, arm64_tahoe:       "97febf36e496bcafcc2de41ec821f70ca034321af024b3a7b96e2722dbc1807b"
    sha256 cellar: :any, arm64_sequoia:     "5f962e30e0c1d9f57c9d2629dc10e00076ce0e39ce718317ea6034d4687c68a8"
    sha256 cellar: :any, arm64_linux:       "4cf5376c4c392097db1b5d219ba73775bc2ce2cfcafc22103e05e285d2258814"
    sha256 cellar: :any, x86_64_linux:      "2231d94bbc5fac9d9fe242a542cb256661ae1e2446eecea76a000f9441201457"
  end

  head do
    url "https://github.com/mobile-shell/mosh.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf"

  uses_from_macos "ncurses"

  on_macos do
    depends_on "tmux" => :build # for `make check`
  end

  on_linux do
    depends_on "openssl@4" # Uses CommonCrypto on macOS
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # https://github.com/protocolbuffers/protobuf/issues/9947
    ENV.append_to_cflags "-DNDEBUG"
    # Avoid over-linkage to `abseil`.
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    # teach mosh to locate mosh-client without referring
    # PATH to support launching outside shell e.g. via launcher
    inreplace "scripts/mosh.pl", "'mosh-client", "'#{bin}/mosh-client"

    if build.head?
      # Prevent mosh from reporting `-dirty` in the version string.
      inreplace "Makefile.am", "--dirty", "--dirty=-Homebrew"
      system "./autogen.sh"
    elsif version <= "1.4.0" # remove `elsif` block and `else` at version bump.
      # Keep C++ standard in sync with abseil.rb.
      # Use `gnu++17` since Mosh allows use of GNU extensions (-std=gnu++11).
      ENV.append "CXXFLAGS", "-std=gnu++17"
    else # Remove `else` block at version bump.
      odie "Install method needs updating!"
    end

    # `configure` does not recognise `--disable-debug` in `std_configure_args`.
    system "./configure", "--prefix=#{prefix}", "--enable-completion", "--disable-silent-rules"
    system "make", "install"
  end

  test do
    system bin/"mosh-client", "-c"
  end
end
