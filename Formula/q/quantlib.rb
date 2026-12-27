class Quantlib < Formula
  desc "Library for quantitative finance"
  homepage "https://www.quantlib.org/"
  url "https://github.com/lballabio/QuantLib/releases/download/v1.44.1/QuantLib-1.44.1.tar.gz"
  sha256 "ae17481c28c6e44b699419e19a0d03367500aa899b1fe164e3631d1f782591f7"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "decc93f05c10901a4eb132eb152656383ebe0958c48831aed35a398dadd452fd"
    sha256 cellar: :any, arm64_golden_gate: "cc7dc639ea1367220612c82208892caedada990062e7d74365138c57ac802a11"
    sha256 cellar: :any, arm64_tahoe:       "b5ea705e0985a459ad61e2b630e82175f808db8031861f7ea43e6b3365c02dba"
    sha256 cellar: :any, arm64_sequoia:     "aafa9285a429d9194986f25f71bd0044bdbeb8a6657bc6283264a56f9676e8ed"
    sha256 cellar: :any, arm64_linux:       "0dbdece9d243301b96d2bdbf97ffda936fa465d5eccb49cdf2074c9d6e27ec3e"
    sha256 cellar: :any, x86_64_linux:      "e9faf349c6c38a0c3d3093c70f872abfe477c12edb59bdfcf717ebd2f6386033"
  end

  head do
    url "https://github.com/lballabio/quantlib.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "boost" => :no_linkage

  deny_network_access!

  def install
    ENV.cxx11
    (buildpath/"QuantLib").install buildpath.children if build.stable?
    cd "QuantLib" do
      system "./autogen.sh" if build.head?
      system "./configure", "--disable-dependency-tracking",
                            "--prefix=#{prefix}",
                            "--with-lispdir=#{elisp}",
                            "--enable-intraday"

      system "make", "install"
    end
  end

  test do
    system bin/"quantlib-config", "--prefix=#{prefix}", "--libs", "--cflags"
  end
end
