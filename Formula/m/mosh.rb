class Mosh < Formula
  desc "Remote terminal application"
  homepage "https://mosh.org"
  url "https://github.com/mobile-shell/mosh/releases/download/mosh-1.4.0/mosh-1.4.0.tar.gz"
  sha256 "872e4b134e5df29c8933dff12350785054d2fd2839b5ae6b5587b14db1465ddd"
  license "GPL-3.0-or-later"
  revision 44

  bottle do
    manifest_sha256 "56b72c72bd781bf64bec819948cd916a34518cd94fb1d65052dcae9cf477ebf7"
    sha256 cellar: :any, arm64_golden_gate: "d0fcc07b055e8df3a795ddec6d61f1251f0ac49c1cc9f35e43194ec542a24f63"
    sha256 cellar: :any, arm64_tahoe:       "3c53da8a929d02dcd9d01d9c775cd011cef39390eed9d50da8caf6002fff484e"
    sha256 cellar: :any, arm64_sequoia:     "b7e7edb017b24a3eca9accd0bec23b904a6032b704b8d5e16f921f72f106d762"
    sha256 cellar: :any, arm64_linux:       "a6e6b0e74b35598e7b3bfff612f4926ce6d489e38af8f849612751eb152be8c6"
    sha256 cellar: :any, x86_64_linux:      "8a80d06d147e5b5015f99a40f65c04398b6b65bd69701ed02ed781df405c4a08"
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
