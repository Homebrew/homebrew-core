class GerbilScheme < Formula
  desc "Opinionated dialect of Scheme designed for Systems Programming"
  homepage "https://cons.io"
  # The GitHub tag archive omits the patched Gambit submodule needed to build.
  url "https://github.com/mighty-gerbils/gerbil/releases/download/v0.19/gerbil-v0.19.tar.gz"
  sha256 "be3a05dca0c354d45171256ae23c87b23911a350b17f1ee8fe0cca1e74a592de"
  license any_of: ["LGPL-2.1-or-later", "Apache-2.0"]

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "328eb2febf1929743a5ae06a056f26f5ec979b5fe5c908185217533dac10b72e"
    sha256 arm64_golden_gate: "f8a4b5a660a2a29d27f8fd95cfb13c32bf818e67150eb1bf18fa04a1992da1fa"
    sha256 arm64_tahoe:       "8adeb64e1adcb443212220c2231b7fdcf8754edf445774509af32ceb0908dd7d"
    sha256 arm64_sequoia:     "59bf3ba552e407dabb5f88dc861f1d9c79be6ce8dfbbcdba61075fd78ec6f70e"
    sha256 arm64_linux:       "128509e912d56828a6cba8ad2bea60854ca85367e5c7033d5e4314173c3bb722"
    sha256 x86_64_linux:      "47a24a4b77035058d557390c3ec637eafdd485f301b9eb43350e54a746300114"
  end

  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  uses_from_macos "sqlite"

  on_macos do
    depends_on "gcc"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "ghostscript", because: "both install `gsc` binary"
  conflicts_with "gambit-scheme", because: "both install `gsc` binary"

  fails_with :clang do
    cause "gambit-scheme is built with GCC"
  end

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}", "--version-string=v#{version}", "--enable-march="
    ENV.deparallelize
    system "make"
    system "make", "install"

    # `make install` command creates a directory `v#{version}` with `bin`, `include`, `lib`, and other directories
    # then in creates symlinks in root prefix directory

    # 1. Remove all symlinks
    %w[bin current include lib share src].each do |symlink|
      rm prefix/symlink
    end

    # 2. Install files manually
    bin.install (prefix/"v#{version}/bin").children
    include.install (prefix/"v#{version}/include").children
    elisp.install (prefix/"v#{version}/share/emacs/site-lisp").children

    # Install libraries as symlink because binaries are already linked to
    # $HOMEBREW_PREFIX/Cellar/gerbil-scheme/<version>/v<version>/lib/<lib>
    lib.install_symlink (prefix/"v#{version}/lib").children
  end

  test do
    assert_equal "0123456789", shell_output("#{bin}/gxi -e \"(for-each write '(0 1 2 3 4 5 6 7 8 9))\"")
  end
end
