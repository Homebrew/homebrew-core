class Exiftool < Formula
  desc "Perl lib for reading and writing EXIF metadata"
  homepage "https://exiftool.org"
  # Ensure release is tagged production before submitting.
  # https://exiftool.sourceforge.net/history.html
  # TODO: Upstream temporarily uses SourceForge due to issues with DreamHost. Check if they resolve this
  url "https://downloads.sourceforge.net/project/exiftool/Image-ExifTool-13.68.tar.gz"
  mirror "https://exiftool.org/Image-ExifTool-13.68.tar.gz"
  mirror "https://cpan.metacpan.org/authors/id/E/EX/EXIFTOOL/Image-ExifTool-13.68.tar.gz"
  sha256 "5924f8d1c12f1ac2327eaa0fc59516506d3ae14fdaf5e691b025a0946c2453ef"
  license any_of: ["Artistic-1.0-Perl", "GPL-1.0-or-later"]
  compatibility_version 1
  head "https://git.code.sf.net/p/exiftool/code.git", branch: "master"

  livecheck do
    url "https://exiftool.sourceforge.net/history.html"
    regex(/production\s+release\s+is.*?href=.*?Image[._-]ExifTool[._-]v?(\d+(?:\.\d+)+)\.t/im)
    strategy :page_match
  end

  bottle do
    manifest_sha256 "d2ea7e5aca2d7778b777a0aa9d3fd8c4da6ea5f9fda606837c363ed7f268b19b"
    sha256 cellar: :any, arm64_golden_gate: "ff43fad2030ab4b1a91ebe29ba7beabbad9c91d2efadd2d526b06ea9b16a8272"
    sha256 cellar: :any, arm64_tahoe:       "cbbd17e0ed17b402bf4c9d8ab16b7a60fe585ec0e4679ca0744d503990234388"
    sha256 cellar: :any, arm64_sequoia:     "c388eac9c85b2f3435b1416321c54416255bb42e744ddae64636f5d98835adc4"
    sha256 cellar: :any, arm64_linux:       "733a69156ed5c89e969caa4182303b314cadb40e85dbea1a8bd06816d9d5a940"
    sha256 cellar: :any, x86_64_linux:      "9ded23e5cc06be71aa6280b13ac0a984e22c273a8a97d2195f666047e79bb9c0"
  end

  depends_on "brotli"
  depends_on "xz"

  uses_from_macos "perl"

  # Resources are for "recommends" which include the following non-core modules:
  # ├── Archive::Zip (included in macOS perl)
  # ├── Compress::Raw::Lzma
  # ├── IO::Compress::Brotli / IO::Uncompress::Brotli (patched to remove bundled brotli and Alien::cmake3)
  # │   └── File::Slurper
  # └── POSIX::strptime

  resource "Archive::Zip" do
    on_linux do
      url "https://cpan.metacpan.org/authors/id/P/PH/PHRED/Archive-Zip-1.68.tar.gz"
      sha256 "984e185d785baf6129c6e75f8eb44411745ac00bf6122fb1c8e822a3861ec650"
    end
  end

  resource "Compress::Raw::Lzma" do
    url "https://cpan.metacpan.org/authors/id/P/PM/PMQS/Compress-Raw-Lzma-2.225.tar.gz"
    sha256 "1292b126d831822f6b45c6c02c4fc69cc5ffbf6dc8f2515ff4f301cfcfcf684d"
  end

  resource "File::Slurper" do
    url "https://cpan.metacpan.org/authors/id/L/LE/LEONT/File-Slurper-0.014.tar.gz"
    sha256 "d5a36487339888c3cd758e648160ee1d70eb4153cacbaff57846dbcefb344b0c"
  end

  resource "IO::Compress::Brotli" do
    url "https://cpan.metacpan.org/authors/id/T/TI/TIMLEGGE/IO-Compress-Brotli-0.022.tar.gz"
    sha256 "364d2f4131548d6fac5f2df7750d0bd8ebfee10a7c28eb05e7b98ce6ac7facc1"

    # Workaround to unbundle brotli until supported upstream. All Linux distros do something similar
    # but we can't use their patches as they either are for old versions or don't work with brew brotli
    patch do
      file "Patches/exiftool/unbundle-brotli.diff"
      type :unofficial
      resolves "https://github.com/timlegge/perl-IO-Compress-Brotli/issues/5"
    end
  end

  resource "POSIX::strptime" do
    url "https://cpan.metacpan.org/authors/id/G/GO/GOZER/POSIX-strptime-0.13.tar.gz"
    sha256 "a818109829e35a4ac79677d68063865f40c87c99ca7f3a20890177a8f8e5c277"
  end

  resource "sunset-logo-jxl", :test do
    url "https://github.com/libjxl/conformance/blob/5399ecf01e50ec5230912aa2df82286dc1c379c9/testcases/sunset_logo/input.jxl?raw=true"
    sha256 "6617480923e1fdef555e165a1e7df9ca648068dd0bdbc41a22c0e4213392d834"
  end

  allow_network_access! :test

  def install
    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    resources.reject(&:test?).each do |r|
      r.stage do
        # Remove bundled brotli code
        rm_r("brotli") if r.name == "IO::Compress::Brotli"

        system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}", "INSTALLMAN3DIR=none"
        system "make", "install"
      end
    end

    system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}"
    system "make", "install"

    (bin/"exiftool").write_env_script libexec/"bin/exiftool", PERL5LIB: ENV["PERL5LIB"]
    doc.install Dir["html/*"]
    man1.install_symlink libexec/"man/man1/exiftool.1"
    man3.install_symlink libexec.glob("man/man3/*.3pm")
  end

  test do
    test_image = test_fixtures("test.jpg")
    assert_match %r{MIME Type\s+: image/jpeg},
                 shell_output("#{bin}/exiftool #{test_image}")

    resource("sunset-logo-jxl").stage do
      system bin/"exiftool", "-api", "Compress=1", "-Artist=homebrew", "-m", "input.jxl"
      assert_match "BrotliEXIF", shell_output("#{bin}/exiftool -verbose input.jxl")
    end
  end
end
