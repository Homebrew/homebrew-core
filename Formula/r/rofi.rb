class Rofi < Formula
  desc "Window switcher, application launcher and dmenu replacement"
  homepage "https://davatorium.github.io/rofi/"
  url "https://github.com/davatorium/rofi/releases/download/2.1.2/rofi-2.1.2.tar.gz"
  sha256 "f5321c8babb2c6cbecd133549f33fbeb62aa3051d8c191d62a2fa748f25d75d7"
  license "MIT"
  head "https://github.com/davatorium/rofi.git", branch: "next"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "22000c3dd9a114881ae9edb5d02cebafe478e05d919f48e652bc3c5b0a26d972"
    sha256 arm64_golden_gate: "33a8e17263b05a45dec5c6f05e0ba29c839a4accc4046a5ecbc7f7b47f549aba"
    sha256 arm64_tahoe:       "5d8c3dfdcbdc43b286b686d3a723a4b51e623f7337397de0d77fe85039a9c9f3"
    sha256 arm64_sequoia:     "eeb142846b323af2ba2ef117a5751f0b74970614b454d7095b2a04948d8f551d"
    sha256 arm64_linux:       "8278faf80fadc721b1eae871ba95cebcd5fb0218b248e35e38260924accc0e0e"
    sha256 x86_64_linux:      "2bb3b4e345ee45c83a4f5ab2a26ac19fc7c18ad9ca0aa70a3f32928cd33a98ad"
  end

  depends_on "bison" => :build
  depends_on "check" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "libxcb"
  depends_on "libxkbcommon"
  depends_on "pango"
  depends_on "startup-notification"
  depends_on "xcb-util"
  depends_on "xcb-util-cursor"
  depends_on "xcb-util-wm"
  depends_on "xorg-server"

  uses_from_macos "flex" => :build

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    IO.pipe do |read_io, write_io|
      xvfb_pid = spawn(formula_opt_bin("xorg-server")/"Xvfb",
                       "-displayfd", write_io.fileno.to_s, "-nolisten", "unix", "-listen", "tcp",
                       write_io => write_io)
      write_io.close
      ENV["DISPLAY"] = "127.0.0.1:#{read_io.gets.strip}"

      output = pipe_output("#{bin}/rofi -no-config -dmenu -filter brew -dump", "homebrew\nother\nbrew test\n")
      assert_equal "homebrew\nbrew test\n", output
    ensure
      Process.kill("TERM", xvfb_pid)
      Process.wait(xvfb_pid)
    end
  end
end
