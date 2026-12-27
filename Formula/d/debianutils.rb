class Debianutils < Formula
  desc "Miscellaneous utilities specific to Debian"
  homepage "https://tracker.debian.org/pkg/debianutils"
  url "https://deb.debian.org/debian/pool/main/d/debianutils/debianutils_5.25.tar.xz"
  sha256 "2cbabbf898d22f118ddd4afdb9b394d70ee66f3a1b2591cd7f127e4f12b0c167"
  license "GPL-2.0-or-later"

  livecheck do
    url :homepage
    regex(/href=.*?debianutils[._-]v?(\d+(?:\.\d+)+).dsc/i)
  end

  bottle do
    manifest_sha256 "1cc74b36859d5753d340d34a0643aff9ed2435fae53102f65b98f5de4671b271"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a06881169d775d737c4251167e0ab15f7536c927347f714b296e25424e37312"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19e7ff70cf9a1930056b086d8dc37fa6ecc37f3e1175ded1645f111c7058f548"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e55aa415f7f8fc71e3fbec3ee6765f42748abd8c04e9f16003facddd785e8a95"
    sha256 cellar: :any,                 arm64_linux:       "54317c97b15392df8ad4f923b91bba1e534bd240afaee82ac3c4e227ceaf2a19"
    sha256 cellar: :any,                 x86_64_linux:      "762e1691feff155df903f404ae94401fd0bfeef7194d25b5ed9f12fa5987f0a8"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build # for libintl
  depends_on "libtool" => :build
  depends_on "po4a" => :build

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-dependency-tracking",
                          "--disable-silent-rules",
                          "--prefix=#{prefix}"
    system "make"

    # Some commands are Debian Linux specific and we don't want them, so install specific tools
    bin.install "run-parts", "ischroot", "tempfile"
    man1.install "ischroot.1", "tempfile.1"
    man8.install "run-parts.8"
  end

  test do
    output = shell_output("#{bin}/tempfile -d #{Dir.pwd}").strip
    assert_path_exists Pathname.new(output)
  end
end
