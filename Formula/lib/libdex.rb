class Libdex < Formula
  desc "Future-based programming for GLib-based applications"
  homepage "https://gitlab.gnome.org/GNOME/libdex"
  url "https://gitlab.gnome.org/GNOME/libdex/-/archive/1.2.1/libdex-1.2.1.tar.gz"
  sha256 "9e74577d7293683df0fbebc135d2c2a00d76f04eca0a10cb464c6880e047134b"
  license "LGPL-2.1-or-later"
  compatibility_version 1
  head "https://gitlab.gnome.org/GNOME/libdex.git", branch: "main"

  # We restrict matching to versions with an even-numbered minor version number,
  # as an odd-numbered minor version number indicates a development version:
  # https://gitlab.gnome.org/GNOME/libdex/-/issues/22#note_2368290
  livecheck do
    url :stable
    regex(/^v?(\d+\.\d*[02468](?:\.\d+)*)$/i)
  end

  bottle do
    manifest_sha256 "ef46abe44f6135c6bbb079625a7ca04ef6bbb68e522485d2a73d76c37d610f9a"
    sha256 cellar: :any, arm64_golden_gate: "6d8fb6254c7d3dc1862519ff9c6cb35ba9f81edbbc3891d43d528870d23ba0cf"
    sha256 cellar: :any, arm64_tahoe:       "694d3502c8b672418b1b01deae6dd1b0a6239a2fe1025c9923c8e5aeabca4ce4"
    sha256 cellar: :any, arm64_sequoia:     "5186f89cbd5883cb190f968d0a427e6a162ef5faa64265b8ca9470008d8742b9"
    sha256 cellar: :any, arm64_linux:       "45e27754c2d13c41c6d4fdcc457992bcc7fb1d488ef6cc2e09d96910abbc9ae2"
    sha256 cellar: :any, x86_64_linux:      "a792c22349297fa1573daf4a1a1583d224d15639869300fe31b89bad4d42fcda"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "vala" => :build # for vapigen
  depends_on "glib"

  deny_network_access!

  def install
    args = %w[
      -Dexamples=false
      -Dtests=false
    ]

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
    pkgshare.install "examples", "build/config.h"
  end

  test do
    cp %w[examples/cp.c config.h].map { |file| pkgshare/file }, "."

    ENV.append_to_cflags "-I."
    ENV.append_to_cflags shell_output("pkgconf --cflags libdex-1").chomp
    ENV.append "LDFLAGS", shell_output("pkgconf --libs-only-L libdex-1").chomp
    ENV.append "LDLIBS", shell_output("pkgconf --libs-only-l libdex-1").chomp

    system "make", "cp"

    text = Random.rand.to_s
    (testpath/"test").write text
    system "./cp", "test", "not-test"
    assert_equal text, (testpath/"not-test").read
  end
end
