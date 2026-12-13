class Pygobject3 < Formula
  desc "GNOME Python bindings (based on GObject Introspection)"
  homepage "https://pygobject.gnome.org"
  url "https://download.gnome.org/sources/pygobject/3.58/pygobject-3.58.2.tar.gz"
  sha256 "8247a76cf09b259e604d2d57320aecd5f4e904c20ce85604030f8678e3ea49e9"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "c2883af17f3f728b60a07a9ad3028c7128c80a066677b4fb4ac9ee371e711e16"
    sha256 cellar: :any, arm64_golden_gate: "12d3b1efb7090d325430ec0341736a48fdb2a76ff951c8ae60ebfe3abc0f3a28"
    sha256 cellar: :any, arm64_tahoe:       "45a03098e57cebe4fd25c1a2622611615d3324d7dd9b4b78c0a9e735667d1524"
    sha256 cellar: :any, arm64_sequoia:     "a6a85fd988942a73ab8faf0915f07270604f14768f5c55bf3133f35beffbc165"
    sha256 cellar: :any, arm64_linux:       "b09d000c69c070d22afbf60188454421a49f0ce3ff27dc9f9844f9bfff498f2b"
    sha256 cellar: :any, x86_64_linux:      "8de1518734b91afb8c5c616832913a6d53908d84cff3e8b6a14565af2bf9c7ca"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]

  depends_on "cairo"
  depends_on "glib"
  depends_on "gobject-introspection"
  depends_on "py3cairo"

  uses_from_macos "libffi"

  deny_network_access!

  def install
    python3_interpreters.each do |python|
      xy = Language::Python.major_minor_version(python)
      builddir = "buildpy#{xy}".delete(".")
      site_packages = prefix/Language::Python.site_packages(python)

      system "meson", "setup", builddir, "-Dpycairo=enabled",
                                         "-Dpython=#{python}",
                                         "-Dpython.platlibdir=#{site_packages}",
                                         "-Dpython.purelibdir=#{site_packages}",
                                         "-Dtests=false",
                                         *std_meson_args
      system "meson", "compile", "-C", builddir, "--verbose"
      system "meson", "install", "-C", builddir
    end
  end

  test do
    Pathname("test.py").write <<~PYTHON
      import gi
      gi.require_version("GLib", "2.0")
      assert("__init__" in gi.__file__)
      from gi.repository import GLib
      assert(31 == GLib.Date.get_days_in_month(GLib.DateMonth.JANUARY, 2000))
    PYTHON

    python3_interpreters.each do |python|
      system python, "test.py"
    end
  end
end
