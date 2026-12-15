class Wxmaxima < Formula
  desc "Cross platform GUI for Maxima"
  homepage "https://wxmaxima-developers.github.io/wxmaxima/"
  url "https://github.com/wxMaxima-developers/wxmaxima/archive/refs/tags/Version-26.12.1.tar.gz"
  sha256 "eb3b4bd1e5c93c2b225b80bb8fde8acc1f8c41837d6c2d8c4ee20ffea93718a6"
  license "GPL-2.0-or-later"
  head "https://github.com/wxMaxima-developers/wxmaxima.git", branch: "main"

  livecheck do
    url :stable
    regex(/^Version[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0fcceed48094ae1ae888c25118db646d6b7c6f380100229aa83c79e67b4dbdc8"
    sha256 arm64_golden_gate: "e8205a5005bd0380023ee757c7c41f4281eef180e1e2907465b8b54cfd50f702"
    sha256 arm64_tahoe:       "ac8696c567a145d38b411a95158c841c0e75ee48100c6c8fdd343fc9cb41a6ed"
    sha256 arm64_sequoia:     "c81a32c39e57a6b2d7c2d2de68541bce98faec4a8ada8133fec4eac743ec41c3"
    sha256 arm64_linux:       "e721f60905a4634e34797ef92d5787eb0a7ad60e83ac43e2b2b5d839cdcefe13"
    sha256 x86_64_linux:      "c070db15224a61a81f5edc6ff9ec9ce1dce4a72bf4503611509e63f1a36b252e"
  end

  depends_on "cmake" => :build
  depends_on "gettext" => :build
  depends_on "ninja" => :build

  depends_on "fribidi"
  depends_on "maxima"
  depends_on "wxwidgets"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1300
  end

  on_linux do
    depends_on "xorg-server" => :test
  end

  fails_with :clang do
    build 1300
    cause <<~EOS
      .../src/MathParser.cpp:1239:10: error: no viable conversion from returned value
      of type 'CellListBuilder<>' to function return type 'std::unique_ptr<Cell>'
        return tree;
               ^~~~
    EOS
  end

  deny_network_access!

  def install
    # Disable CMake fixup_bundle to prevent copying dylibs
    inreplace "src/CMakeLists.txt", "fixup_bundle(", "# \\0"

    # https://github.com/wxMaxima-developers/wxmaxima/blob/main/Compiling.md#wxwidgets-isnt-found
    args = OS.mac? ? [] : ["-DWXM_DISABLE_WEBVIEW=ON"]

    system "cmake", "-S", ".", "-B", "build-wxm", "-G", "Ninja", *args, *std_cmake_args
    system "cmake", "--build", "build-wxm"
    system "cmake", "--install", "build-wxm"
    bash_completion.install (share/"bash-completion/completions").children

    return unless OS.mac?

    bin.write_exec_script prefix/"wxmaxima.app/Contents/MacOS/wxmaxima"
  end

  def caveats
    <<~EOS
      When you start wxMaxima the first time, set the path to Maxima
      (e.g. #{HOMEBREW_PREFIX}/bin/maxima) in the Preferences.

      Enable gnuplot functionality by setting the following variables
      in ~/.maxima/maxima-init.mac:
        gnuplot_command:"#{HOMEBREW_PREFIX}/bin/gnuplot"$
        draw_command:"#{HOMEBREW_PREFIX}/bin/gnuplot"$
    EOS
  end

  test do
    # Cannot run any useful test within macOS sandbox
    wxmaxima = bin/"wxmaxima"
    assert_path_exists wxmaxima
    return if OS.mac?

    IO.pipe do |read_io, write_io|
      pid = spawn(formula_opt_bin("xorg-server")/"Xvfb", "-displayfd", write_io.fileno.to_s, write_io => write_io)
      write_io.close
      ENV["DISPLAY"] = ":#{read_io.read.strip}"
      assert_match "wxMaxima #{version}", shell_output("#{wxmaxima} --version 2>&1").chomp
      assert_match "extra Maxima arguments", shell_output("#{wxmaxima} --help 2>&1", 1)
    ensure
      if pid
        Process.kill "TERM", pid
        Process.wait pid
      end
    end
  end
end
