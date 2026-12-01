class Sevenzip < Formula
  desc "7-Zip is a file archiver with a high compression ratio"
  homepage "https://7-zip.org"
  url "https://github.com/ip7z/7zip/archive/refs/tags/26.06.tar.gz"
  sha256 "63bbf0ede83e4286ec8a2905ed732a12acc36dd4771984d870b054240ce761fa"
  license all_of: ["LGPL-2.1-or-later", "BSD-3-Clause", "BSD-2-Clause", :public_domain]
  revision 1
  compatibility_version 2
  head "https://github.com/ip7z/7zip.git", branch: "main"

  bottle do
    manifest_sha256 "8607fe16b72bc663ca60ec4654929b649842030c2cdc863551edd25b0bada454"
    sha256 cellar: :any, arm64_golden_gate: "28e834b5f6d943cf336273c6b8c6c72be8a52180ff75aa6750551a7cdd9a4311"
    sha256 cellar: :any, arm64_tahoe:       "02b5ee9892c402efad773bdcfbc33bb34648870258ae090190b66f1bd2356a1a"
    sha256 cellar: :any, arm64_sequoia:     "3a2a69f415e709b3f961f1ef9596537bc82d611359bfe6c494ad085281a17aa3"
    sha256 cellar: :any, arm64_linux:       "10536f87eb1dd82571a7892b111398be2dde23c4eed328db358963db821cd7a4"
    sha256 cellar: :any, x86_64_linux:      "984a1b4e195d3913dbf530389f5c8bf7815e51ecd890a4be70f7352e8a0a3804"
  end

  # TODO: remove after p7zip is replaced by sevenzip
  link_overwrite "bin/7z", "bin/7za", "bin/7zr"

  deny_network_access!

  def install
    # Remove non-free unRAR code
    rm_r(Dir["CPP/7zip/Compress/Rar*"])

    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch
    compiler = ENV.compiler[/clang|gcc/]
    makefile = if OS.mac?
      "../../cmpl_mac_#{arch}.mak"
    elsif Hardware::CPU.arm64?
      "../../cmpl_#{compiler}_#{arch}.mak"
    else
      # ASM on Linux x86_64 needs UASM (non-free according to Debian) or Asmc (no tags)
      "../../cmpl_#{compiler}.mak"
    end

    {
      "CPP/7zip/Bundles/Alone"     => "7za",
      "CPP/7zip/Bundles/Alone2"    => "7zz",
      "CPP/7zip/Bundles/Alone7z"   => "7zr",
      "CPP/7zip/Bundles/Format7zF" => "7z.so",
      "CPP/7zip/Bundles/SFXCon"    => "7zCon",
      "CPP/7zip/UI/Console"        => "7z",
    }.each do |builddir, binary|
      # No `make install`: https://sourceforge.net/p/sevenzip/discussion/45797/thread/1d5b04f2f1/
      # Install into libexec and use exec scripts so that -sfx can find 7zCon.sfx
      system "make", "-C", builddir, "-f", makefile, "DISABLE_RAR_COMPRESS=1", "O=_o"
      libexec.install "#{builddir}/_o/#{binary}"
    end
    libexec.install libexec/"7zCon" => "7zCon.sfx"
    bin.write_exec_script libexec/"7z", libexec/"7za", libexec/"7zr", libexec/"7zz"
    lib.install_symlink libexec/"7z.so"
    lib.install_symlink libexec/"7z.so" => shared_library("lib7z")
    prefix.install_metafiles buildpath/"DOC"
  end

  test do
    (testpath/"foo.txt").write("hello world!\n")
    %w[7z 7za 7zr 7zz].each do |exe|
      mkdir exe do
        system bin/exe, "a", "-t7z", "foo.7z", testpath/"foo.txt"
        system bin/exe, "e", "foo.7z", "-oout"
        assert_equal "hello world!\n", File.read("out/foo.txt")
      end
      output = shell_output("#{bin}/#{exe} i")
      refute_match "Error", output
      assert_match "lzma", output
    end

    (testpath/"test7z.c").write <<~C
      #include <stdint.h>
      #include <stdio.h>
      #include <string.h>

      typedef int32_t HRESULT;
      #define S_OK ((HRESULT)0L)
      #define SUCCEEDED(hr) (((HRESULT)(hr)) >= 0)

      typedef uint16_t VARTYPE;
      #define VT_UI4 19

      typedef struct tagPROPVARIANT {
        VARTYPE vt;
        uint16_t wReserved1;
        uint16_t wReserved2;
        uint16_t wReserved3;
        union {
          uint32_t ulVal;
          int32_t  lVal;
          uint64_t uhVal;
          int64_t  hVal;
          int16_t  iVal;
          uint16_t uiVal;
          char     cVal;
          unsigned char bVal;
          int      intVal;
          unsigned int uintVal;
        };
      } PROPVARIANT;

      typedef int PROPID;

      HRESULT GetModuleProp(PROPID propID, PROPVARIANT *value);

      int main(void) {
        PROPVARIANT val;
        memset(&val, 0, sizeof(val));

        HRESULT hr = GetModuleProp(1, &val); // 1 = kVersion

        if (!SUCCEEDED(hr) || val.vt != VT_UI4) {
          printf("GetModuleProp failed\\n");
          return 1;
        }

        unsigned major = val.ulVal >> 16;
        unsigned minor = val.ulVal & 0xFFFF;

        printf("%02u.%02u", major, minor);
        return 0;
      }
    C

    system ENV.cc, "test7z.c", "-L#{lib}", "-l7z", "-o", "test7z"
    output = shell_output("./test7z").strip
    assert_equal version.to_s, output
  end
end
