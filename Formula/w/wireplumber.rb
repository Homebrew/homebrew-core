class Wireplumber < Formula
  desc "Session / policy manager implementation for PipeWire"
  homepage "https://pipewire.pages.freedesktop.org/wireplumber/"
  url "https://gitlab.freedesktop.org/pipewire/wireplumber/-/archive/0.5.21/wireplumber-0.5.21.tar.bz2"
  sha256 "b5da3bbcd2c4f5cbb2527533718403b4414fd4c3e7a334cc2e4f5f5da3ee97aa"
  license "MIT"

  bottle do
    manifest_sha256 "fde0ee0a7a0ea1d6f8ef31933d646c367be144352adb7669856775fd0abaf2f1"
    sha256 arm64_linux:  "35f6a974ae51dd3739b18a5b3996fd66913b5b00c0cc03c38a07217f377acb56"
    sha256 x86_64_linux: "717eb23564f3b0494c7eecd2b4a72a64805ca783126666f466b18ecfe312c7a2"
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
