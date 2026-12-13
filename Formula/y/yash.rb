class Yash < Formula
  desc "Yet another shell: a POSIX-compliant command-line shell"
  homepage "https://magicant.github.io/yash/"
  url "https://github.com/magicant/yash/releases/download/2.62/yash-2.62.tar.xz"
  sha256 "e420fadc622f4b3f49aaf1df76acde62e4e0a61d488f3b922124e6131d03bffb"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "013fab3ae1e1455fec8d19caa49966eb1ccb0517f7d567516a04bc92a40fcb7e"
    sha256 arm64_golden_gate: "feb6932a881df37a4750353c8249245738a970f27e1f2146e6956f0a3f80acdf"
    sha256 arm64_tahoe:       "8016fdf0286645b14f38c8006beccb89beb72af29aa33d4832aab422290947fa"
    sha256 arm64_sequoia:     "23a51a757f096534abb56ca9a1d2257c2aa12ff384f3c65b7a7d509f21805831"
    sha256 arm64_linux:       "15996beb193a19ee71cdab76c5aa63fe1d32afc4bd2546625298f60a9a280d0b"
    sha256 x86_64_linux:      "f756de663261755cb53ce9662d60961886a770ba39b3a00159e19359bdfbeb81"
  end

  head do
    url "https://github.com/magicant/yash.git", branch: "trunk"

    depends_on "asciidoc" => :build
  end

  uses_from_macos "ncurses"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    ENV["XML_CATALOG_FILES"] = etc/"xml/catalog" if build.head?

    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    system bin/"yash", "-c", "echo hello world"
    assert_match version.to_s, shell_output("#{bin}/yash --version")
  end
end
