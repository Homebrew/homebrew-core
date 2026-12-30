class ScIm < Formula
  desc "Spreadsheet program for the terminal, using ncurses"
  homepage "https://github.com/andmarti1424/sc-im"
  url "https://github.com/andmarti1424/sc-im/archive/refs/tags/v0.8.6.tar.gz"
  sha256 "7f1247b6163744223cb4b5cff226ce4a4b0fe50f270db95a5161600a16291fb0"
  license "BSD-4-Clause"
  head "https://github.com/andmarti1424/sc-im.git", branch: "main"

  bottle do
    manifest_sha256 "432e96984d4df54661f4dc1cc4b08f40000a6c58fa4c3ffc25732aaa890996d1"
    sha256 arm64_golden_gate: "f8b26fdc898504f41cca5b4c9bffe2496ac717a7fe4deee737535fd75ea6ea06"
    sha256 arm64_tahoe:       "bf14baed4bfa6c8e558b729749623214c86a635097ee97e4d027e50c3a418fba"
    sha256 arm64_sequoia:     "21adf8c721ab74df4e35b0c0af94476c0e677b31ae00a239966ce5ee95596e96"
    sha256 arm64_linux:       "badf37dffb71099f75963c7ea97e61532e3b595331bc1968ee1422814b899191"
    sha256 x86_64_linux:      "bb3856f578d1e653f7cb94de4056b9a191b5b883ca096cbbaa6168e4b92641fb"
  end

  depends_on "pkgconf" => :build
  depends_on "libxls"
  depends_on "libxlsxwriter"
  depends_on "libxml2"
  depends_on "libzip"
  depends_on "lua"
  depends_on "ncurses"

  uses_from_macos "bison" => :build

  deny_network_access!

  def install
    # Workaround for Xcode 14.3
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    # Enable plotting with `gnuplot` if available.
    ENV.append_to_cflags "-DGNUPLOT"

    cd "src" do
      inreplace "Makefile" do |s|
        # Increase `MAXROWS` to the maximum possible value.
        # This is the same limit that Microsoft Excel has.
        s.gsub! "MAXROWS=65536", "MAXROWS=1048576"
        if OS.mac?
          # Use `pbcopy` and `pbpaste` as the default clipboard commands.
          s.gsub!(/^CFLAGS.*(xclip|tmux).*/, "#\\0")
          s.gsub!(/^#(CFLAGS.*pb(copy|paste).*)$/, "\\1")
        end
      end
      system "make", "prefix=#{prefix}"
      system "make", "prefix=#{prefix}", "install"
    end
  end

  test do
    input = <<~EOS
      let A1=1+1
      recalc
      getnum A1
    EOS
    output = pipe_output(
      "#{bin}/sc-im --nocurses --quit_afterload 2>/dev/null", input
    )
    assert_equal "2", output.lines.last.chomp
  end
end
