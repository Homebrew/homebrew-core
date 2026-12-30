class Sevenzip < Formula
  desc "7-Zip is a file archiver with a high compression ratio"
  homepage "https://7-zip.org"
  url "https://github.com/ip7z/7zip/archive/refs/tags/26.07.tar.gz"
  sha256 "6e0abc1da308f547ffeb832d349de41b37c4f853e516d6fb19e7d6b5d368fa25"
  license all_of: ["LGPL-2.1-or-later", "BSD-3-Clause", "BSD-2-Clause", :public_domain]
  compatibility_version 2
  head "https://github.com/ip7z/7zip.git", branch: "main"

  bottle do
    manifest_sha256 "10308f6f25336ef755e3952c7cc3767873b9b5666995d04bae16d3cc081b8cc4"
    sha256 cellar: :any, arm64_golden_gate: "708b75bf7f2c877ad731e6e0a2400a7cbe116d2f6021b29174b1f8820c1fa7ed"
    sha256 cellar: :any, arm64_tahoe:       "e7759001740afe1189ab03e5d9aea6ac639dd88307bf196f8c0aa35faa07dc20"
    sha256 cellar: :any, arm64_sequoia:     "3a2a15637dae1f174a5c843e573dc2205b376937e89d112d5475c39aa16f6d0c"
    sha256 cellar: :any, arm64_linux:       "df94496b1f88b70c2bbbf2c5a760277e372f5bda9a4630c6d4b37e32b7c33512"
    sha256 cellar: :any, x86_64_linux:      "caf6fa546aa9f654151dbed690bbeab1b79ea5bdfaa1f8ad5b9dc2d7237bcbca"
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
