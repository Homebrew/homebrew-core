class XorgServer < Formula
  desc "X Window System display server"
  homepage "https://www.x.org"
  url "https://www.x.org/releases/individual/xserver/xorg-server-26.1.0.tar.xz"
  sha256 "c6733ccc95bef576112c8df23ad76284352e339fefbdf60758376522db835f1c"
  license all_of: ["MIT", "APSL-2.0"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/href=.*?xorg-server[._-]v?(\d+\.\d+(?:\.(?:\d|[0-8]\d+))+)\.t/i)
  end

  bottle do
    manifest_sha256 "4279da753aa3f542dbc693652bdef06d53ca8d3eff85b5dec7e4ba90dfee4d80"
    sha256 arm64_golden_gate: "6d39181d3923420f00e68d5482a6fc7b62ce00b44f30c68a0712b603f0d91d56"
    sha256 arm64_tahoe:       "e4854377787048a18dd34ecd407789bc16341362bc0fe64291c77f638e266367"
    sha256 arm64_sequoia:     "ebb2a824b30315eca1990f1707022d9eb537d18869d89544eb2f28e5c2822f9f"
    sha256 arm64_linux:       "0ed5ff765838b5ade6047062278f5b81064e7c8bb192956c41046f4845995bcf"
    sha256 x86_64_linux:      "caa3eb32962ae889ecbd6d758647b601d0692359e7429db2c647fc5e491ca302"
  end

  depends_on "font-util"   => :build
  depends_on "libxkbfile"  => :build
  depends_on "meson"       => :build
  depends_on "ninja"       => :build
  depends_on "pkgconf"     => :build
  depends_on "util-macros" => :build
  depends_on "xorgproto"   => :build
  depends_on "xtrans"      => :build

  depends_on "libx11"
  depends_on "libxau"
  depends_on "libxcb"
  depends_on "libxdmcp"
  depends_on "libxext"
  depends_on "libxfixes"
  depends_on "libxfont2"
  depends_on "mesa" # for libgbm on Linux
  depends_on "pixman"
  depends_on "xauth"
  depends_on "xcb-util"
  depends_on "xcb-util-image"
  depends_on "xcb-util-keysyms"
  depends_on "xcb-util-renderutil"
  depends_on "xcb-util-wm"
  depends_on "xkbcomp"
  depends_on "xkeyboard-config"

  on_macos do
    depends_on "libapplewm"

    # Case-insensitive filesystem conflict
    conflicts_with "x-cli", because: "both provide an `x` binary"

    # Xquartz needs applewmproto >= 1.5.0, which is not in an xorgproto release yet
    # TODO: Remove in the next xorgproto release
    # https://gitlab.freedesktop.org/xorg/proto/xorgproto/-/work_items/59
    resource "xorgproto" do
      url "https://gitlab.freedesktop.org/xorg/proto/xorgproto/-/archive/cf372ed67f95eefd607c5648cbee8bd3f053246c/xorgproto-cf372ed67f95eefd607c5648cbee8bd3f053246c.tar.gz"
      version "cf372ed67f95eefd607c5648cbee8bd3f053246c"
      sha256 "89a1e1c001bdb9e37a0b66111098f4557875bbc9c152037c9c91474e6bd71c6f"

      livecheck do
        skip "Pinned until the next xorgproto release"
      end
    end
  end

  on_linux do
    depends_on "dbus"
    depends_on "libdrm"
    depends_on "libepoxy"
    depends_on "libglvnd"
    depends_on "libpciaccess"
    depends_on "libxcvt"
    depends_on "libxshmfence"
    depends_on "openssl@4"
    depends_on "systemd"

    resource "xvfb-run" do
      url "https://salsa.debian.org/xorg-team/xserver/xorg-server/-/raw/xorg-server-2_21.1.20-1/debian/local/xvfb-run"
      sha256 "97e86a102eee7212bfa3bf87d452b27dd4f16ef6e68658eeae20bca63db2ceee"
    end

    resource "xvfb-run.1" do
      url "https://salsa.debian.org/xorg-team/xserver/xorg-server/-/raw/xorg-server-2_21.1.20-1/debian/local/xvfb-run.1"
      sha256 "7e8e39c98ae006b8ba583b59c8be0419885eaead062c3ae87592854de33e5a00"
    end
  end

  allow_network_access! :test

  def install
    bundle_id_prefix = Formula["xinit"].plist_name.chomp ".startx"
    meson_args = std_meson_args(prefix: HOMEBREW_PREFIX) + %W[
      -Dxephyr=true
      -Dxf86bigfont=true
      -Dxcsecurity=true

      -Dbundle-id-prefix=#{bundle_id_prefix}
      -Dbuilder_addr=#{tap.remote}
      -Dbuilder_string=#{tap.name}
    ]
    meson_args += if OS.mac?
      (buildpath/"subprojects/xorgproto").install resource("xorgproto")
      # glamor needs GLX with `libepoxy` on macOS
      %w[
        --force-fallback-for=xorgproto
        -Dapple-applications-dir=libexec
      ]
    else
      # Linux dependency tree already includes OpenSSL
      %w[-Dsha1=libcrypto]
    end

    # X11.app need startx etc. in the same directory
    destdir = buildpath/"dest"
    system "meson", "setup", *meson_args, "build"
    system "meson", "compile", "-C", "build"
    system "meson", "install", "-C", "build", "--skip-subprojects", "--destdir", destdir
    prefix.install Dir["#{destdir}#{HOMEBREW_PREFIX}/*"]
    # follow https://github.com/XQuartz/XQuartz/blob/main/compile.sh#L955
    bin.install_symlink bin/"Xquartz" => "X" if OS.mac?

    if OS.linux?
      bin.install resource("xvfb-run")
      man1.install resource("xvfb-run.1")
    end
  end

  def caveats
    <<~EOS
      To launch X server, it is recommend to install xinit,
      especially on macOS, otherwise X11.app will not work:
        brew install xinit
      If cask xquartz is installed, this link may be helpful:
        https://www.xquartz.org/FAQs.html#want-another-x11app-server
    EOS
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <xcb/xcb.h>

      int main(void) {
        xcb_connection_t *connection = xcb_connect(NULL, NULL);
        int has_err = xcb_connection_has_error(connection);
        assert(has_err == 0);
        xcb_disconnect(connection);
        return 0;
      }
    C
    system ENV.cc, "./test.c", "-o", "test", "-I#{formula_opt_include("libxcb")}",
                                             "-L#{formula_opt_lib("libxcb")}", "-lxcb"

    display = free_port - 6000
    xvfb_pid = spawn bin/"Xvfb", ":#{display}", "-nolisten", "unix", "-listen", "tcp"
    with_env(DISPLAY: "127.0.0.1:#{display}") do
      sleep 10
      system "./test"
      system bin/"xvfb-run", "./test" if OS.linux?
    ensure
      Process.kill("TERM", xvfb_pid)
      Process.wait(xvfb_pid)
    end
  end
end
