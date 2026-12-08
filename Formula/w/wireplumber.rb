class Wireplumber < Formula
  desc "Session / policy manager implementation for PipeWire"
  homepage "https://pipewire.pages.freedesktop.org/wireplumber/"
  url "https://gitlab.freedesktop.org/pipewire/wireplumber/-/archive/0.5.20/wireplumber-0.5.20.tar.bz2"
  sha256 "8413b8e860ce87ff3414da7ec4c975780844a9db151346ffc446a06223336549"
  license "MIT"

  bottle do
    manifest_sha256 "1a017c07814cee829975462ce64701d5b29233d389d4a095a01956bf2068a33f"
    sha256 arm64_linux:  "6bc0777b3dff6c3a2481f3d0740b7ee344ee55ef30d0a2149bac6de37cc45d0f"
    sha256 x86_64_linux: "a4b19994f2fdcecceab8621eb52ab44afce4e5f85d4aa4f9302004a9a388e5dc"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "dbus" => :test

  depends_on "glib"
  depends_on :linux
  depends_on "lua"
  depends_on "pipewire"
  depends_on "systemd"

  deny_network_access!

  def install
    args = %W[
      -Ddoc=disabled
      -Dsysconfdir=#{etc}
      -Dsystem-lua=true
      -Dtests=false
    ]
    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    ENV["XDG_DATA_DIRS"] = testpath # avoid loading system dbus services
    ENV["XDG_RUNTIME_DIR"] = testpath
    ENV["DBUS_SESSION_BUS_ADDRESS"] = address = "unix:path=#{testpath}/bus"
    with_test_process(formula_opt_bin("dbus")/"dbus-daemon", "--session", "--nofork", "--address=#{address}") do
      sleep 5
      with_test_process(formula_opt_bin("pipewire")/"pipewire") do
        sleep 5
        assert_match "PipeWire 'pipewire-0'", shell_output("#{bin}/wpctl status")
      end
    end
  end
end
