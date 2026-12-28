class Felinks < Formula
  desc "Text mode browser and Gemini, NNTP, FTP, Gopher, Finger, and BitTorrent client"
  homepage "https://github.com/rkd77/elinks"
  url "https://github.com/rkd77/elinks/releases/download/v0.20.1.1/elinks-0.20.1.1.tar.xz"
  sha256 "ea41cf073277ca2870e1f078a28dded7d45b52f67833dc38b4fef134e3f64860"
  license "GPL-2.0-only"
  revision 1
  head "https://github.com/rkd77/elinks.git", branch: "master"

  bottle do
    manifest_sha256 "8f983ec05aa9790dc7319a00c6523b178c555a42f1c799830de70ae26a82af4a"
    sha256 cellar: :any, arm64_golden_gate: "de29c813ceb30a077559a3bafc4f8383f32b0c24cb49e42c7d35aa49d048cf08"
    sha256 cellar: :any, arm64_tahoe:       "da6a0bc47168aa7d180e3c0ddbdace41d87608fa785fd305f6675b182400f2d1"
    sha256 cellar: :any, arm64_sequoia:     "108ff5ca231d0b9e21fcd7acf52b8e61ea1308158591637786444f3ae8020c95"
    sha256 cellar: :any, arm64_linux:       "ae3cd5f5bdec52c702e3db8beb8e82e395b33c1c9e5d2e012a0d29f776cc6d52"
    sha256 cellar: :any, x86_64_linux:      "06b8bb4da7e457fd9997b04811dbc6f4ddc57c9d6616ed38e0a04da5e51268e9"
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
