class Felinks < Formula
  desc "Text mode browser and Gemini, NNTP, FTP, Gopher, Finger, and BitTorrent client"
  homepage "https://github.com/rkd77/elinks"
  url "https://github.com/rkd77/elinks/releases/download/v0.20.1.1/elinks-0.20.1.1.tar.xz"
  sha256 "ea41cf073277ca2870e1f078a28dded7d45b52f67833dc38b4fef134e3f64860"
  license "GPL-2.0-only"
  revision 1
  head "https://github.com/rkd77/elinks.git", branch: "master"

  bottle do
    manifest_sha256 "f6cad3737280abb25db155d6665303b5f9b3e2f5aab54b7572bc049a5d520771"
    sha256 cellar: :any, arm64_golden_gate: "99a4f86cfaedc8336dd8cdd9c2d77527567e5c1ab69d96306c71db341361ba84"
    sha256 cellar: :any, arm64_tahoe:       "047a8aa8376c9f8c15fbcee04671be1ebd88bf086848b91f9f357170446d3592"
    sha256 cellar: :any, arm64_sequoia:     "505f971a72b609359d31b04aac790f8db2671bf789b3bc6c2038817bff9512f3"
    sha256 cellar: :any, arm64_linux:       "7699e94f8b337277bad6e5e9dcff03169649f1f0cc237d12eac101491ec7eab3"
    sha256 cellar: :any, x86_64_linux:      "61e5466b810258d642cd628976f0f5eb5e3575de0b297b639243d046d770ecba"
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
