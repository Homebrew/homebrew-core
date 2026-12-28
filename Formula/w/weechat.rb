class Weechat < Formula
  desc "Extensible IRC client"
  homepage "https://weechat.org/"
  url "https://weechat.org/files/src/weechat-4.10.6.tar.xz"
  sha256 "914263792e669252e0c0be0f4d671a182934efc2be4ab71576e5ad753cbc4a09"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/weechat/weechat.git", branch: "main"

  bottle do
    manifest_sha256 "864da1e577fb51e8cfc114dc362b4a38f9aad14c1300c549766e28efc8c70bce"
    sha256 arm64_golden_gate: "2159fd1163a2695654cf7aaa7bff02fe7c3c1afbf81fe86e946a595e57076b2d"
    sha256 arm64_tahoe:       "7586033e8626db28ce8ed83356ef2449cd8ec78475347258dbdb84627c5a8f7a"
    sha256 arm64_sequoia:     "0028da86651e01620263e3285044be50ee8b16e6df12320ea647d9d9476ea29f"
    sha256 arm64_linux:       "c11e5227e0945b916bf43192824bef5c330b56c4a651417716eb4d4c4347737f"
    sha256 x86_64_linux:      "dee9b243dbb39b969c7d4dc7d9d4c98e96de45ec59a7db633b865c23a027b5fb"
  end

  depends_on "asciidoctor" => :build
  depends_on "cmake" => :build
  depends_on "gettext" => :build # for xgettext
  depends_on "pkgconf" => :build
  depends_on "cjson"
  depends_on "enchant"
  depends_on "gnutls"
  depends_on "libgcrypt"
  depends_on "lua"
  depends_on "ncurses"
  depends_on "python@3.15"
  depends_on "ruby"
  depends_on "tcl-tk"
  depends_on "zstd"

  uses_from_macos "curl"
  uses_from_macos "perl"

  on_macos do
    depends_on "gettext"
    depends_on "libgpg-error"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    tcltk = dep("tcl-tk").to_formula
    tcl_library = tcltk.opt_lib/shared_library("libtcl#{tcltk.version.major_minor}")
    tk_library = tcltk.opt_lib/shared_library("libtcl#{tcltk.version.major}tk#{tcltk.version.major_minor}")
    args = %W[
      -DENABLE_ENCHANT=ON
      -DENABLE_GUILE=OFF
      -DENABLE_JAVASCRIPT=OFF
      -DENABLE_MAN=ON
      -DENABLE_PHP=OFF
      -DTCL_INCLUDE_PATH=#{tcltk.opt_include}/tcl-tk
      -DTCL_LIBRARY=#{tcl_library}
      -DTK_INCLUDE_PATH=#{tcltk.opt_include}/tcl-tk
      -DTK_LIBRARY=#{tk_library}
    ]

    # Help CMake find Perl header on macOS due to non-standard layout
    if OS.mac?
      perl = DevelopmentTools.locate("perl")
      perl_archlib = Utils.safe_popen_read(perl.to_s, "-MConfig", "-e", "print $Config{archlib}")
      args += %W[
        -DPERL_EXECUTABLE=#{perl}
        -DPERL_INCLUDE_PATH=#{MacOS.sdk_path}/#{perl_archlib}/CORE
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"weechat", "-r", "/quit"
  end
end
