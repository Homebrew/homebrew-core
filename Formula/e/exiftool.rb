class Exiftool < Formula
  desc "Perl lib for reading and writing EXIF metadata"
  homepage "https://exiftool.org"
  # Ensure release is tagged production before submitting.
  # https://exiftool.sourceforge.net/history.html
  # TODO: Upstream temporarily uses SourceForge due to issues with DreamHost. Check if they resolve this
  url "https://downloads.sourceforge.net/project/exiftool/Image-ExifTool-13.65.tar.gz"
  mirror "https://exiftool.org/Image-ExifTool-13.65.tar.gz"
  mirror "https://cpan.metacpan.org/authors/id/E/EX/EXIFTOOL/Image-ExifTool-13.65.tar.gz"
  sha256 "bf3b7b3ab7da81a22245f53b77929cddcb1c5d22aeb9d77bb55905e265338b01"
  license any_of: ["Artistic-1.0-Perl", "GPL-1.0-or-later"]
  compatibility_version 1
  head "https://git.code.sf.net/p/exiftool/code.git", branch: "master"

  livecheck do
    url "https://exiftool.sourceforge.net/history.html"
    regex(/production\s+release\s+is.*?href=.*?Image[._-]ExifTool[._-]v?(\d+(?:\.\d+)+)\.t/im)
    strategy :page_match
  end

  bottle do
    manifest_sha256 "33b2bce84296e65020894d3b2db12e0ad211dd9e6314df88642c34d30678dd4e"
    sha256 cellar: :any, arm64_golden_gate: "3f01908c3e7da38098c33b3ceb4f984be53245d806475b4ad1d69b8e6c3b5da3"
    sha256 cellar: :any, arm64_tahoe:       "b7d97ff97f8eac779e907642cad8cf2c6ea3e76a0af12762686b53049846b9e7"
    sha256 cellar: :any, arm64_sequoia:     "02243ed1bc3c2fc3095332b556fcbebe5d53c976d0cb341be768ea3d08f67fb6"
    sha256 cellar: :any, arm64_linux:       "45d2b1d927afffcc424f2970ac6e950f6364513fc95789c92a4ef08910ba71ad"
    sha256 cellar: :any, x86_64_linux:      "1b89f3e288bde1b4d259510e6e79207fef80c2f5dd84ab93b3e29c7ac4a5c3be"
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
