class Dbus < Formula
  # releases: even (1.12.x) = stable, odd (1.13.x) = development
  desc "Message bus system, providing inter-application communication"
  homepage "https://wiki.freedesktop.org/Software/dbus/"
  url "https://dbus.freedesktop.org/releases/dbus/dbus-1.16.6.tar.xz"
  mirror "https://deb.debian.org/debian/pool/main/d/dbus/dbus_1.16.6.orig.tar.xz"
  sha256 "b22886548ec21a2a8347b47f32f0b97ec911c4cac86c421dc1e9ac52ed4d354a"
  license any_of: ["AFL-2.1", "GPL-2.0-or-later"]
  compatibility_version 1
  head "https://gitlab.freedesktop.org/dbus/dbus.git", branch: "main"

  livecheck do
    url "https://dbus.freedesktop.org/releases/dbus/"
    regex(/href=.*?dbus[._-]v?(\d+\.\d*?[02468](?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "205f11945f99407f6e46fdfcba1f6dd8e24d3528bb4e69721a6dd482cc3ebe57"
    sha256 arm64_golden_gate: "db96de4b778d134a604d4848c9dbc990715c0d98601b30fe0af96630c7c96698"
    sha256 arm64_tahoe:       "43921b9f5eb2d6d402dd8555cea1a1a0eb07367691c04ba4a7c35e622c681a81"
    sha256 arm64_sequoia:     "9a0ebaaff8c5d166dd947d3763cd43284dcb767034f03a64cb3ace48414f5320"
    sha256 arm64_linux:       "9624f11beb5f06035422fa3b0f506daa47c380e0eebfceda93040fdaa9a6ae41"
    sha256 x86_64_linux:      "e1135c56e9f93f8e8e266d13a78f2ca456a7f04abb7c34d88422ff665752cab4"
  end

  depends_on "docbook" => :build
  depends_on "docbook-xsl" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "xmlto" => :build

  uses_from_macos "libxslt" => :build # for xsltproc
  uses_from_macos "python" => :build
  uses_from_macos "expat"

  # Remove deprecated keys from launchd plist.
  # PR ref: https://gitlab.freedesktop.org/dbus/dbus/-/merge_requests/179
  patch :DATA

  deny_network_access!

  def install
    # Fix the TMPDIR to one D-Bus doesn't reject due to odd symbols
    ENV["TMPDIR"] = "/tmp"
    ENV["XML_CATALOG_FILES"] = "#{etc}/xml/catalog"

    args = %W[
      -Dlocalstatedir=#{var}
      -Dsysconfdir=#{etc}
      -Dxml_docs=enabled
      -Ddoxygen_docs=disabled
      -Dmodular_tests=disabled
    ]

    args << "-Dlaunchd_agent_dir=#{prefix}" << "-Ddbus_user=daemon" if OS.mac?
    inreplace "bus/org.freedesktop.dbus-session.plist.in", "@DBUS_DAEMONDIR@", opt_bin

    # rpath is not set for meson build
    ENV.append "LDFLAGS", "-Wl,-rpath,#{lib}"

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"

    # Manually create plist for system bus service
    if OS.mac?
      (prefix/"org.freedesktop.dbus-system.plist").write <<~PLIST
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>Label</key>
          <string>org.freedesktop.dbus-system</string>
          <key>KeepAlive</key>
          <dict>
            <key>SuccessfulExit</key>
            <false/>
          </dict>
          <key>ProgramArguments</key>
          <array>
            <string>#{opt_bin}/dbus-daemon</string>
            <string>--nofork</string>
            <string>--system</string>
            <string>--nopidfile</string>
          </array>
          <key>Sockets</key>
          <dict>
            <key>unix_domain_listener</key>
            <dict>
              <key>SockPathName</key>
              <string>#{var}/run/dbus/system_bus_socket</string>
              <key>SockPathMode</key>
              <integer>511</integer>
            </dict>
          </dict>
        </dict>
        </plist>
      PLIST
    end
    mkdir etc/"dbus-1/system.d"
    mkdir etc/"dbus-1/session.d"
  end

  post_install_steps do
    run "dbus-uuidgen", args: ["--ensure={{var}}/lib/dbus/machine-id"], base: :bin
  end

  def caveats
    on_macos do
      <<~EOS
        To start the session bus now and at login:

          brew services start dbus

        To start the system bus now and on boot, install and activate the included daemon:

          sudo cp -f $(brew --prefix dbus)/org.freedesktop.dbus-system.plist /Library/LaunchDaemons
          sudo launchctl bootstrap system /Library/LaunchDaemons/org.freedesktop.dbus-system.plist

        If the daemon is already installed and running, restart it:

          sudo launchctl kickstart -k system/org.freedesktop.dbus-system
      EOS
    end
  end

  service do
    name macos: "org.freedesktop.dbus-session"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dbus-daemon --version")
  end
end

__END__
diff --git a/bus/org.freedesktop.dbus-session.plist.in b/bus/org.freedesktop.dbus-session.plist.in
index 40ff370..3c77fa9 100644
--- a/bus/org.freedesktop.dbus-session.plist.in
+++ b/bus/org.freedesktop.dbus-session.plist.in
@@ -5,15 +5,6 @@
 	<key>Label</key>
 	<string>org.freedesktop.dbus-session</string>
 
-	<key>ServiceIPC</key>
-	<true/>
-
-	<!-- Please uncomment on 10.4; OnDemand doesn't work properly there. -->
-	<!--
-	<key>OnDemand</key>
-	<false />
-	-->
-
 	<key>ProgramArguments</key>
 	<array>
 		<string>@DBUS_DAEMONDIR@/dbus-daemon</string>
