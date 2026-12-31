class Weechat < Formula
  desc "Extensible IRC client"
  homepage "https://weechat.org/"
  url "https://weechat.org/files/src/weechat-4.10.7.tar.xz"
  sha256 "777462cd46fe0cf22ee9af60a943a19ec9855b2f37c24e5d6da67769225103b6"
  license "GPL-3.0-or-later"
  head "https://github.com/weechat/weechat.git", branch: "main"

  bottle do
    manifest_sha256 "361d085baab7329cd89cf01c94353e1c76e7ab67241d88e3ac3d831a0d9ba809"
    sha256 arm64_golden_gate: "859d7a4aebb1518cf947f919c4e9928709b5e0bf2f847cf07409b3b4fb7dd783"
    sha256 arm64_tahoe:       "ccc8de26bc6bd58af5d3a4bcc68909ccbfac6643f433f9e1a0d0512500982ba7"
    sha256 arm64_sequoia:     "7c8750b12a6f7f9405a8555db0009106cf34ffc5a9e359bc53f9e76f0684dab3"
    sha256 arm64_linux:       "d40c26647d4a79cea28b65435d80bcbd948f4fe390b6e0fa9568cf169764e9a5"
    sha256 x86_64_linux:      "a558aae098f22757a1941da8f257ed55579d834935975e829f703609ac0d939e"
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
