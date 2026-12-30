class Libgit2Glib < Formula
  desc "Glib wrapper library around libgit2 git access library"
  homepage "https://gitlab.gnome.org/GNOME/libgit2-glib"
  url "https://gitlab.gnome.org/GNOME/libgit2-glib/-/archive/v1.2.1/libgit2-glib-v1.2.1.tar.bz2"
  sha256 "e15d98cf15cd9dc8aaae8a11ab44f51f3a0da3ad4ace80ede3831c934e1897d7"
  license "LGPL-2.1-only"
  revision 1
  compatibility_version 1
  head "https://gitlab.gnome.org/GNOME/libgit2-glib.git", branch: "master"

  bottle do
    manifest_sha256 "3131370915623b6cb334cb90d6dd36f7b7a75361ed369adf3b5b35678f030841"
    sha256 cellar: :any, arm64_golden_gate: "e629ac75d0a057bab3d5f02a5c80311749acab25b901068e646872e9be3b0be5"
    sha256 cellar: :any, arm64_tahoe:       "6ca3774e39ecda0a236ced16655180580230981640cab2338aa09f2e64106235"
    sha256 cellar: :any, arm64_sequoia:     "07a52940533f567bb7ef3844bba912cc0e417e6dda5c93fe3b138a9f6865cda6"
    sha256 cellar: :any, arm64_linux:       "cd19ca39d11782b8108b831d8505a87f4fb0d945b7f0efc4bafde39dc37e1e98"
    sha256 cellar: :any, x86_64_linux:      "7b7d9967c5e8aece4187973eb9c687262cf23911af10b10a07483cfd0f186203"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "vala" => :build
  depends_on "glib"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://gitlab.gnome.org/GNOME/libgit2-glib/-/work_items/90

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath}"
    system "meson", "setup", "build", "-Dpython=false", "-Dvapi=true", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
    libexec.install (buildpath/"build/examples").children
  end

  test do
    mkdir "horatio" do
      system "git", "init"
    end
    system "#{libexec}/general", testpath/"horatio"
  end
end
