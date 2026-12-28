class Opensc < Formula
  desc "Tools and libraries for smart cards"
  homepage "https://github.com/OpenSC/OpenSC/wiki"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  stable do
    url "https://github.com/OpenSC/OpenSC/releases/download/0.27.1/opensc-0.27.1.tar.gz"
    sha256 "976f4a23eaf3397a1a2c3a7aac80bf971a8c3d829c9a79f06145bfaeeae5eca7"

    # Backport support for OpenSSL 4.0
    patch do
      url "https://github.com/OpenSC/OpenSC/commit/8ad96adc5fea0cef923a2a679600f3a5c4c5bfce.patch?full_index=1"
      sha256 "0b4c4985150892ce1a0108b1a36f3db4c29e7f4453e86b039bf3b36384db43ee"
      type :backport
      resolves "https://github.com/OpenSC/OpenSC/pull/3655"
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 2
    manifest_sha256 "8235ea3ebccb3ea56ae018a7226939d91d5c084619e27305c20114a31b9967c7"
    sha256 arm64_golden_gate: "8b9737952048336848d9ab4a0ca970b6e40423b0c284c79c7ee20c65b9f598bf"
    sha256 arm64_tahoe:       "278d487c37c6c8ae2f112d3b15254e83d7cd5eddddcb6a5fca7982011ff2d33d"
    sha256 arm64_sequoia:     "4ff415f7d1abbe6ea6966b17bf9010961492bc03f7fc382ab12d55ce80760ce6"
    sha256 arm64_linux:       "50bceff3312dd9071ef9bdba50ad6bb7414cf16101ce5bc1e4cee9121a2a0d7b"
    sha256 x86_64_linux:      "f39a4a93ca951e9e56b6411c51248a9ccaffd21ef313efc5732812bf22b56d74"
  end

  head do
    url "https://github.com/OpenSC/OpenSC.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "docbook-xsl" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  uses_from_macos "libxslt" => :build # for xsltproc
  uses_from_macos "pcsc-lite"

  on_linux do
    depends_on "glib"
    depends_on "readline"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      --disable-silent-rules
      --enable-openssl
      --enable-pcsc
      --enable-sm
      --with-xsl-stylesheetsdir=#{formula_opt_prefix("docbook-xsl")}/docbook-xsl
    ]

    system "./bootstrap" if build.head?
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  def caveats
    on_macos do
      <<~EOS
        The OpenSSH PKCS11 smartcard integration will not work.
        If you need this functionality, unlink this formula, then install
        the OpenSC cask.
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opensc-tool -i")
  end
end
