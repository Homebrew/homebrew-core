class Weechat < Formula
  desc "Extensible IRC client"
  homepage "https://weechat.org/"
  url "https://weechat.org/files/src/weechat-4.10.6.tar.xz"
  sha256 "914263792e669252e0c0be0f4d671a182934efc2be4ab71576e5ad753cbc4a09"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/weechat/weechat.git", branch: "main"

  bottle do
    manifest_sha256 "13df3c15d985739874aeea6dfa029f1f23440a20be2c4d92dba050e3007547a5"
    sha256 arm64_golden_gate: "135375e61742daf43bbeb5e086af4baf1f091dd49624483cb0eb8ba5ef357ca1"
    sha256 arm64_tahoe:       "2c793ff76d3c5f53cc36b2700ab4bfb43bd4a7e69e6a9bffef649bccaba07233"
    sha256 arm64_sequoia:     "703395df2b50efa823633a7e671ecf0d89318b04e7e897b86a6668e73cebb081"
    sha256 arm64_linux:       "ff01f9edf5c8c725c57b0a2f9edfdd0e103f199d21155838f9e3a7c62e9d55e5"
    sha256 x86_64_linux:      "4c2848a9688a7e3eaf92a34b37f305a985f8d0df46f957336b55dfa32bc1974f"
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
