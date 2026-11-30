class Hivex < Formula
  desc "Library and tools for extracting the contents of Windows Registry hive files"
  homepage "https://libguestfs.org"
  url "https://download.libguestfs.org/hivex/hivex-1.3.26.tar.gz"
  sha256 "e9ddc6dac63146b8ad9aa19ad80bd5a2f72b2a3f1f95abcafffe6d97c620915f"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.1-only"]

  livecheck do
    url "https://download.libguestfs.org/hivex/"
    regex(/href=.*?hivex[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "3df9236d2dc932c825ffe54808e960c118db7d4280dbf7bd3c47c76dc2d6a8d2"
    sha256 cellar: :any, arm64_golden_gate: "ec313383f3abcfd9db18115aab2ec3c08bb9a32b5d53a8de5203cb309b5df0b3"
    sha256 cellar: :any, arm64_tahoe:       "6ec959283aab6130e734d11baa35e53914136472ab4ae739647e58132b8b83ec"
    sha256 cellar: :any, arm64_sequoia:     "b17a4231f2db752ddb3c1a746a31f3b32cb0491ee0c71a12bebfa24647f64c9a"
    sha256               arm64_linux:       "911797b90560b9830fc0cb1dacd380d95f4eadfc9aa4200d8692a22197278d41"
    sha256               x86_64_linux:      "c2db3c6b4d8a0221b11e1b1322a5e2b18262ad0c749f8e1ae234c40ca726b29b"
  end

  depends_on "pkgconf" => :build
  depends_on "readline"

  uses_from_macos "pod2man" => :build
  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    # Work around `-Wl,-M` usage. This was fixed in parent project (libguestfs) but not yet in hivex
    # https://github.com/libguestfs/libguestfs/commit/e17d794d11090b2f221bfd93acb6a8da046a2540
    inreplace "configure", '"-Wl,-M -Wl,"', '"-Wl,-map -Wl,"' if DevelopmentTools.clang_build_version >= 1500

    args = %w[
      --disable-ocaml
      --disable-perl
      --disable-python
      --disable-ruby
      --disable-silent-rules
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
    (pkgshare/"test").install "images/large"
  end

  test do
    assert_equal "305419896", shell_output("#{bin}/hivexget #{pkgshare}/test/large 'A\\A giant' B").chomp
  end
end
