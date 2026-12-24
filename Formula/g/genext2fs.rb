class Genext2fs < Formula
  desc "Generates an ext2 filesystem as a normal (non-root) user"
  homepage "https://genext2fs.sourceforge.net/"
  url "https://github.com/bestouff/genext2fs/archive/refs/tags/v1.7.4.tar.gz"
  sha256 "9c14b4152b904606705023065f5a7b3905a53609da39badbf12e9038c20b2aa5"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "de15c8a1c2233c1ed70256438ff5859ad7391d7cbe246040dc6a0468ebfcb426"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "817eabe12179abb13a1c60eba2458b532ac9306430477ec78a3963051fa2816a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32c6540195ea2b5eec5c5b6504893e36ec9db587a35e90bd413c22347c519320"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52018fa26305157c1fd3d711097bb6e6f6a19bd67e4e9fd3c852c48ce6467337"
    sha256 cellar: :any,                 arm64_linux:       "5bc0bac1b47a78651afeaaa44d7d0eef594883d64016af8442f53d9fad04dfbc"
    sha256 cellar: :any,                 x86_64_linux:      "e5bc095f740c08fd717e3da1b507cd1af43240a88abf4aacb5ce20bf745f3db5"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-debug",
                          "--disable-dependency-tracking",
                          "--disable-silent-rules",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    rootpath = testpath/"img"
    (rootpath/"foo.txt").write "hello world"
    system bin/"genext2fs", "--root", rootpath,
                               "--block-size", "4096",
                               "--size-in-blocks", "100",
                               "#{testpath}/test.img"
  end
end
