class Felinks < Formula
  desc "Text mode browser and Gemini, NNTP, FTP, Gopher, Finger, and BitTorrent client"
  homepage "https://github.com/rkd77/elinks"
  url "https://github.com/rkd77/elinks/releases/download/v0.20.1.1/elinks-0.20.1.1.tar.xz"
  sha256 "ea41cf073277ca2870e1f078a28dded7d45b52f67833dc38b4fef134e3f64860"
  license "GPL-2.0-only"
  head "https://github.com/rkd77/elinks.git", branch: "master"

  bottle do
    manifest_sha256 "265a16935b9522ee32e77f8e0b1d2be5255171a864ed0a8bf226757b2a8e5177"
    sha256 cellar: :any, arm64_golden_gate: "9178a2fb6f79a70eab2a55ff6069523211fcd62163acc3782270161ef099e5df"
    sha256 cellar: :any, arm64_tahoe:       "f6a196daa7f02ec2c89345fa15e1d277cf60b82d9b3532ff047a2e7b66eea3f1"
    sha256 cellar: :any, arm64_sequoia:     "6b3516dd5b96160efe12b09b576846a52fda46bdbf8d95c95781c58f2359f28f"
    sha256 cellar: :any, arm64_linux:       "99c3b200b0a62ae1be2e76979ca6c834355c8b5b52d77d654afd2d287bdac02f"
    sha256 cellar: :any, x86_64_linux:      "443e81480b25e319eac7ae7ec06562325db4e72f9023800587af6e61802a67c0"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "brotli"
  depends_on "gnutls" # not using OpenSSL due to license compatibility
  depends_on "libcss"
  depends_on "libdom"
  depends_on "libgcrypt"
  depends_on "libidn2"
  depends_on "libwapcaplet"
  depends_on "tre"

  uses_from_macos "bison" => :build
  uses_from_macos "python" => :build
  uses_from_macos "curl"
  uses_from_macos "expat"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # We use GnuTLS rather than OpenSSL as Apache-2.0 is not compatible with GPL-2.0-only
    # Ref: https://www.gnu.org/licenses/license-list.html#apache2
    # Ref: https://github.com/rkd77/elinks/blob/master/INSTALL#L95-L110
    args = %w[
      -D256-colors=true
      -D88-colors=true
      -Dbittorrent=true
      -Dbrotli=true
      -Dcgi=true
      -Dexmode=true
      -Dfinger=true
      -Dgemini=true
      -Dgnutls=true
      -Dgopher=true
      -Dgpm=false
      -Dhtml-highlight=true
      -Dnls=false
      -Dnntp=true
      -Dopenssl=false
      -Dperl=false
      -Dspidermonkey=false
      -Dtre=true
      -Dtrue-color=true
      -Dx=false
      -Dxterm=false
    ]
    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.html").write <<~HTML
      <!DOCTYPE html>
      <title>Hello World!</title>
      Abracadabra
    HTML
    assert_match "Abracadabra", shell_output("#{bin}/elinks -dump test.html").chomp
  end
end
